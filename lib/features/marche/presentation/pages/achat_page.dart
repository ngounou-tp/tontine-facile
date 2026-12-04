import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Un achat à crédit, côté client. Une question : « où en suis-je, et que
/// dois-je faire maintenant ? » — l'état et l'action du moment en tête,
/// puis le plan, les paiements et le contact de la boutique.
class AchatPage extends ConsumerWidget {
  const AchatPage({required this.commandeId, super.key});

  final String commandeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final achatAsync = ref.watch(achatProvider(commandeId));

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.achatsPath),
        ),
        title: Text(l10n.purchaseTitle),
      ),
      body: SafeArea(
        child: achatAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(mesAchatsProvider)),
          data: (achat) => achat == null
              ? ErrorView(message: l10n.purchaseNotFound)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
                  children: [
                    _EnTete(achat: achat),
                    const SizedBox(height: AppSpacing.md),
                    _ActionDuMoment(achat: achat),
                    if (achat.plan.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: l10n.purchasePlanSection),
                      AppCard(child: PlanPaiement(commande: achat)),
                    ],
                    if (achat.paiements.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: l10n.purchasePaymentsSection(achat.paiements.length)),
                      AppCard(
                        child: Column(
                          children: [
                            for (final (i, paiement) in achat.paiements.indexed) ...[
                              if (i > 0) const Divider(height: 1),
                              LignePaiement(paiement: paiement),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: LigneContact(
                        titre: l10n.purchaseShopContact,
                        nom: achat.nomBoutique,
                        telephone: achat.telephoneBoutique,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.purchaseRequestedOn(formatDate(achat.creeLe)),
                      style: AppTypography.micro,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _EnTete extends StatelessWidget {
  const _EnTete({required this.achat});

  final Commande achat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enCours = achat.statut != StatutCommande.enAttente && achat.statut != StatutCommande.refusee;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(achat.nomProduit, style: AppTypography.sectionTitle),
                    Text(achat.nomBoutique, style: AppTypography.secondary),
                  ],
                ),
              ),
              StatutCommandePill(statut: achat.statut),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(formatAmount(achat.total), style: AppTypography.amountXl),
          Text(
            achat.periodicite.plan(l10n, achat.echeances, formatAmount(achat.montantEcheance)),
            style: AppTypography.secondary.copyWith(color: AppColors.indigo),
          ),
          if (enCours) ...[
            const SizedBox(height: AppSpacing.md),
            ProgressionAchat(commande: achat),
            if (achat.enSequestre > 0 || achat.enVerification > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xxs,
                children: [
                  if (achat.enSequestre > 0)
                    _Detail(icone: Icons.verified_user_outlined, texte: l10n.purchaseHeldInEscrow(formatAmount(achat.enSequestre))),
                  if (achat.enVerification > 0)
                    _Detail(icone: Icons.hourglass_top_rounded, texte: l10n.purchaseBeingChecked(formatAmount(achat.enVerification))),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icone, required this.texte});

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: AppColors.slate),
        const SizedBox(width: 4),
        Flexible(child: Text(texte, style: AppTypography.micro)),
      ],
    );
  }
}

/// L'état de l'achat expliqué en une phrase, et ce qu'on peut faire.
class _ActionDuMoment extends ConsumerWidget {
  const _ActionDuMoment({required this.achat});

  final Commande achat;

