import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/tableau.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/application/boutique_providers.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Catalogue de la boutique : ce qu'elle vend à crédit, et à quelles
/// conditions. Les produits retirés de la vente restent visibles, grisés.
class ProduitsBoutiquePage extends ConsumerWidget {
  const ProduitsBoutiquePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final produitsAsync = ref.watch(produitsBoutiqueProvider);
    final categorie = ref.watch(currentBoutiqueProvider).value?.categorie;
    if (context.styleAppli == StyleAppli.bureau) return const _ProduitsBureau();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        // Barre latérale ou rail : la section y est déjà, pas de retour.
        automaticallyImplyLeading: !context.disposition.aNavigationLaterale,
        leading: context.disposition.aNavigationLaterale
            ? null
            : IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.boutiquePath),
        ),
        title: Text(l10n.shopProductsTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRouter.nouveauProduitPath),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.shopProductAdd),
      ),
      body: SafeArea(
        child: produitsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(produitsBoutiqueProvider)),
          data: (produits) {
            if (produits.isEmpty) {
              return EmptyState(
                icon: Icons.inventory_2_outlined,
                title: l10n.shopProductsEmptyTitle,
                message: l10n.shopProductsEmpty,
                actionLabel: l10n.shopProductAdd,
                onAction: () => context.push(AppRouter.nouveauProduitPath),
              );
            }
            final tries = [...produits]..sort((a, b) {
                if (a.actif != b.actif) return a.actif ? -1 : 1;
                return a.nom.toLowerCase().compareTo(b.nom.toLowerCase());
              });
            return ListeAdaptative(
              bas: 96,
              children: [
                GrilleAdaptative(
                  largeurMinCase: 320,
                  maxColonnes: 3,
                  espacement: AppSpacing.sm,
                  children: [
                for (final (i, produit) in tries.indexed)
                  FadeSlideIn(
                    index: i,
                    child: AppCard(
                      onTap: () => context.push(AppRouter.produitPath(produit.id)),
                      child: Opacity(
                        opacity: produit.actif ? 1 : 0.55,
                        child: Row(
                          children: [
                            if (categorie != null) ...[
                              PhotoProduit(chemin: produit.cheminPhoto, graine: produit.nom, categorie: categorie, taille: 48),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(produit.nom, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  Text(formatAmount(produit.prix), style: AppTypography.amountInline),
                                  Text(
                                    produit.periodicite.plan(l10n, produit.echeances, formatAmount(produit.montantEcheance)),
                                    style: AppTypography.micro.copyWith(color: AppColors.indigo),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (!produit.actif) AppPill(label: l10n.shopProductHidden),
                            const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


enum _FiltreProduits { tous, enVente, retires }

/// Bureau : chiffres, filtre et recherche, tableau paginé du catalogue.
class _ProduitsBureau extends ConsumerStatefulWidget {
  const _ProduitsBureau();

  @override
  ConsumerState<_ProduitsBureau> createState() => _ProduitsBureauState();
}

class _ProduitsBureauState extends ConsumerState<_ProduitsBureau> {
  var _filtre = _FiltreProduits.tous;
  var _recherche = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final produitsAsync = ref.watch(produitsBoutiqueProvider);
    final categorieBoutique = ref.watch(currentBoutiqueProvider).value?.categorie ?? CategorieBoutique.autre;
    return PageCarnet(
      titre: l10n.shopProductsTitle,
      largeurMax: AppLayout.contentMax + 240,
      actions: [
        ActionCarnet(libelle: l10n.shopProductAdd, icone: Icons.add_rounded, principale: true, onTap: () => context.push(AppRouter.nouveauProduitPath)),
      ],
      enfants: [
        produitsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(produitsBoutiqueProvider)),
          data: (produits) {
            final enVente = produits.where((p) => p.actif).length;
            final surCommande = produits.where((p) => p.actif && p.disponibilite == DisponibiliteProduit.surCommande).length;
            final q = _recherche.trim().toLowerCase();
            final lignes = produits
                .where((p) => switch (_filtre) {
                      _FiltreProduits.tous => true,
                      _FiltreProduits.enVente => p.actif,
                      _FiltreProduits.retires => !p.actif,
                    })
                .where((p) => q.isEmpty || p.nom.toLowerCase().contains(q))
                .toList()
              ..sort((a, b) {
                if (a.actif != b.actif) return a.actif ? -1 : 1;
                return a.nom.toLowerCase().compareTo(b.nom.toLowerCase());
              });
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BandeChiffres(chiffres: [
                  ChiffreCle(libelle: l10n.productsOnSale, valeur: '$enVente', icone: Icons.storefront_outlined, couleur: AppColors.success),
                  ChiffreCle(libelle: l10n.productAvailabilityOnOrder, valeur: '$surCommande', icone: Icons.local_shipping_outlined),
                  ChiffreCle(libelle: l10n.shopProductHidden, valeur: '${produits.length - enVente}', icone: Icons.visibility_off_outlined),
                ]),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    SegmentCarnet<_FiltreProduits>(
                      valeurs: _FiltreProduits.values,
                      choisie: _filtre,
                      libelle: (f) => switch (f) {
                        _FiltreProduits.tous => l10n.productsAll,
                        _FiltreProduits.enVente => l10n.productsOnSale,
                        _FiltreProduits.retires => l10n.shopProductHidden,
                      },
                      onChanged: (f) => setState(() => _filtre = f),
                    ),
                    const Spacer(),
                    ChampRecherche(indice: l10n.productsSearch, onChanged: (v) => setState(() => _recherche = v)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TableauDonnees<Produit>(
                  lignes: lignes,
                  onTap: (p) => context.push(AppRouter.produitPath(p.id)),
                  vide: EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: l10n.shopProductsEmptyTitle,
                    message: l10n.shopProductsEmpty,
                    actionLabel: l10n.shopProductAdd,
                    onAction: () => context.push(AppRouter.nouveauProduitPath),
                  ),
                  colonnes: [
                    ColonneTableau(
                      libelle: l10n.ordersColProduct,
                      flex: 4,
                      tri: (a, b) => a.nom.toLowerCase().compareTo(b.nom.toLowerCase()),
                      cellule: (p) => Opacity(
                        opacity: p.actif ? 1 : 0.55,
                        child: Row(
                          children: [
                            PhotoProduit(chemin: p.cheminPhoto, graine: p.nom, categorie: p.categorie ?? categorieBoutique, taille: 40),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: CelluleTitre(titre: p.nom, sousTitre: (p.categorie ?? categorieBoutique).label(l10n)),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ColonneTableau(
                      libelle: l10n.productsColPrice,
                      flex: 2,
                      alignement: Alignment.centerRight,
                      marge: const EdgeInsets.only(right: AppSpacing.xl),
                      tri: (a, b) => a.prix.compareTo(b.prix),
                      cellule: (p) => Text(formatAmount(p.prix), style: AppTypography.amountInline.copyWith(fontSize: 14.5)),
                    ),
                    ColonneTableau(
                      libelle: l10n.productsColPlan,
                      flex: 3,
                      cellule: (p) => Text(
                        p.periodicite.plan(l10n, p.echeances, formatAmount(p.montantEcheance)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body.copyWith(fontSize: 14, color: AppColors.indigo),
                      ),
                    ),
                    ColonneTableau(
                      libelle: l10n.productsColAvailability,
                      largeur: 150,
                      cellule: (p) => AppPill(
                        label: p.disponibilite == DisponibiliteProduit.surCommande ? l10n.productAvailabilityOnOrder : l10n.productAvailabilityInStock,
                        tone: p.disponibilite == DisponibiliteProduit.surCommande ? AppTone.info : AppTone.success,
                      ),
                    ),
                    ColonneTableau(
                      libelle: l10n.ordersColStatus,
                      largeur: 120,
                      cellule: (p) => AppPill(label: p.actif ? l10n.productsOnSale : l10n.shopProductHidden, tone: p.actif ? AppTone.success : AppTone.neutral),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
