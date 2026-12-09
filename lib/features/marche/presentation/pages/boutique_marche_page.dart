import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Vitrine d'une boutique : qui elle est, puis ses produits avec, pour
/// chacun, le prix et le plan de paiement — ce qui décide l'achat.
class BoutiqueMarchePage extends ConsumerWidget {
  const BoutiqueMarchePage({required this.boutiqueId, super.key});

  final String boutiqueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boutique = ref.watch(boutiquesMarcheProvider).value?.where((b) => b.id == boutiqueId).firstOrNull;
    final produitsAsync = ref.watch(produitsMarcheProvider(boutiqueId));

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(boutique?.nom ?? l10n.marketTitle, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: produitsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(
            message: messageErreurAuth(erreur),
            onRetry: () => ref.invalidate(produitsMarcheProvider(boutiqueId)),
          ),
          data: (produits) => ListeAdaptative(
            children: [
              if (boutique != null) FadeSlideIn(index: 0, child: _EnTeteBoutique(boutique: boutique)),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.marketProductsSection(produits.length)),
              if (produits.isEmpty)
                EmptyState(icon: Icons.inventory_2_outlined, message: l10n.marketNoProducts, compact: true)
              else
                // Une vitrine : une colonne au téléphone, jusqu'à trois
                // produits par rangée sur grand écran.
                GrilleAdaptative(
                  largeurMinCase: 300,
                  maxColonnes: 3,
                  espacement: AppSpacing.sm,
                  children: [
                    for (final (index, produit) in produits.indexed)
                      FadeSlideIn(index: 1 + index, child: _CarteProduit(produit: produit, boutique: boutique)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnTeteBoutique extends StatelessWidget {
  const _EnTeteBoutique({required this.boutique});

  final BoutiqueMarche boutique;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final telephone = NumeroCameroun.lire(boutique.telephone);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              VisuelProduit(graine: boutique.nom, categorie: boutique.categorie, taille: 64, rayon: 18),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(boutique.nom, style: AppTypography.sectionTitle),
                    Text('${boutique.categorie.label(l10n)} · ${boutique.ville}', style: AppTypography.secondary),
                    if (telephone != null)
                      Text(
                        telephone.affiche,
                        style: AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (boutique.description != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(boutique.description!, style: AppTypography.body),
          ],
        ],
      ),
    );
  }
}

class _CarteProduit extends StatelessWidget {
  const _CarteProduit({required this.produit, required this.boutique});

  final Produit produit;
  final BoutiqueMarche? boutique;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categorie = boutique?.categorie;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (categorie != null) ...[
                PhotoProduit(chemin: produit.cheminPhoto, graine: produit.nom, categorie: categorie, taille: 52),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(produit.nom, style: AppTypography.bodyStrong),
                    if (produit.description != null)
                      Text(produit.description!, style: AppTypography.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(formatAmount(produit.prix), style: AppTypography.amount),
          Text(
            produit.periodicite.plan(l10n, produit.echeances, formatAmount(produit.montantEcheance)),
            style: AppTypography.secondary.copyWith(color: AppColors.indigo, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.marketBuyOnCredit,
            icon: Icons.arrow_forward_rounded,
            iconEnFin: true,
            onPressed: () => context.push(AppRouter.demandeAchatPath(produit.boutiqueId, produit.id)),
          ),
        ],
      ),
    );
  }
}
