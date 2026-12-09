import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../membres/presentation/widgets/parts_editor.dart' show formatFraction;
import '../../application/espace_membre_providers.dart';
import '../../../../l10n/l10n.dart';

/// Liste des noms détenus par le membre connecté, avec leur situation pour
/// le tour en cours (« Payé », « Partiel », « Impayé ») et l'action
/// « J'ai payé » quand une déclaration est possible pour ce nom.
class MesNomsList extends StatelessWidget {
  const MesNomsList({
    required this.situations,
    required this.onDeclarer,
    this.onPayer,
    super.key,
  });

  final List<SituationNomTourActuel> situations;
  final void Function(SituationNomTourActuel situation) onDeclarer;

  /// Payer sa part par Mobile Money (validée d'office) ; la déclaration
  /// avec preuve reste possible à côté.
  final void Function(SituationNomTourActuel situation)? onPayer;

  @override
  Widget build(BuildContext context) {
    if (situations.isEmpty) {
      return EmptyState(
        compact: true,
        icon: Icons.event_available_outlined,
        message: context.l10n.myNamesNoCurrentTurn,
      );
    }
    return Column(
      children: [
        for (final situation in situations)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _NomSituationCard(
              situation: situation,
              onDeclarer: () => onDeclarer(situation),
              onPayer: onPayer == null ? null : () => onPayer!(situation),
            ),
          ),
      ],
    );
  }
}

class _NomSituationCard extends StatelessWidget {
  const _NomSituationCard({required this.situation, required this.onDeclarer, this.onPayer});

  final SituationNomTourActuel situation;
  final VoidCallback onDeclarer;
  final VoidCallback? onPayer;

  @override
  Widget build(BuildContext context) {
    final (label, ton) = switch (true) {
      _ when situation.solde => (context.l10n.statusPaid, AppTone.success),
      _ when situation.declarationEnAttente => (context.l10n.myNamesDeclarationPending, AppTone.warning),
      _ when situation.declarationContestee => (context.l10n.myNamesDeclarationDisputed, AppTone.danger),
      _ when situation.montantVerse > 0 => (context.l10n.statusPartial, AppTone.warning),
      _ => (context.l10n.statusUnpaid, AppTone.neutral),
    };
    final progression = situation.montantDu <= 0 ? 0.0 : situation.montantVerse / situation.montantDu;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(situation.nom.libelle, style: AppTypography.bodyStrong),
                    Text(
                      context.l10n.myNamesShare(formatFraction(situation.fraction)),
                      style: AppTypography.secondary,
                    ),
                  ],
                ),
              ),
              AppPill(label: label, tone: ton),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(formatAmount(situation.montantVerse), style: AppTypography.amount),
              Expanded(
                child: Text(
                  ' / ${formatAmount(situation.montantDu)}',
                  style: AppTypography.secondary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppProgressBar(
            value: progression,
            height: 6,
            color: situation.solde ? AppColors.success : AppColors.indigo,
          ),
          if (situation.declarationContestee && situation.motifContestation != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.l10n.declRejectionReason(situation.motifContestation!),
              style: AppTypography.secondary.copyWith(color: AppColors.danger),
            ),
          ],
          if (situation.peutDeclarer) ...[
            const SizedBox(height: AppSpacing.md),
            if (onPayer != null) ...[
              AppButton(
                label: context.l10n.contribPayMobileMoney,
                icon: Icons.phone_iphone_rounded,
                onPressed: onPayer,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppButton(
              label: situation.declarationContestee ? context.l10n.declNewDeclaration : context.l10n.declareTitle,
              icon: Icons.upload_outlined,
              variant: onPayer == null ? AppButtonVariant.accent : AppButtonVariant.tertiary,
              onPressed: onDeclarer,
            ),
          ],
        ],
      ),
    );
  }
}
