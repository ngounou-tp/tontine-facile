import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/features/auth/presentation/pages/choix_parcours_page.dart';

/// « Bienvenue » : quatre portes (tontine, boutique, rejoindre, acheter),
/// sur chaque largeur ; la page tient dans l'écran, sans défiler. Le vrai Plus Jakarta Sans
/// est chargé : les largeurs de texte sont celles de l'appareil.
void main() {
  setUpAll(() async {
    final police = FontLoader(AppTypography.famille);
    for (final graisse in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      police.addFont(Future.value(ByteData.sublistView(File('assets/fonts/PlusJakartaSans-$graisse.ttf').readAsBytesSync())));
    }
    await police.load();
  });

  Future<GoRouter> afficher(WidgetTester tester, Size taille, {double ratio = 3}) async {
    tester.view.physicalSize = taille * ratio;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    Widget cible(String nom) => Scaffold(body: Text(nom));
    final router = GoRouter(
      initialLocation: AppRouter.choixPath,
      routes: [
        GoRoute(path: AppRouter.choixPath, builder: (_, _) => const ChoixParcoursPage()),
        GoRoute(path: AppRouter.creerTontinePath, builder: (_, _) => cible('CREER_TONTINE')),
        GoRoute(path: AppRouter.creerBoutiquePath, builder: (_, _) => cible('CREER_BOUTIQUE')),
        GoRoute(path: AppRouter.rejoindrePath, builder: (_, _) => cible('REJOINDRE')),
        GoRoute(path: AppRouter.marchePath, builder: (_, _) => cible('MARCHE')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(theme: AppTheme.light, routerConfig: router)));
    await tester.pumpAndSettle();
    return router;
  }

  double debordement(WidgetTester tester) {
    final defilement = find.descendant(of: find.byKey(ChoixParcoursPage.clePortes), matching: find.byType(Scrollable)).first;
    return tester.state<ScrollableState>(defilement).position.maxScrollExtent;
  }

  for (final (nom, taille, ratio) in [
    ('petit Android', const Size(360, 640), 3.0),
    ('iPhone', const Size(390, 844), 3.0),
    ('portable 1024 × 768', const Size(1024, 768), 1.0),
    ('portable 1366 × 768', const Size(1366, 768), 1.0),
    ('écran 1440 × 900', const Size(1440, 900), 1.0),
    ('écran 1920 × 1080', const Size(1920, 1080), 1.0),
  ]) {
    testWidgets('$nom : quatre portes, la page tient sans défiler', (tester) async {
      await afficher(tester, taille, ratio: ratio);
      expect(tester.takeException(), isNull);
      for (final titre in ['Créer une tontine', 'Ouvrir ma boutique', 'Rejoindre une tontine', 'Acheter à crédit']) {
        expect(find.text(titre), findsOneWidget, reason: titre);
      }
      expect(debordement(tester), 0, reason: 'la page déborde de ${debordement(tester)} px');
    });
  }

  testWidgets('acheter à crédit est une porte comme les autres : elle mène au marché', (tester) async {
    final router = await afficher(tester, const Size(390, 844));
    await tester.tap(find.text('Acheter à crédit'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.marchePath);
  });

  testWidgets('téléphone : une porte mène à son parcours', (tester) async {
    final router = await afficher(tester, const Size(390, 844));
    await tester.tap(find.text('Ouvrir ma boutique'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.creerBoutiquePath);
  });

  testWidgets('grand écran : trois arches côte à côte, « Commencer » sur chacune', (tester) async {
    final router = await afficher(tester, const Size(1440, 900), ratio: 1);
    expect(tester.takeException(), isNull);
    expect(find.text('Commencer'), findsNWidgets(4));
    final gauche = tester.getCenter(find.text('Créer une tontine')).dx;
    final droite = tester.getCenter(find.text('Rejoindre une tontine')).dx;
    expect(droite, greaterThan(gauche + 400));
    await tester.tap(find.text('Rejoindre une tontine'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.rejoindrePath);
  });
}
