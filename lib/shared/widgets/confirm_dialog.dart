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
          child: Text(dialogContext.l10n.commonCancel, maxLines: 1, overflow: TextOverflow.ellipsis),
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
          child: Text(libelleConfirmation, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
  return resultat ?? false;
}

/// Confirmation d'une action irréversible : le bouton ne s'active qu'une
/// fois [mot] tapé (casse indifférente). Réservé aux décisions sans retour,
/// comme la suppression du compte.
Future<bool> confirmerParSaisie(
  BuildContext context, {
  required String titre,
  required String message,
  required String mot,
  required String libelleConfirmation,
}) async {
  final resultat = await showDialog<bool>(
    context: context,
    builder: (_) => _ConfirmationSaisie(titre: titre, message: message, mot: mot, libelleConfirmation: libelleConfirmation),
  );
  return resultat ?? false;
}

class _ConfirmationSaisie extends StatefulWidget {
  const _ConfirmationSaisie({required this.titre, required this.message, required this.mot, required this.libelleConfirmation});

  final String titre;
  final String message;
  final String mot;
  final String libelleConfirmation;

  @override
  State<_ConfirmationSaisie> createState() => _ConfirmationSaisieState();
}

class _ConfirmationSaisieState extends State<_ConfirmationSaisie> {
  final _saisie = TextEditingController();

  bool get _valide => _saisie.text.trim().toUpperCase() == widget.mot.toUpperCase();

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(widget.titre),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.message),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _saisie,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(labelText: l10n.settingsDeleteTypeHint(widget.mot)),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_valide) Navigator.of(context).pop(true);
              },
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        FilledButton(
          onPressed: _valide ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.surface,
            minimumSize: const Size(0, 44),
            shape: const StadiumBorder(),
          ),
          child: Text(widget.libelleConfirmation, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
