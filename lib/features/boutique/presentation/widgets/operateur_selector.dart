import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/selectable_tile.dart';

extension OperateurCouleur on OperateurMobileMoney {
  Color get couleur => switch (this) {
    OperateurMobileMoney.mtn => AppColors.operatorMtn,
    OperateurMobileMoney.orange => AppColors.operatorOrange,
  };
}

/// Pastille de couleur de l'opérateur, posée devant son nom.
class OperateurPastille extends StatelessWidget {
  const OperateurPastille({required this.operateur, this.size = 12, super.key});

  final OperateurMobileMoney operateur;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: operateur.couleur,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.ink.withValues(alpha: 0.12)),
      ),
    );
  }
}

/// Choix de l'opérateur Mobile Money : deux grandes tuiles côte à côte.
class OperateurSelector extends StatelessWidget {
  const OperateurSelector({required this.valeur, required this.onChanged, super.key});

  final OperateurMobileMoney? valeur;
  final ValueChanged<OperateurMobileMoney> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        for (final (index, operateur) in OperateurMobileMoney.values.indexed) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: SelectableTile(
              selected: valeur == operateur,
              onTap: () => onChanged(operateur),
              // Pastille et nom sur une ligne : plus bas, et « Orange Money »
              // tient en entier même dans une carte étroite.
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + AppSpacing.xxs, vertical: AppSpacing.md),
              child: Row(
                children: [
                  OperateurPastille(operateur: operateur, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(operateur.label(l10n), style: AppTypography.bodyStrong, maxLines: 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
