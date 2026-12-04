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

/// Une commande, côté boutique : la décision ou la vérification du moment
/// en tête, puis le client, le plan et l'historique des paiements.
class CommandeBoutiquePage extends ConsumerWidget {
  const CommandeBoutiquePage({required this.commandeId, super.key});

  final String commandeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commandeAsync = ref.watch(commandeBoutiqueProvider(commandeId));
    final occupe = ref.watch(actionMarcheProvider).isLoading;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.commandesBoutiquePath),
        ),
        title: Text(l10n.shopOrderTitle),
      ),
      body: SafeArea(
        child: commandeAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur)),
          data: (commande) {
            if (commande == null) return ErrorView(message: l10n.purchaseNotFound);
            final ouverte = commande.statut == StatutCommande.enCours ||
                commande.statut == StatutCommande.soldee ||
                commande.statut == StatutCommande.litige;
            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
              children: [
                _Resume(commande: commande),
                const SizedBox(height: AppSpacing.md),
                _Decision(commande: commande, occupe: occupe),
                if (commande.message != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.slate, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(commande.message!, style: AppTypography.body)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: LigneContact(
                    titre: l10n.shopOrderCustomer,
                    nom: commande.nomClient,
                    telephone: commande.telephoneClient,
                  ),
                ),
                if (commande.plan.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(title: l10n.purchasePlanSection),
                  AppCard(child: PlanPaiement(commande: commande)),
                ],
                if (commande.paiements.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(title: l10n.purchasePaymentsSection(commande.paiements.length)),
                  AppCard(
                    child: Column(
                      children: [
                        for (final (i, paiement) in commande.paiements.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          LignePaiement(
                            paiement: paiement,
                            actions: paiement.statut == StatutPaiementCommande.enAttente
                                ? _ExamenPaiement(paiement: paiement, occupe: occupe)
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (ouverte) ...[
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: l10n.shopOrderCancel,
                    variant: AppButtonVariant.destructive,
                    onPressed: occupe ? null : () => _annuler(context, ref, commande),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    commande.enSequestre > 0
                        ? l10n.shopOrderCancelRefundHint(formatAmount(commande.enSequestre))
                        : l10n.shopOrderCancelHint,
                    style: AppTypography.micro,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _annuler(BuildContext context, WidgetRef ref, Commande commande) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.shopOrderCancelTitle,
      indication: l10n.shopOrderCancelReasonHint,
      confirmer: l10n.shopOrderCancel,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.annulerCommande(commande.id, motif), succes: l10n.shopOrderCancelled);
  }
}

class _Resume extends StatelessWidget {
  const _Resume({required this.commande});

  final Commande commande;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final acceptee = commande.statut != StatutCommande.enAttente && commande.statut != StatutCommande.refusee;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(commande.nomProduit, style: AppTypography.sectionTitle)),
              StatutCommandePill(statut: commande.statut),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(formatAmount(commande.total), style: AppTypography.amountXl),
          Text(
            commande.periodicite.plan(l10n, commande.echeances, formatAmount(commande.montantEcheance)),
            style: AppTypography.secondary.copyWith(color: AppColors.indigo),
          ),
          if (acceptee) ...[
            const SizedBox(height: AppSpacing.md),
            ProgressionAchat(commande: commande),
            if (commande.enSequestre > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.shopOrderEscrowHeld(formatAmount(commande.enSequestre)), style: AppTypography.micro),
            ],
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.purchaseRequestedOn(formatDate(commande.creeLe)), style: AppTypography.micro),
        ],
      ),
    );
  }
}

/// Ce que la boutique doit décider maintenant, selon l'état.
class _Decision extends ConsumerWidget {
  const _Decision({required this.commande, required this.occupe});

  final Commande commande;
  final bool occupe;

  Future<void> _accepter(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.shopOrderAcceptTitle,
      message: l10n.shopOrderAcceptMessage(
        commande.nomClient,
        commande.periodicite.plan(l10n, commande.echeances, formatAmount(commande.montantEcheance)),
      ),
      libelleConfirmation: l10n.shopOrderAccept,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.repondreDemande(commande.id, accepter: true),
      succes: l10n.shopOrderAccepted,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _refuser(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.shopOrderRejectTitle,
      indication: l10n.shopOrderRejectHint,
      confirmer: l10n.shopOrderReject,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerAction(
      context,
      ref,
      (depot) => depot.repondreDemande(commande.id, accepter: false, motif: motif),
      succes: l10n.shopOrderRejected,
    );
  }

  Future<void> _remettre(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.shopOrderHandoverTitle,
      message: l10n.shopOrderHandoverMessage(commande.nomClient),
      libelleConfirmation: l10n.shopOrderHandover,
    );
    if (!ok || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.signalerRemise(commande.id), succes: l10n.shopOrderHandedOver);
  }