  Future<void> _retirer(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.purchaseWithdrawTitle,
      message: l10n.purchaseWithdrawMessage,
      libelleConfirmation: l10n.purchaseWithdraw,
      destructif: true,
    );
    if (!ok || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.annulerDemande(achat.id), succes: l10n.purchaseWithdrawn);
  }

  Future<void> _confirmerReception(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.purchaseConfirmReceptionTitle,
      message: l10n.purchaseConfirmReceptionMessage(achat.nomBoutique),
      libelleConfirmation: l10n.purchaseConfirmReception,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.confirmerReception(achat.id),
      succes: l10n.purchaseReceptionConfirmed,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _signalerProbleme(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.purchaseReportTitle,
      indication: l10n.purchaseReportHint,
      confirmer: l10n.purchaseReport,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.signalerProbleme(achat.id, motif), succes: l10n.purchaseReported);
  }

  Future<void> _leverProbleme(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await lancerAction(context, ref, (depot) => depot.leverProbleme(achat.id), succes: l10n.purchaseProblemResolved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    final signaler = AppButton(
      label: l10n.purchaseReport,
      icon: Icons.flag_outlined,
      variant: AppButtonVariant.tertiary,
      onPressed: occupe ? null : () => _signalerProbleme(context, ref),
    );

    return switch (achat.statut) {
      StatutCommande.enAttente => _Encart(
          icone: Icons.hourglass_top_rounded,
          couleur: AppColors.warning,
          titre: l10n.purchasePendingTitle,
          texte: l10n.purchasePendingMessage(achat.nomBoutique),
          actions: [
            AppButton(
              label: l10n.purchaseWithdraw,
              variant: AppButtonVariant.destructive,
              onPressed: occupe ? null : () => _retirer(context, ref),
            ),
          ],
        ),
      StatutCommande.refusee => _Encart(
          icone: Icons.block_rounded,
          couleur: AppColors.danger,
          titre: l10n.purchaseRejectedTitle,
          texte: achat.motif ?? l10n.purchaseRejectedNoReason,
          actions: [
            AppButton(
              label: l10n.purchasesExplore,
              variant: AppButtonVariant.secondary,
              onPressed: () => context.go(AppRouter.marchePath),
            ),
          ],
        ),
      StatutCommande.annulee => _Encart(
          icone: Icons.do_not_disturb_on_outlined,
          couleur: AppColors.slate,
          titre: l10n.purchaseCancelledTitle,
          texte: [
            if (achat.motif != null) achat.motif!,
            if (achat.paiements.any((p) => p.statut == StatutPaiementCommande.rembourse)) l10n.purchaseRefunded,
          ].join('\n').ifEmpty(l10n.purchaseCancelledMessage),
        ),
      StatutCommande.enCours => _Encart(
          icone: Icons.payments_outlined,
          couleur: AppColors.indigo,
          titre: _titreEnCours(l10n),
          texte: l10n.purchaseActiveMessage,
          actions: [
            AppButton(
              label: l10n.purchasePay,
              icon: Icons.arrow_forward_rounded,
              iconEnFin: true,
              onPressed: achat.payable > 0 ? () => context.push(AppRouter.payerAchatPath(achat.id)) : null,
            ),
            if (achat.payable == 0)
              Text(l10n.purchaseAllDeclared, style: AppTypography.micro, textAlign: TextAlign.center),
            signaler,
          ],
        ),
      StatutCommande.soldee => _Encart(
          icone: Icons.inventory_2_outlined,
          couleur: AppColors.success,
          titre: l10n.purchasePaidTitle,
          texte: achat.remiseSignaleeLe == null
              ? l10n.purchasePaidWaitingHandover(achat.nomBoutique)
              : l10n.purchaseHandedOver(
                  formatDate(achat.remiseSignaleeLe!),
                  formatDate(achat.remiseSignaleeLe!.add(const Duration(days: 7))),
                ),
          actions: [
            AppButton(
              label: l10n.purchaseConfirmReception,
              icon: Icons.check_rounded,
              busy: occupe,
              onPressed: occupe ? null : () => _confirmerReception(context, ref),
            ),
            signaler,
          ],
        ),
      StatutCommande.livree => _Encart(
          icone: Icons.verified_rounded,
          couleur: AppColors.success,
          titre: l10n.purchaseDeliveredTitle,
          texte: l10n.purchaseDeliveredMessage(achat.cloturee == null ? '' : formatDate(achat.cloturee!)),
        ),
      StatutCommande.litige => _Encart(
          icone: Icons.report_gmailerrorred_rounded,
          couleur: AppColors.danger,
          titre: l10n.purchaseDisputeTitle,
          texte: '${achat.motif ?? ''}\n${l10n.purchaseDisputeMessage}'.trim(),
          actions: [
            AppButton(
              label: l10n.purchaseResolveProblem,
              variant: AppButtonVariant.secondary,
              onPressed: occupe ? null : () => _leverProbleme(context, ref),
            ),
          ],
        ),
    };
  }

  String _titreEnCours(AppLocalizations l10n) {
    final retard = achat.retard(DateTime.now());
    if (retard > 0) return l10n.purchaseLate(formatAmount(retard));
    final prochaine = achat.prochaineEcheance;
    if (prochaine == null) return l10n.orderStatusActive;
    return l10n.purchaseNextInstallment(
      formatAmount(prochaine.montant - prochaine.couvert),
      formatEcheanceRelative(prochaine.date),
    );
  }
}

class _Encart extends StatelessWidget {
  const _Encart({
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.texte,
    this.actions = const [],
  });

  final IconData icone;
  final Color couleur;
  final String titre;
  final String texte;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: couleur.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: couleur),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titre, style: AppTypography.bodyStrong),
                    const SizedBox(height: 2),
                    Text(texte, style: AppTypography.secondary),
                  ],
                ),
              ),
            ],
          ),
          for (final action in actions) ...[
            const SizedBox(height: AppSpacing.sm),
            action,
          ],
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String remplacement) => isEmpty ? remplacement : this;
}
