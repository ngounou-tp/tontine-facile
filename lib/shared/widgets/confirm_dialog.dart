import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'aurora.dart';
import '../../l10n/l10n.dart';

/// Demande confirmation avant une action lourde de conséquences. Le bouton
/// de confirmation reprend le verbe de l'action (« Désactiver », pas
/// « OK ») : on sait ce qu'on accepte sans relire la question.
Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  required String message,
  required String libelleConfirmation,
  bool destructif = false,
}) async {
  final resultat = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(titre),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(dialogContext.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: destructif ? AppColors.danger : AppColors.indigo,
            foregroundColor: AppColors.surface,
            minimumSize: const Size(0, 44),
            shape: const StadiumBorder(),
            // Une suppression reste rouge uni : le danger ne s'anime pas.
            backgroundBuilder: destructif
                ? null
                : (context, etats, enfant) => FondBoutonAnime(couleurs: AppAurora.boutonPrincipal, child: enfant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Text(libelleConfirmation),
        ),
      ],
    ),
  );
  return resultat ?? false;
}
