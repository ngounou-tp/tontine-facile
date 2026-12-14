import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/changement.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';

String libelleStatutTour(StatutTour statut, AppLocalizations l10n) => switch (statut) {
      StatutTour.aVenir => l10n.turnStatusUpcoming,
      StatutTour.enCours => l10n.turnStatusInProgress,
      StatutTour.remis => l10n.turnStatusPaid,
      StatutTour.reporte => l10n.turnStatusPostponed,
    };

AppTone tonStatutTour(StatutTour statut) => switch (statut) {
      StatutTour.aVenir => AppTone.neutral,
      StatutTour.enCours => AppTone.warning,
      StatutTour.remis => AppTone.success,
      StatutTour.reporte => AppTone.warning,
    };

/// Rang d'un tour : plein safran pour le tour en cours, coché vert une fois
/// remis, cercle vide pour un tour à venir — la colonne se lit comme une frise.
class RangEcheancier extends StatelessWidget {
  const RangEcheancier({required this.tour, this.taille = 44, super.key});

  final Tour tour;
  final double taille;

  @override
  Widget build(BuildContext context) => switch (tour.statut) {
        StatutTour.enCours => Rond(texte: '${tour.position}', couleur: AppColors.accent, plein: true, taille: taille),
        StatutTour.remis => Rond(texte: '✓', couleur: AppColors.success, taille: taille),
        _ => Rond(texte: '${tour.position}', contour: true, taille: taille),
      };
}

/// Historique des réorganisations d'un tour, en feuille.
void ouvrirHistoriqueTour(BuildContext context, {required String beneficiaire, required List<Changement> changements}) {
  montrerFeuille<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.turnHistoryTitle, style: AppTypography.sectionTitle),
            Text(beneficiaire, style: AppTypography.secondary),
            const SizedBox(height: AppSpacing.lg),
            for (final changement in changements)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.swap_vert, size: 18, color: AppColors.indigo),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.turnPositionChange(changement.anciennePosition, changement.nouvellePosition),
                            style: AppTypography.bodyStrong,
                          ),
                          Text(changement.motif, style: AppTypography.secondary),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(formatDate(changement.createdAt), style: AppTypography.micro),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Un tour de l'échéancier au téléphone. Le tour en cours est une carte nuit
/// (on le repère d'un coup d'œil) ; les autres sont des cartes blanches.
class CarteTourEcheancier extends StatelessWidget {
  const CarteTourEcheancier({
    required this.tour,
    required this.beneficiaire,
    this.changements = const [],
    this.poignee,
    this.onTap,
    super.key,
  });

  final Tour tour;
  final String beneficiaire;

  /// Réorganisations de ce tour (déjà filtrées).
  final List<Changement> changements;

  /// Poignée de glisser-déposer (mode « Modifier » sur iOS).
  final Widget? poignee;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enCours = tour.statut == StatutTour.enCours;
    final remis = tour.statut == StatutTour.remis;
    final date = !remis
        ? l10n.turnPlannedOn(formatDate(tour.datePrevue))
        : [l10n.turnPaidOn(formatDate(tour.datePrevue)), if (tour.montantRemis != null) formatAmount(tour.montantRemis!)].join(' · ');

    final historique = changements.isEmpty
        ? null
        : IconButton(
            tooltip: l10n.turnChangesSeeHistory(changements.length),
            visualDensity: VisualDensity.compact,
            onPressed: () => ouvrirHistoriqueTour(context, beneficiaire: beneficiaire, changements: changements),
            icon: Icon(Icons.history_rounded, size: 20, color: enCours ? AppColors.onInkMuted : AppColors.slate),
          );

    final ligne = Row(
      children: [
        RangEcheancier(tour: tour),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                beneficiaire,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(
                  fontSize: 17,
                  fontWeight: enCours ? FontWeight.w700 : FontWeight.w600,
                  color: enCours ? AppColors.surface : AppColors.ink,
                ),
              ),
              Text(
                date,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.secondary.copyWith(fontSize: 15, color: enCours ? AppColors.onInkMuted : AppColors.slate),
              ),
            ],
          ),
        ),
        ?historique,
        const SizedBox(width: AppSpacing.xxs),
        enCours ? _PastilleNuit(libelle: libelleStatutTour(tour.statut, l10n)) : AppPill(label: libelleStatutTour(tour.statut, l10n), tone: tonStatutTour(tour.statut)),
        if (poignee != null) ...[const SizedBox(width: AppSpacing.xs), poignee!],
      ],
    );

    final android = context.styleAppli == StyleAppli.android;
    final rayon = BorderRadius.circular(android ? AppSpacing.md : 20);
    final carte = enCours
        ? CarteNuit(rayon: 20, padding: const EdgeInsets.all(AppSpacing.md), child: ligne)
        : DecoratedBox(
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: rayon),
            child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: ligne),
          );
    return Semantics(
      button: onTap != null,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: carte),
    );
  }
}

/// Pastille « En cours » posée sur la carte nuit : safran sur nuit.
class _PastilleNuit extends StatelessWidget {
  const _PastilleNuit({required this.libelle});

  final String libelle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(AppSpacing.xs)),
      child: Text(libelle, style: AppTypography.micro.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
    );
  }
}
