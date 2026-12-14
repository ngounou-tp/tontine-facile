import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/declaration.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../../tontine/application/tontine_providers.dart';
import '../../application/declaration_controller.dart';
import '../pages/detail_declaration_page.dart' show MotifRefusDialog;

/// Valide [declaration] (administratrice). Rend `true` si c'est fait ; une
/// erreur s'affiche en snackbar.
///
/// Partagé par la liste des déclarations (validation en un geste) et par le
/// détail : un seul chemin d'écriture, une seule source de messages.
Future<bool> validerDeclaration(BuildContext context, WidgetRef ref, Declaration declaration) async {
  final tontineId = ref.read(currentTontineIdProvider);
  final tontine = ref.read(tontineProvider).value;
  final nom = (ref.read(nomsProvider).value ?? const []).where((n) => n.id == declaration.nomId).firstOrNull;
  final tour = (ref.read(toursProvider).value ?? const []).where((t) => t.id == declaration.tourId).firstOrNull;
  final adminUid = ref.read(sessionProvider).value?.utilisateur.uid;
  if (tontineId == null || tontine == null || nom == null || tour == null || adminUid == null) return false;
  try {
    await ref.read(declarationControllerProvider.notifier).validerDeclaration(
          tontineId: tontineId,
          declaration: declaration,
          tontine: tontine,
          nom: nom,
          tour: tour,
          adminUid: adminUid,
        );
    ref.read(flashMessageProvider.notifier).set(L10n.current.declValidated);
    return true;
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
    }
    return false;
  }
}

/// Refuse [declaration]. Sans [motif] déjà saisi, le demande d'abord (il est
/// obligatoire et montré au membre). Rend `true` si c'est fait.
Future<bool> refuserDeclaration(BuildContext context, WidgetRef ref, Declaration declaration, {String? motif}) async {
  final tontineId = ref.read(currentTontineIdProvider);
  if (tontineId == null) return false;
  final texte = (motif?.trim().isNotEmpty ?? false)
      ? motif!.trim()
      : await showDialog<String>(context: context, builder: (_) => const MotifRefusDialog());
  if (texte == null || !context.mounted) return false;
  try {
    await ref.read(declarationControllerProvider.notifier).refuserDeclaration(
          tontineId: tontineId,
          declaration: declaration,
          motif: texte,
        );
    ref.read(flashMessageProvider.notifier).set(L10n.current.declRejected);
    return true;
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
    }
    return false;
  }
}
