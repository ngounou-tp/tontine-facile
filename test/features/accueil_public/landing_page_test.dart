import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/shared/widgets/chargeur_tontine.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/features/accueil_public/presentation/pages/landing_page.dart';
import 'package:tontinefacile/features/accueil_public/presentation/pages/racine_page.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';

/// Page d'accueil publique du web : lisible du téléphone au grand écran,
/// menu adapté à la largeur, actions qui mènent au bon écran.
void main() {
  // Le vrai Plus Jakarta Sans : les largeurs de texte sont celles du
  // navigateur, pas celles de la police de test.
  setUpAll(() async {
    final police = FontLoader(AppTypography.famille);
    for (final graisse in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final octets = File('assets/fonts/PlusJakartaSans-$graisse.ttf').readAsBytesSync();
      police.addFont(Future.value(ByteData.sublistView(octets)));
    }
    await police.load();
  });

  /// [attendre] faux : l'écran tourne sans fin (le chargeur du lancement),
  /// on avance de quelques images au lieu d'attendre qu'il s'arrête.
  Future<GoRouter> afficher(WidgetTester tester, Size taille, {Widget page = const LandingPage(), bool attendre = true}) async {
    tester.view.physicalSize = taille;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => page),
        GoRoute(path: '/connexion', builder: (_, _) => const Text('écran connexion')),
        GoRoute(path: '/inscription', builder: (_, _) => const Text('écran inscription')),
        GoRoute(path: '/rejoindre', builder: (_, _) => const Text('écran rejoindre')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionProvider.overrideWith((ref) => Stream<Session?>.value(null))],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    if (attendre) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 300));
    }
    return router;
  }

  testWidgets('grand écran : menu complet, et « Se connecter » mène à la connexion', (tester) async {
    final router = await afficher(tester, const Size(1440, 900));

    expect(tester.takeException(), isNull);
    expect(find.text('Votre tontine et vos ventes à crédit, tenues au franc près.'), findsOneWidget);
    // Les ancres du menu n'existent que sur grand écran.
    expect(find.widgetWithText(TextButton, 'Boutiques'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Sécurité'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Se connecter'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/connexion');
  });

  testWidgets('grand écran : l’ancre « Sécurité » fait défiler jusqu’à la section', (tester) async {
    await afficher(tester, const Size(1440, 900));

    await tester.tap(find.widgetWithText(TextButton, 'Sécurité'));
    await tester.pumpAndSettle();

    final section = tester.getTopLeft(find.byKey(LandingPage.cleSecurite));
    expect(section.dy, inInclusiveRange(-1, 900 * 0.5));
  });

  testWidgets('téléphone : menu réduit, page entière lisible jusqu’au pied sans débordement', (tester) async {
    final router = await afficher(tester, const Size(390, 844));

    expect(find.widgetWithText(TextButton, 'Boutiques'), findsNothing);
    expect(find.widgetWithText(TextButton, 'Se connecter'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Lancez votre groupe avant la prochaine réunion.'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Créer un compte').last);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/inscription');
  });

  testWidgets('tablette : la page tient sans débordement', (tester) async {
    await afficher(tester, const Size(820, 1180));
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Jamais deux fois'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('racine : la page d’accueil sur le web sans compte, l’écran de lancement ailleurs', (tester) async {
    await afficher(tester, const Size(1280, 800), page: const RacinePage(web: true));
    expect(find.byType(LandingPage), findsOneWidget);

    await afficher(tester, const Size(390, 844), page: const RacinePage(web: false), attendre: false);
    expect(find.byType(LandingPage), findsNothing);
    // L'écran de lancement : le logo qui tourne, le chargeur de la marque.
    expect(find.byType(ChargeurTontine), findsOneWidget);
  });
}
