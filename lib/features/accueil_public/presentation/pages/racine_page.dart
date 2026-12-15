import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../shared/widgets/brand_backdrop.dart';
import '../../../../shared/widgets/chargeur_tontine.dart';
import '../../../auth/application/auth_providers.dart';
import 'landing_page.dart';

/// Adresse racine « / ».
///
/// * Web, visiteur sans compte : la page d'accueil publique.
/// * Partout ailleurs, l'écran n'est vu qu'un instant, le temps que la
///   session se résolve et que le routeur redirige : la marque sur la nuit,
///   comme l'écran de lancement natif (pas de page blanche qui clignote).
class RacinePage extends ConsumerWidget {
  const RacinePage({this.web = kIsWeb, super.key});

  /// Plateforme web ; paramétrable pour les tests.
  final bool web;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (web && !session.isLoading && session.value == null) return const LandingPage();
    return const _Lancement();
  }
}

class _Lancement extends StatelessWidget {
  const _Lancement();

  @override
  Widget build(BuildContext context) {
    // Téléphone : la porcelaine, le cercle à l'encre ; ordinateur : la nuit.
    final clair = BrandBackdrop.estClair(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: clair ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: clair ? AppColors.canvas : AppColors.inkDeep,
        body: BrandBackdrop(
          // Le logo s'anime : le tour passe de point en point le temps que la
          // session se résolve.
          child: Center(
            child: ChargeurTontine(taille: 96, couleur: clair ? AppColors.ink.withValues(alpha: 0.85) : AppColors.surface),
          ),
        ),
      ),
    );
  }
}
