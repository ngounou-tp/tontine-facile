import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/carnet.dart';

/// Frise des tours : un segment par tour (vert remis, safran en cours, sable
/// à venir). Au-delà de 24 tours, les segments deviendraient des fils : une
/// barre continue les remplace. [etiquettes] ajoute « T1 … T4 · en cours ».
class FriseTours extends StatelessWidget {
  const FriseTours({required this.tours, this.etiquettes = false, super.key});

  /// Tours triés par position.
  final List<Tour> tours;
  final bool etiquettes;

  static Color couleur(StatutTour statut) => switch (statut) {
        StatutTour.remis => AppColors.success,
        StatutTour.enCours => AppColors.accent,
        _ => AppColors.sand,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (tours.isEmpty) return const SizedBox.shrink();
    if (tours.length > 24) {
      final remis = tours.where((t) => t.statut == StatutTour.remis).length;
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.xxs),
        child: LinearProgressIndicator(
          value: remis / tours.length,
          minHeight: 8,
          color: AppColors.success,
          backgroundColor: AppColors.sand,
        ),
      );
    }
    return Semantics(
      label: l10n.scheduleProgressLine(
        tours.where((t) => t.statut == StatutTour.remis).length,
        tours.length,
        _pourcent(tours),
      ),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < tours.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xxs),
            Expanded(
              // Le tour en cours prend un peu plus de place pour porter son
              // étiquette.
              flex: etiquettes && tours[i].statut == StatutTour.enCours ? 2 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(color: couleur(tours[i].statut), borderRadius: BorderRadius.circular(AppSpacing.xxs)),
                  ),
                  if (etiquettes) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      tours[i].statut == StatutTour.enCours
                          ? l10n.scheduleTurnShortCurrent(tours[i].position)
                          : l10n.scheduleTurnShort(tours[i].position),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.micro.copyWith(
                        color: tours[i].statut == StatutTour.enCours ? AppColors.ink : AppColors.slate,
                        fontWeight: tours[i].statut == StatutTour.enCours ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

int _pourcent(List<Tour> tours) =>
    tours.isEmpty ? 0 : (tours.where((t) => t.statut == StatutTour.remis).length * 100 / tours.length).round();

/// Carte de progression de l'échéancier : « 3 / 6 tours remis », la frise,
/// et la prochaine remise.
class ProgressionTours extends StatelessWidget {
  const ProgressionTours({required this.tours, this.prochaine, this.beneficiaireProchaine, super.key});

  /// Tours triés par position.
  final List<Tour> tours;

  /// Tour en cours ou prochain tour à remettre.
  final Tour? prochaine;
  final String? beneficiaireProchaine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final remis = tours.where((t) => t.statut == StatutTour.remis).length;
    final bureau = style == StyleAppli.bureau;
    final chiffre = AppTypography.amountXl.copyWith(fontSize: bureau ? 40 : 34, height: 1, fontWeight: FontWeight.w800, letterSpacing: -1);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : 20),
        border: bureau ? Border.all(color: AppColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (bureau) ...[
            Text(l10n.scheduleProgress, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$remis', style: chiffre),
              Expanded(
                child: Text(
                  bureau ? '${l10n.turnsPaidOf(tours.length)} · ${l10n.percentValue(_pourcent(tours))}' : l10n.turnsPaidOf(tours.length),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.secondary.copyWith(fontSize: 16),
                ),
              ),
              if (!bureau) Text(l10n.percentValue(_pourcent(tours)), style: AppTypography.bodyStrong.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FriseTours(tours: tours, etiquettes: bureau),
          if (!bureau && prochaine != null && beneficiaireProchaine != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.scheduleNextPayout(formatDate(prochaine!.datePrevue), beneficiaireProchaine!),
              style: AppTypography.secondary.copyWith(fontSize: 15),
            ),
          ],
        ],
      ),
    );
  }
}
