import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Une rangée de cartes de même hauteur, côte à côte : les titres et les
/// premiers champs tombent à la même hauteur d'une carte à l'autre. Trop
/// étroite, la rangée empile ses cartes.
class RangeeCartes extends StatelessWidget {
  const RangeeCartes({required this.cellules, this.teintes = const [], super.key});

  final List<Widget> cellules;

  /// Couleur de sens d'une carte (même rang que [cellules]) : fond et bord
  /// légèrement teintés, comme un encadré d'état. `null` : carte blanche.
  final List<Color?> teintes;

  static const _gouttiere = AppSpacing.md;
  static const _largeurCelluleMin = 380.0;

  Widget _fond(int i) {
    final teinte = i < teintes.length ? teintes[i] : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: teinte == null ? AppColors.surface : Color.alphaBlend(teinte.withValues(alpha: 0.06), AppColors.surface),
        borderRadius: const BorderRadius.all(Radius.circular(AppSpacing.md)),
        border: Border.fromBorderSide(BorderSide(color: teinte?.withValues(alpha: 0.28) ?? AppColors.line)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget contenu(Widget c) => Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: c);
    return Padding(
      padding: const EdgeInsets.only(bottom: _gouttiere),
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final n = cellules.length;
          if (n > 1 && (contraintes.maxWidth - _gouttiere * (n - 1)) / n < _largeurCelluleMin) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < n; i++) ...[
                  if (i > 0) const SizedBox(height: _gouttiere),
                  Stack(children: [Positioned.fill(child: _fond(i)), contenu(cellules[i])]),
                ],
              ],
            );
          }
          Widget rangee(Widget Function(int) cellule, {CrossAxisAlignment alignement = CrossAxisAlignment.start}) => Row(
                crossAxisAlignment: alignement,
                children: [
                  for (var i = 0; i < n; i++) ...[
                    if (i > 0) const SizedBox(width: _gouttiere),
                    Expanded(child: cellule(i)),
                  ],
                ],
              );
          // Les fonds prennent la hauteur de la plus haute carte : aucune
          // mesure intrinsèque, donc aucun widget exclu.
          return Stack(
            children: [
              Positioned.fill(child: rangee(_fond, alignement: CrossAxisAlignment.stretch)),
              rangee((i) => contenu(cellules[i])),
            ],
          );
        },
      ),
    );
  }
}
