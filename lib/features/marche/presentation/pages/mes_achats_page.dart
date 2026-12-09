import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/brand_backdrop.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';
import '../../../notifications/presentation/widgets/bouton_notifications.dart';

/// Mes achats à crédit. Une question : « combien dois-je payer, et
/// quand ? » — d'où le total restant en tête, puis ce qui est à payer.
class MesAchatsPage extends ConsumerWidget {
  const MesAchatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final achatsAsync = ref.watch(mesAchatsProvider);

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
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.marchePath),
        ),
        title: Text(l10n.purchasesTitle),
        actions: [
          const BoutonNotifications(),
          IconButton(
            tooltip: l10n.marketTitle,
            icon: const Icon(Icons.storefront_outlined),
            onPressed: () => context.go(AppRouter.marchePath),
          ),
        ],
      ),
      body: SafeArea(
        child: achatsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(mesAchatsProvider)),
          data: (achats) {
            if (achats.isEmpty) {
              return EmptyState(
                icon: Icons.shopping_bag_outlined,
                title: l10n.purchasesEmptyTitle,
                message: l10n.purchasesEmpty,
                actionLabel: l10n.purchasesExplore,
                onAction: () => context.go(AppRouter.marchePath),
              );
            }
            final aPayer = achats.where((c) => c.statut == StatutCommande.enCours || c.statut == StatutCommande.litige).toList();
            final enAttente = achats.where((c) => c.statut == StatutCommande.enAttente || c.statut == StatutCommande.soldee).toList();
            final termines = achats.where((c) => c.statut.terminee).toList();
            var rang = 0;
            return ListeAdaptative(
              children: [
                FadeSlideIn(index: rang++, child: _Synthese(achats: achats)),
                for (final (titre, liste) in [
                  (l10n.purchasesToPay, aPayer),
                  (l10n.purchasesWaiting, enAttente),
                  (l10n.purchasesDone, termines),
                ])
                  if (liste.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    SectionHeader(title: titre),
                    GrilleAdaptative(
                      largeurMinCase: 340,
                      maxColonnes: 3,
                      espacement: AppSpacing.sm,
                      children: [
                        for (final achat in liste) FadeSlideIn(index: rang++, child: _CarteAchat(achat: achat)),
                      ],
                    ),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Le chiffre qui compte : ce qui reste à payer, sur fond de marque.
class _Synthese extends StatelessWidget {
  const _Synthese({required this.achats});

  final List<Commande> achats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actifs = achats.where((c) => c.statut == StatutCommande.enCours || c.statut == StatutCommande.litige);
    final reste = actifs.fold(0, (total, c) => total + c.reste);
    final paye = achats.where((c) => c.statut != StatutCommande.annulee).fold(0, (total, c) => total + c.paye);
    final prochaines = [
      for (final c in actifs)
        if (c.prochaineEcheance != null) (commande: c, echeance: c.prochaineEcheance!),
    ]..sort((a, b) => a.echeance.date.compareTo(b.echeance.date));
    final prochaine = prochaines.firstOrNull;
    final enSequestre = achats.fold(0, (total, c) => total + c.enSequestre);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: BrandBackdrop(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.purchasesLeftToPay, style: AppTypography.onBrand),
              const SizedBox(height: AppSpacing.xxs),
              Text(formatAmount(reste), style: AppTypography.amountXl.copyWith(color: AppColors.surface)),
              const SizedBox(height: AppSpacing.sm),
              if (prochaine != null)
                Text(
                  l10n.purchasesNextDue(
                    formatAmount(prochaine.echeance.montant - prochaine.echeance.couvert),
                    formatEcheanceRelative(prochaine.echeance.date),
                    prochaine.commande.nomProduit,
                  ),
                  style: AppTypography.onBrand,
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(child: _Chiffre(label: l10n.purchasesPaidTotal, valeur: formatAmount(paye))),
                  Expanded(child: _Chiffre(label: l10n.purchasesInEscrow, valeur: formatAmount(enSequestre))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chiffre extends StatelessWidget {
  const _Chiffre({required this.label, required this.valeur});

  final String label;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.micro.copyWith(color: AppColors.onInkMuted)),
        Text(valeur, style: AppTypography.amountInline.copyWith(color: AppColors.surface)),
      ],
    );
  }
}

class _CarteAchat extends StatelessWidget {
  const _CarteAchat({required this.achat});

  final Commande achat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prochaine = achat.statut == StatutCommande.enCours ? achat.prochaineEcheance : null;
    final retard = achat.statut == StatutCommande.enCours ? achat.retard(DateTime.now()) : 0;
    return AppCard(
      onTap: () => context.push(AppRouter.achatPath(achat.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(achat.nomProduit, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(achat.nomBoutique, style: AppTypography.secondary, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              StatutCommandePill(statut: achat.statut),
            ],
          ),
          if (achat.statut != StatutCommande.enAttente && achat.statut != StatutCommande.refusee) ...[
            const SizedBox(height: AppSpacing.sm),
            ProgressionAchat.de(achat),
          ],
          if (retard > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.purchaseLate(formatAmount(retard)), style: AppTypography.label.copyWith(color: AppColors.danger)),
          ] else if (prochaine != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.purchaseNextInstallment(formatAmount(prochaine.montant - prochaine.couvert), formatEcheanceRelative(prochaine.date)),
              style: AppTypography.label.copyWith(color: AppColors.indigo),
            ),
          ] else if (achat.statut == StatutCommande.soldee) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.purchaseConfirmReceptionHint, style: AppTypography.label.copyWith(color: AppColors.success)),
          ],
        ],
      ),
    );
  }
}
