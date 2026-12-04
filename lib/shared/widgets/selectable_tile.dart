import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Tuile de choix unique (catégorie, opérateur...) : bordure indigo, fond
/// légèrement teinté et coche quand elle est choisie.
///
/// Le changement d'état passe par la couleur et la coche, jamais par la
/// taille : la grille ne bouge pas sous le doigt. La tuile se tasse
/// légèrement pendant l'appui, comme les autres éléments pressables.
class SelectableTile extends StatefulWidget {
  const SelectableTile({
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
    this.semanticLabel,
    this.showCheck = true,
    super.key,
  });

  /// Coche en haut à droite quand la tuile est choisie. À couper quand le
  /// contenu porte lui-même la coche (sinon elle mange la place du libellé).
  final bool showCheck;

  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Libellé lu par les lecteurs d'écran, si [child] n'en porte pas un clair.
  final String? semanticLabel;

  @override
  State<SelectableTile> createState() => _SelectableTileState();
}

class _SelectableTileState extends State<SelectableTile> {
  var _enfonce = false;

  @override
  Widget build(BuildContext context) {
    final reduire = MediaQuery.disableAnimationsOf(context);
    final duree = reduire ? Duration.zero : AppMotion.fast;
    final choisi = widget.selected;
    final rayon = BorderRadius.circular(AppSpacing.controlRadius);

    return Semantics(
      button: true,
      selected: choisi,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _enfonce && !reduire ? AppMotion.pressedScale : 1,
        duration: AppMotion.press,
        curve: AppMotion.easeOut,
        child: AnimatedContainer(
          duration: duree,
          curve: AppMotion.easeOut,
          decoration: BoxDecoration(
            color: choisi ? AppColors.indigo.withValues(alpha: 0.06) : AppColors.surface,
            borderRadius: rayon,
            border: Border.all(color: choisi ? AppColors.indigo : AppColors.line, width: choisi ? 1.5 : 1),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: rayon,
              onTap: widget.onTap,
              onHighlightChanged: (valeur) => setState(() => _enfonce = valeur),
              child: Stack(
                children: [
                  Padding(padding: widget.padding, child: widget.child),
                  if (widget.showCheck) Positioned(
                    top: AppSpacing.xs,
                    right: AppSpacing.xs,
                    child: AnimatedOpacity(
                      opacity: choisi ? 1 : 0,
                      duration: duree,
                      curve: AppMotion.easeOut,
                      child: AnimatedScale(
                        // Apparaît depuis 0.6, jamais depuis 0 : la coche
                        // « se pose » au lieu de surgir de nulle part.
                        scale: choisi || reduire ? 1 : 0.6,
                        duration: duree,
                        curve: AppMotion.easeOut,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(color: AppColors.indigo, shape: BoxShape.circle),
                          child: const Icon(Icons.check, size: 12, color: AppColors.surface),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
