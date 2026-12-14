import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/notification_app.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/notifications_providers.dart';

enum _Filtre { toutes, nonLues, tontine, achats }

/// Boîte de réception : rappels d'échéance, demandes, paiements, pénalités,
/// versements. « Qu'est-ce qui attend une réponse de ma part ? » : les non
/// lues en tête (« Nouveau » / « À traiter »), le reste ensuite. Au bureau,
/// des filtres par source (tontine, achats) en plus.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  _Filtre _filtre = _Filtre.toutes;

  static bool _garde(_Filtre f, NotificationApp n) => switch (f) {
        _Filtre.toutes => true,
        _Filtre.nonLues => !n.lue,
        _Filtre.tontine => n.tontine || (n.groupeId != null && n.commandeId == null),
        _Filtre.achats => n.commandeId != null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final bureau = style == StyleAppli.bureau;
    final notificationsAsync = ref.watch(notificationsProvider);
    final nonLues = ref.watch(notificationsNonLuesProvider);

    final toutLire = nonLues == 0
        ? null
        : ActionCarnet(
            libelle: bureau ? l10n.notifMarkAllReadLong : l10n.notificationsMarkAllRead,
            icone: Icons.done_all_rounded,
            onTap: () => ref.read(notificationsRepositoryProvider).marquerLues(),
          );

    final List<Widget> enfants = notificationsAsync.when(
      loading: () => const [LoadingView()],
      error: (erreur, _) => [
        ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(notificationsProvider)),
      ],
      data: (notifications) {
        if (notifications.isEmpty) {
          return [
            EmptyState(
              icon: Icons.notifications_none_rounded,
              title: l10n.notificationsEmptyTitle,
              message: l10n.notificationsEmpty,
            ),
          ];
        }
        final visibles = notifications.where((n) => _garde(_filtre, n)).toList();
        final nouvelles = visibles.where((n) => !n.lue).toList();
        final anciennes = visibles.where((n) => n.lue).toList();
        final retrait = style == StyleAppli.android ? 0.0 : 64.0;
        return [
          if (bureau) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentCarnet<_Filtre>(
                valeurs: _Filtre.values,
                choisie: _filtre,
                libelle: (f) => switch (f) {
                  _Filtre.toutes => l10n.notifFilterAll,
                  _Filtre.nonLues => l10n.notifFilterUnread(nonLues),
                  _Filtre.tontine => l10n.notifFilterTontine,
                  _Filtre.achats => l10n.notifFilterPurchases,
                },
                onChanged: (f) => setState(() => _filtre = f),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (visibles.isEmpty) EmptyState(compact: true, icon: Icons.filter_list_off_rounded, message: l10n.notifNoneInFilter),
          if (nouvelles.isNotEmpty)
            ListeGroupee(
              titre: bureau ? l10n.notifSectionToHandle : l10n.notifSectionNew,
              retrait: retrait,
              enfants: [for (final n in nouvelles) _ligne(context, n)],
            ),
          if (anciennes.isNotEmpty)
            ListeGroupee(
              titre: bureau ? l10n.notifSectionOlder : l10n.notifSectionEarlier,
              retrait: retrait,
              enfants: [for (final n in anciennes) _ligne(context, n)],
            ),
        ];
      },
    );

    return PageCarnet(
      titre: l10n.notificationsTitle,
      surtitre: bureau ? l10n.notifSurtitle : null,
      // Une liste : au bureau elle garde une largeur de lecture.
      largeurMax: AppLayout.readingMax + 160,
      actions: [?toutLire],
      enfants: enfants,
    );
  }

  LigneCarnet _ligne(BuildContext context, NotificationApp n) {
    final l10n = context.l10n;
    final (icone, couleur) = _apparence(n.type);
    final details = [
      if (n.libelle != null) n.libelle!,
      if (n.montant != null) formatAmount(n.montant!),
      if (n.echeance != null && !_enRetard(n)) formatDateCourte(n.echeance!),
    ].join(' · ');
    return LigneCarnet(
      tete: _Pastille(icone: icone, couleur: couleur),
      titre: titreNotification(l10n, n.type),
      titreAttenue: n.lue,
      sousTitre: details.isEmpty ? null : details,
      chevron: false,
      fin: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _quand(l10n, n),
            style: AppTypography.micro.copyWith(
              color: _enRetard(n) ? AppColors.danger : null,
              fontWeight: _enRetard(n) ? FontWeight.w700 : null,
            ),
          ),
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
      onTap: () {
        if (!n.lue) ref.read(notificationsRepositoryProvider).marquerLues([n.id]);
        final destination = _destination(n);
        if (destination != null) context.push(destination);
      },
    );
  }

  static bool _enRetard(NotificationApp n) =>
      (n.type == 'retard' || n.type == 'retardClient') && n.echeance != null;

  /// Heure si c'est aujourd'hui ; jours de retard pour une échéance
  /// dépassée (« 16 j ») ; sinon le jour.
  static String _quand(AppLocalizations l10n, NotificationApp n) {
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    if (_enRetard(n)) {
      final jours = aujourdhui.difference(DateUtils.dateOnly(n.echeance!.toLocal())).inDays;
      if (jours > 0) return l10n.notifDaysAgo(jours);
    }
    final cree = n.creeLe.toLocal();
    if (DateUtils.isSameDay(cree, aujourdhui)) {
      return '${cree.hour.toString().padLeft(2, '0')}:${cree.minute.toString().padLeft(2, '0')}';
    }
    return formatJourMois(cree);
  }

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

/// Icône teintée : sur iOS une tuile pleine (comme les Réglages), ailleurs
/// une pastille claire.
class _Pastille extends StatelessWidget {
  const _Pastille({required this.icone, required this.couleur});

  final IconData icone;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    final ios = context.styleAppli == StyleAppli.ios;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: ios ? couleur : couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(ios ? 10 : 12),
      ),
      child: Icon(icone, color: ios ? AppColors.surface : couleur, size: 20),
    );
  }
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