  Future<void> _liberer(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.confirmerReception(commande.id),
      succes: l10n.shopOrderReleased,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    switch (commande.statut) {
      case StatutCommande.enAttente:
        return _Bloc(
          couleur: AppColors.warning,
          titre: l10n.shopOrderNewTitle,
          texte: l10n.shopOrderNewMessage,
          actions: [
            AppButton(
              label: l10n.shopOrderAccept,
              icon: Icons.check_rounded,
              onPressed: occupe ? null : () => _accepter(context, ref),
            ),
            AppButton(
              label: l10n.shopOrderReject,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _refuser(context, ref),
            ),
          ],
        );
      case StatutCommande.soldee:
        final remise = commande.remiseSignaleeLe;
        if (remise == null) {
          return _Bloc(
            couleur: AppColors.success,
            titre: l10n.shopOrderPaidTitle,
            texte: l10n.shopOrderPaidMessage,
            actions: [
              AppButton(
                label: l10n.shopOrderHandover,
                icon: Icons.inventory_2_outlined,
                onPressed: occupe ? null : () => _remettre(context, ref),
              ),
            ],
          );
        }
        final liberable = commande.liberableParBoutique(DateTime.now());
        return _Bloc(
          couleur: AppColors.success,
          titre: l10n.shopOrderWaitingConfirmationTitle,
          texte: liberable
              ? l10n.shopOrderReleaseAllowed
              : l10n.shopOrderReleaseFrom(formatDate(remise.add(const Duration(days: 7)))),
          actions: [
            if (liberable)
              AppButton(
                label: l10n.shopOrderRelease,
                icon: Icons.lock_open_rounded,
                busy: occupe,
                onPressed: occupe ? null : () => _liberer(context, ref),
              ),
          ],
        );
      case StatutCommande.litige:
        return _Bloc(
          couleur: AppColors.danger,
          titre: l10n.shopOrderDisputeTitle,
          texte: '${commande.motif ?? ''}\n${l10n.shopOrderDisputeMessage}'.trim(),
        );
      case StatutCommande.enCours:
        final retard = commande.retard(DateTime.now());
        final prochaine = commande.prochaineEcheance;
        return _Bloc(
          couleur: retard > 0 ? AppColors.danger : AppColors.indigo,
          titre: retard > 0
              ? l10n.shopOrderLate(formatAmount(retard))
              : prochaine == null
                  ? l10n.orderStatusActive
                  : l10n.shopOrderNextDue(
                      formatAmount(prochaine.montant - prochaine.couvert),
                      formatEcheanceRelative(prochaine.date),
                    ),
          texte: commande.aVerifier.isEmpty ? l10n.shopOrderActiveMessage : l10n.shopOrderCheckBelow,
        );
      case StatutCommande.refusee:
      case StatutCommande.annulee:
      case StatutCommande.livree:
        return _Bloc(
          couleur: commande.statut == StatutCommande.livree ? AppColors.success : AppColors.slate,
          titre: commande.statut.label(l10n),
          texte: commande.motif ??
              (commande.statut == StatutCommande.livree ? l10n.shopOrderDeliveredMessage : l10n.shopOrderClosedMessage),
        );
    }
  }
}

class _Bloc extends StatelessWidget {
  const _Bloc({required this.couleur, required this.titre, required this.texte, this.actions = const []});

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
          Text(titre, style: AppTypography.bodyStrong),
          const SizedBox(height: 2),
          Text(texte, style: AppTypography.secondary),
          for (final action in actions) ...[
            const SizedBox(height: AppSpacing.sm),
            action,
          ],
        ],
      ),
    );
  }
}

/// Confirmer ou contester un paiement déclaré hors application.
class _ExamenPaiement extends ConsumerWidget {
  const _ExamenPaiement({required this.paiement, required this.occupe});

  final PaiementCommande paiement;
  final bool occupe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: occupe
                ? null
                : () async {
                    final motif = await demanderMotif(
                      context,
                      titre: l10n.shopPaymentContestTitle,
                      indication: l10n.shopPaymentContestHint,
                      confirmer: l10n.shopPaymentContest,
                      destructif: true,
                    );
                    if (motif == null || !context.mounted) return;
                    await lancerAction(
                      context,
                      ref,
                      (depot) => depot.examinerPaiement(paiement.id, confirmer: false, motif: motif),
                      succes: l10n.shopPaymentContested,
                    );
                  },
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, shape: const StadiumBorder()),
            child: Text(l10n.shopPaymentContest),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FilledButton(
            onPressed: occupe
                ? null
                : () => lancerAction(
                      context,
                      ref,
                      (depot) => depot.examinerPaiement(paiement.id, confirmer: true),
                      succes: l10n.shopPaymentConfirmed(formatAmount(paiement.montant)),
                    ),
            style: FilledButton.styleFrom(backgroundColor: AppColors.success, shape: const StadiumBorder()),
            child: Text(l10n.shopPaymentConfirm),
          ),
        ),
      ],
    );
  }
}
