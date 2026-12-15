import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/features/auth/presentation/pages/choix_parcours_page.dart';

/// « Bienvenue » : trois portes et un lien vers le marché, sur chaque
/// largeur ; au téléphone tout tient sans défiler. Le vrai Plus Jakarta Sans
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

  for (final (nom, taille) in [('petit Android', const Size(360, 640)), ('iPhone', const Size(390, 844))]) {
    testWidgets('téléphone ($nom) : trois portes et le marché, sans défiler', (tester) async {
      await afficher(tester, taille);
      expect(tester.takeException(), isNull);
      expect(find.text('Créer une tontine'), findsOneWidget);
      expect(find.text('Ouvrir ma boutique'), findsOneWidget);
      expect(find.text('Rejoindre une tontine'), findsOneWidget);
      expect(find.text('Acheter à crédit'), findsOneWidget);
      final defilement = find.descendant(of: find.byKey(ChoixParcoursPage.clePortes), matching: find.byType(Scrollable)).first;
      final position = tester.state<ScrollableState>(defilement).position;
      expect(position.maxScrollExtent, 0, reason: 'les portes débordent de ${position.maxScrollExtent} px');
    });
  }

  testWidgets('téléphone : une porte mène à son parcours', (tester) async {
    final router = await afficher(tester, const Size(390, 844));
    await tester.tap(find.text('Ouvrir ma boutique'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.creerBoutiquePath);
  });

  testWidgets('grand écran : trois arches côte à côte, « Commencer » sur chacune', (tester) async {
    final router = await afficher(tester, const Size(1440, 900), ratio: 1);
    expect(tester.takeException(), isNull);
    expect(find.text('Commencer'), findsNWidgets(3));
    final gauche = tester.getCenter(find.text('Créer une tontine')).dx;
    final droite = tester.getCenter(find.text('Rejoindre une tontine')).dx;
    expect(droite, greaterThan(gauche + 400));
    await tester.tap(find.text('Rejoindre une tontine'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.rejoindrePath);
  });
}
