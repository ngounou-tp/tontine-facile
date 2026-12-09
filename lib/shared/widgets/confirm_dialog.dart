import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'aurora.dart';
import '../../l10n/l10n.dart';

/// Vrai sur iPhone, iPad et Mac : boîtes de dialogue et commutateurs
/// prennent alors l'apparence du système.
bool styleApple(BuildContext context) => switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };

/// Demande confirmation avant une action lourde de conséquences. Le bouton
/// de confirmation reprend le verbe de l'action (« Désactiver », pas
/// « OK ») : on sait ce qu'on accepte sans relire la question. Sur iOS et
/// macOS, c'est l'alerte du système.
Future<bool> confirmer(
  BuildContext context, {
  required String titre,
  required String message,
  required String libelleConfirmation,
  bool destructif = false,
}) async {
  if (styleApple(context)) {
    final resultat = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(titre),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.l10n.commonCancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: !destructif,
            isDestructiveAction: destructif,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(libelleConfirmation),
          ),
        ],
      ),
    );
    return resultat ?? false;
  }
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
