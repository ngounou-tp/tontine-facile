import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'tableau.dart' show InfoBulle;

/// Champ de formulaire avec son libellé au-dessus. Le libellé reste
/// visible pendant la saisie, contrairement à un texte d'exemple qui
/// disparaît à la première lettre. L'aide éventuelle ([help]) n'encombre pas
/// le formulaire : elle se lit dans l'ⓘ à côté du libellé.
class LabeledField extends StatelessWidget {
  const LabeledField({required this.label, required this.child, this.help, super.key});

  final String label;
  final Widget child;
  final String? help;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(child: Text(label, style: AppTypography.label)),
            if (help != null) ...[const SizedBox(width: AppSpacing.xxs + 2), InfoBulle(help!, taille: 16)],
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        child,
      ],
    );
  }
}

/// Message d'erreur d'un choix (grille, sélecteur) qui n'est pas un champ
/// texte : même couleur et même place que l'erreur d'un `TextField`.
/// Apparaît en fondu, sans faire sauter la mise en page.
class FieldError extends StatelessWidget {
  const FieldError({required this.message, super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final duree = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.fast;
    return AnimatedSize(
      duration: duree,
      curve: AppMotion.easeOut,
      alignment: Alignment.topLeft,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  message!,
                  style: AppTypography.micro.copyWith(color: AppColors.danger, fontWeight: FontWeight.w500),
                ),
              ),
            ),
    );
  }
}
