import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

/// Option d'un [ChoixDeroulant] : libellé, icône et explication facultatives.
typedef OptionChoix<T> = ({T valeur, String titre, String? texte, IconData? icone});

/// Choix unique dans un menu déroulant, à la place d'une pile d'options :
/// un champ à la hauteur d'une saisie qui montre l'option retenue, le menu
/// s'ouvre dessous, à la même largeur, chaque option avec son explication.
/// Pour 4 options ou plus, ou des libellés trop longs pour un segment.
class ChoixDeroulant<T> extends StatelessWidget {
  const ChoixDeroulant({required this.options, required this.valeur, required this.onChanged, this.semantique, super.key});

  final List<OptionChoix<T>> options;
  final T valeur;
  final ValueChanged<T> onChanged;

  /// Libellé lu par le lecteur d'écran (celui du champ, en général).
  final String? semantique;

  @override
  Widget build(BuildContext context) {
    final choisie = options.where((o) => o.valeur == valeur).firstOrNull ?? options.first;
    return LayoutBuilder(
      builder: (context, contraintes) => MenuAnchor(
        alignmentOffset: const Offset(0, 4),
        style: MenuStyle(
          minimumSize: WidgetStatePropertyAll(Size(contraintes.maxWidth, 0)),
          maximumSize: WidgetStatePropertyAll(Size(contraintes.maxWidth, 420)),
          backgroundColor: const WidgetStatePropertyAll(AppColors.surface),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius))),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: AppSpacing.xxs)),
        ),
        menuChildren: [
          for (final o in options)
            MenuItemButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                onChanged(o.valeur);
              },
              style: MenuItemButton.styleFrom(
                minimumSize: Size(contraintes.maxWidth, 52),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                backgroundColor: o.valeur == valeur ? AppColors.indigoSoft : null,
              ),
              leadingIcon: o.icone == null ? null : Icon(o.icone, size: 20, color: o.valeur == valeur ? AppColors.indigo : AppColors.slate),
              trailingIcon: o.valeur == valeur ? const Icon(Icons.check_rounded, size: 20, color: AppColors.indigo) : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contraintes.maxWidth - 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      o.titre,
                      style: AppTypography.body.copyWith(fontWeight: o.valeur == valeur ? FontWeight.w700 : FontWeight.w500, color: AppColors.ink),
                    ),
                    if (o.texte != null) Text(o.texte!, style: AppTypography.secondary.copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ),
        ],
        builder: (context, controleur, _) => Semantics(
          button: true,
          label: semantique,
          value: choisie.titre,
          child: Material(
            color: AppColors.field,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              side: BorderSide(color: controleur.isOpen ? AppColors.indigo : AppColors.line, width: controleur.isOpen ? 1.6 : 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              onTap: () => controleur.isOpen ? controleur.close() : controleur.open(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                  child: Row(
                    children: [
                      if (choisie.icone != null) ...[
                        Icon(choisie.icone, size: 20, color: AppColors.ink),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: Text(
                          choisie.titre,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.ink),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      AnimatedRotation(
                        turns: controleur.isOpen ? 0.5 : 0,
                        duration: AppMotion.fast,
                        curve: AppMotion.easeOut,
                        child: const Icon(Icons.expand_more_rounded, color: AppColors.slate),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
