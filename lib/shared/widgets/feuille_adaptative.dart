import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../layout/disposition.dart';

/// Feuille d'action adaptée à la plateforme.
///
/// * Téléphone : une feuille qui monte du bas, à portée du pouce, que l'on
///   referme en la faisant glisser (Wave, Revolut).
/// * Tablette, ordinateur, web : une boîte de dialogue centrée, à largeur de
///   formulaire. Une feuille qui surgit du bas d'un écran de 27 pouces
///   éloigne l'action du regard et de la souris ; Échap et un clic à côté
///   la ferment, comme partout ailleurs sur le bureau.
///
/// Mêmes paramètres que [showModalBottomSheet] pour ceux que l'app emploie ;
/// le contenu ([builder]) est le même dans les deux cas et se ferme avec
/// `Navigator.pop(context, valeur)`.
Future<T?> montrerFeuille<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool showDragHandle = false,
  ShapeBorder? shape,
}) {
  if (context.disposition.estCompacte) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      showDragHandle: showDragHandle,
      shape: shape,
      builder: builder,
    );
  }
  return showDialog<T>(
    context: context,
    builder: (dialogue) {
      final hauteur = MediaQuery.sizeOf(dialogue).height;
      return Dialog(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.lg)),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: AppLayout.formMax + 40, maxHeight: hauteur * 0.86),
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
            // Le contenu d'une feuille suppose souvent une hauteur bornée
            // par le bas de l'écran : on lui laisse défiler si besoin.
            child: SingleChildScrollView(child: Builder(builder: builder)),
          ),
        ),
      );
    },
  );
}
