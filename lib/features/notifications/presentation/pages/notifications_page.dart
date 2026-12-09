import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/notification_app.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/notifications_providers.dart';

/// Boîte de réception : rappels d'échéance, demandes, paiements, pénalités,
/// versements. Groupée par jour, les non lues marquées d'un point.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notificationsAsync = ref.watch(notificationsProvider);
    final nonLues = ref.watch(notificationsNonLuesProvider);

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(l10n.notificationsTitle),
        actions: [
          if (nonLues > 0)
            TextButton(
              onPressed: () => ref.read(notificationsRepositoryProvider).marquerLues(),
              style: TextButton.styleFrom(foregroundColor: AppColors.surface),
              child: Text(l10n.notificationsMarkAllRead),
            ),
        ],
      ),
      body: SafeArea(
        child: notificationsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(
            message: messageErreurAuth(erreur),
            onRetry: () => ref.invalidate(notificationsProvider),
          ),
          data: (notifications) {
            if (notifications.isEmpty) {
              return EmptyState(
                icon: Icons.notifications_none_rounded,
                title: l10n.notificationsEmptyTitle,
                message: l10n.notificationsEmpty,
              );
            }
            final aujourdhui = DateUtils.dateOnly(DateTime.now());
            String jour(DateTime d) {
              final j = DateUtils.dateOnly(d.toLocal());
              final ecart = aujourdhui.difference(j).inDays;
              final titre = ecart == 0
                  ? l10n.relativeToday
                  : ecart == 1
                      ? l10n.relativeYesterday
                      : formatDate(j);
              // « aujourd'hui » en tête de section : avec sa majuscule.
              return titre.isEmpty ? titre : titre[0].toUpperCase() + titre.substring(1);
            }

            final elements = <Widget>[];
            String? courant;
            for (final n in notifications) {
              final titre = jour(n.creeLe);
              if (titre != courant) {
                courant = titre;
                elements.add(
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                    child: Text(titre, style: AppTypography.overline),
                  ),
                );
              }
              elements.add(_LigneNotification(notification: n));
            }
            return ListView(padding: const EdgeInsets.only(bottom: AppSpacing.xl), children: elements);
          },
        ),
      ),
    );
  }
}

class _LigneNotification extends ConsumerWidget {
  const _LigneNotification({required this.notification});

  final NotificationApp notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final n = notification;
    final (icone, couleur) = _apparence(n.type);
    final details = [
      if (n.libelle != null) n.libelle!,
      if (n.montant != null) formatAmount(n.montant!),
      if (n.echeance != null) formatDateCourte(n.echeance!),
    ].join(' · ');
    return InkWell(
      onTap: () {
        if (!n.lue) ref.read(notificationsRepositoryProvider).marquerLues([n.id]);
        final destination = _destination(n);
        if (destination != null) context.push(destination);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: couleur.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icone, color: couleur, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titreNotification(l10n, n.type),
                    style: n.lue ? AppTypography.body : AppTypography.bodyStrong,
                  ),
                  if (details.isNotEmpty)
                    Text(details, style: AppTypography.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(_heure(n.creeLe.toLocal()), style: AppTypography.micro),
                const SizedBox(height: AppSpacing.xxs),
                AnimatedOpacity(
                  opacity: n.lue ? 0 : 1,
                  duration: AppMotion.fast,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: AppColors.indigo, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _heure(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String? _destination(NotificationApp n) {
    if (n.tontine) return AppRouter.cagnottePath;
    final commande = n.commandeId;
    if (commande == null) return null;
    return n.pourClient ? AppRouter.achatPath(commande) : AppRouter.commandeBoutiquePath(commande);
  }

  static (IconData, Color) _apparence(String type) => switch (type) {
        'retard' || 'retardClient' || 'penalite' || 'paiementConteste' || 'problemeSignale' || 'abandonClient' =>
          (Icons.warning_amber_rounded, AppColors.danger),
        'echeanceProche' || 'echeanceAujourdhui' => (Icons.event_rounded, AppColors.warning),
        'paiementConfirme' || 'paiementRecu' || 'paiementEnregistre' || 'achatSolde' || 'commandeSoldee' ||
        'receptionConfirmee' || 'versementTontineEffectue' || 'demandeAcceptee' || 'venteAcceptee' =>
          (Icons.check_circle_outline_rounded, AppColors.success),
        _ => (Icons.notifications_none_rounded, AppColors.indigo),
      };
}

/// Titre d'une notification selon son type (générique si l'app ne le
/// connaît pas encore).
String titreNotification(AppLocalizations l10n, String type) => switch (type) {
      'demandeAcceptee' => l10n.notifRequestAccepted,
      'demandeRefusee' => l10n.notifRequestRejected,
      'commandeAnnulee' => l10n.notifOrderCancelled,
      'achatSolde' => l10n.notifPurchasePaidOff,
      'remiseSignalee' => l10n.notifHandedOver,
      'reponseProbleme' => l10n.notifProblemAnswered,
      'paiementEnregistre' => l10n.notifPaymentRecorded,
      'paiementConteste' => l10n.notifPaymentContested,
      'paiementConfirme' => l10n.notifPaymentConfirmed,
      'penalite' => l10n.notifLateFee,
      'penaliteLevee' => l10n.notifLateFeeWaived,
      'penaliteMaintenue' => l10n.notifLateFeeKept,
      'reechelonnementPropose' => l10n.notifRescheduleProposed,
      'echeanceProche' => l10n.notifDueSoon,
      'echeanceAujourdhui' => l10n.notifDueToday,
      'retard' => l10n.notifLate,
      'nouvelleDemande' => l10n.notifNewRequest,
      'venteAcceptee' => l10n.notifSaleAccepted,
      'abandonClient' => l10n.notifCustomerAbandoned,
      'problemeSignale' => l10n.notifProblemReported,
      'commandeSoldee' => l10n.notifOrderPaidOff,
      'receptionConfirmee' => l10n.notifReceptionConfirmed,
      'paiementAVerifier' => l10n.notifPaymentToCheck,
      'paiementRecu' => l10n.notifPaymentReceived,
      'penaliteContestee' => l10n.notifLateFeeContested,
      'reechelonnementAccepte' => l10n.notifRescheduleAccepted,
      'reechelonnementRefuse' => l10n.notifRescheduleRefused,
      'retardClient' => l10n.notifCustomerLate,
      'versementTontinePrepare' => l10n.notifPayoutPrepared,
      'versementTontineEffectue' => l10n.notifPayoutDone,
      _ => l10n.notifGeneric,
    };
