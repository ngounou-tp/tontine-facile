import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../domain/entities/declaration.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/state/flash_message.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../echeancier/application/echeancier_providers.dart';
import '../../membres/application/membres_providers.dart';
import '../../tontine/application/tontine_providers.dart';
import '../application/declaration_controller.dart';
import 'pages/detail_declaration_page.dart' show MotifRefusDialog;

/// Valider une déclaration depuis une liste (accueil, liste des
/// déclarations) : mêmes règles que l'écran de détail. Si une donnée manque
/// encore (chargement), on ouvre le détail plutôt que d'échouer.
Future<void> validerDeclarationDepuisListe(BuildContext context, WidgetRef ref, Declaration declaration) async {
  final tontineId = ref.read(currentTontineIdProvider);
  final tontine = ref.read(tontineProvider).value;
  final nom = (ref.read(nomsProvider).value ?? const []).where((n) => n.id == declaration.nomId).firstOrNull;
  final tour = (ref.read(toursProvider).value ?? const []).where((t) => t.id == declaration.tourId).firstOrNull;
  final adminUid = ref.read(sessionProvider).value?.utilisateur.uid;
  if (tontineId == null || tontine == null || nom == null || tour == null || adminUid == null) {
    context.push('${AppRouter.declarationsPath}/${declaration.id}');
    return;
  }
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
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
    }
  }
}

/// Refuser une déclaration depuis une liste : le motif est demandé d'abord.
Future<void> refuserDeclarationDepuisListe(BuildContext context, WidgetRef ref, Declaration declaration) async {
  final tontineId = ref.read(currentTontineIdProvider);
  if (tontineId == null) return;
  final motif = await showDialog<String>(context: context, builder: (_) => const MotifRefusDialog());
  if (motif == null || !context.mounted) return;
  try {
    await ref.read(declarationControllerProvider.notifier).refuserDeclaration(
          tontineId: tontineId,
          declaration: declaration,
          motif: motif,
        );
    ref.read(flashMessageProvider.notifier).set(L10n.current.declRejected);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
    }
  }
}
