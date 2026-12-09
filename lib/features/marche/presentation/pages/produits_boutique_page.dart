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
                Text(l10n.shopProductsHint, style: AppTypography.secondary),
                const SizedBox(height: AppSpacing.md),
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
