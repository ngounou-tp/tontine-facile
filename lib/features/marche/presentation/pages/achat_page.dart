import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/documents/documents_pdf.dart';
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
                    if (achat.reechelonnementPropose case final proposition?) ...[
                      const SizedBox(height: AppSpacing.md),
                      CarteReechelonnement(
                        proposition: proposition,
                        reste: achat.reste,
                        onRepondre: (accepter) => lancerAction(
                          context,
                          ref,
                          (depot) => depot.repondreReechelonnement(proposition.id, accepter: accepter),
                          succes: accepter ? l10n.rescheduleAccepted : l10n.rescheduleRefused,
                        ),
                      ),
                    ],
                    if (achat.plan.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: l10n.purchasePlanSection),
                      AppCard(child: PlanPaiement(plan: achat.plan)),
                    ],
                    if (achat.penalites.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: l10n.feesSection),
                      AppCard(
                        child: Column(
                          children: [
                            for (final (i, penalite) in achat.penalites.indexed) ...[
                              if (i > 0) const Divider(height: 1),
                              LignePenalite(
                                penalite: penalite,
                                actions: penalite.statut == StatutPenalite.due && penalite.reponse == null
                                    ? Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton.icon(
                                          icon: const Icon(Icons.gavel_rounded, size: 18),
                                          label: Text(l10n.feeContest),
                                          onPressed: () => _contester(context, ref, penalite),
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (achat.paiements.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: l10n.purchasePaymentsSection(achat.paiements.length)),
                      AppCard(
                        child: Column(
                          children: [
                            for (final (i, paiement) in achat.paiements.indexed) ...[
                              if (i > 0) const Divider(height: 1),
                              LignePaiement(
                                paiement: paiement,
                                onRecu: paiement.statut.acquis
                                    ? () => partagerDocument(
                                          context,
                                          () => DocumentsPdf.recu(achat, paiement),
                                          'recu-${paiement.numeroRecu}.pdf',
                                        )
                                    : null,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (achat.conditionsAccepteesLe != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(title: l10n.planTermsTitle),
                      AppCard(child: CarteConditions(conditions: achat.conditions, accepteesLe: achat.conditionsAccepteesLe)),
                    ],
                    if (achat.paye > 0) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        label: l10n.docAttestationButton,
                        icon: Icons.picture_as_pdf_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => partagerDocument(
                          context,
                          () => DocumentsPdf.attestation(achat),
                          'attestation-${achat.nomProduit.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')}.pdf',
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

Future<void> _contester(BuildContext context, WidgetRef ref, PenaliteCommande penalite) async {
  final l10n = context.l10n;
  final motif = await demanderMotif(
    context,
    titre: l10n.feeContestTitle,
    indication: l10n.feeContestHint,
    confirmer: l10n.feeContest,
  );
  if (motif == null || !context.mounted) return;
  await lancerAction(context, ref, (depot) => depot.contesterPenalite(penalite.id, motif), succes: l10n.feeContested);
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
            ProgressionAchat.de(achat),
            if (achat.enSequestre > 0 || achat.enVerification > 0 || achat.enCoursFournisseur > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xxs,
                children: [
                  if (achat.enSequestre > 0)
                    _Detail(icone: Icons.verified_user_outlined, texte: l10n.purchaseHeldInEscrow(formatAmount(achat.enSequestre))),
                  if (achat.enVerification > 0)
                    _Detail(icone: Icons.hourglass_top_rounded, texte: l10n.purchaseBeingChecked(formatAmount(achat.enVerification))),
                  if (achat.enCoursFournisseur > 0)
                    _Detail(icone: Icons.phonelink_ring_outlined, texte: l10n.purchaseProviderPending(formatAmount(achat.enCoursFournisseur))),
                  if (achat.penalitesDues > 0)
                    _Detail(icone: Icons.timer_off_outlined, texte: l10n.purchaseFeesIncluded(formatAmount(achat.penalitesDues))),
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

  Future<void> _accepterVente(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final jeton = achat.jetonLien;
    if (jeton == null) return;
    final ok = await confirmer(
      context,
      titre: l10n.saleAcceptTitle,
      message: l10n.saleAcceptMessage(achat.nomBoutique),
      libelleConfirmation: l10n.saleAccept,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(context, ref, (depot) => depot.accepterLien(jeton), succes: l10n.saleAccepted);
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _abandonner(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final apercu = achat.repartitionAbandon;
    final motif = await demanderMotif(
      context,
      titre: l10n.abandonTitle,
      message: texteRepartition(l10n, apercu, client: true),
      indication: l10n.abandonHint,
      confirmer: l10n.abandonConfirm,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerActionValeur(context, ref, (depot) => depot.abandonner(achat.id, motif), succes: l10n.abandonDone);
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
      StatutCommande.enAttente when achat.origine == OrigineCommande.boutique => _Encart(
          icone: Icons.storefront_outlined,
          couleur: AppColors.indigo,
          titre: l10n.saleProposedTitle(achat.nomBoutique),
          texte: l10n.saleProposedMessage,
          enfant: CarteConditions(conditions: achat.conditions),
          actions: [
            AppButton(
              label: l10n.saleAccept,
              icon: Icons.check_rounded,
              busy: occupe,
              onPressed: occupe || achat.jetonLien == null ? null : () => _accepterVente(context, ref),
            ),
            AppButton(
              label: l10n.saleDecline,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _retirer(context, ref),
            ),
          ],
        ),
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
          titre: achat.abandonneePar == null ? l10n.purchaseCancelledTitle : l10n.abandonedTitle,
          texte: [
            if (achat.motif != null) achat.motif!,
            if (achat.abandonneePar != null)
              texteRepartition(
                l10n,
                RepartitionAbandon(
                  retenue: achat.retenue,
                  rembourse: achat.paiements.fold(0, (t, p) => t + p.montantRembourse),
                  remboursementDu: achat.remboursementDu,
                  avoir: achat.avoir,
                ),
                client: true,
                passe: true,
              )
            else if (achat.paiements.any((p) => p.statut == StatutPaiementCommande.rembourse))
              l10n.purchaseRefunded,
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
              Text(
                achat.enCoursFournisseur > 0 ? l10n.purchaseProviderPendingHint : l10n.purchaseAllDeclared,
                style: AppTypography.micro,
                textAlign: TextAlign.center,
              ),
            signaler,
            AppButton(
              label: l10n.abandonButton,
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _abandonner(context, ref),
            ),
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
            if (achat.cheminPhotoRemise case final photo?)
              AppButton(
                label: l10n.handoverViewPhoto,
                icon: Icons.photo_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: () => montrerPreuve(context, photo),
              ),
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
          texte: [
            if (achat.motif != null) achat.motif!,
            if (achat.reponseProbleme != null) l10n.disputeShopAnswer(achat.reponseProbleme!) else l10n.purchaseDisputeMessage,
          ].join('\n'),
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
    this.enfant,
  });

  final IconData icone;
  final Color couleur;
  final String titre;
  final String texte;
  final List<Widget> actions;
  final Widget? enfant;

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
          if (enfant != null) ...[
            const SizedBox(height: AppSpacing.sm),
            enfant!,
          ],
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
