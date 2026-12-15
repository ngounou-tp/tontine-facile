import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/notifications/application/notifications_providers.dart';
import 'package:tontinefacile/shared/layout/coque_adaptative.dart';
import 'package:tontinefacile/shared/layout/sections.dart';

/// La coque pose la navigation propre à chaque largeur : barre d'onglets au
/// téléphone (sauf sur les formulaires), rail sur tablette, barre latérale
/// sur ordinateur et web.
void main() {
  // Un client du marché sans groupe : Marché, Achats, Notifications, Groupes.
  final navigation = NavigationEspace.pour(null);

  Future<GoRouter> afficher(WidgetTester tester, Size taille, String depart) async {
    tester.view.physicalSize = taille;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Widget page(String titre) => Scaffold(appBar: AppBar(title: Text(titre)), body: const SizedBox.expand());
    final router = GoRouter(
      initialLocation: depart,
      routes: [
        ShellRoute(
          builder: (_, state, child) => CoqueAdaptative(emplacement: state.uri.path, child: child),
          routes: [
            GoRoute(path: AppRouter.marchePath, builder: (_, _) => page('page marché')),
            GoRoute(path: '${AppRouter.achatsPath}/:id/payer', builder: (_, _) => page('page payer')),
            GoRoute(path: '${AppRouter.achatsPath}/:id', builder: (_, _) => page('page détail')),
            GoRoute(path: AppRouter.achatsPath, builder: (_, _) => page('page achats')),
            GoRoute(path: AppRouter.notificationsPath, builder: (_, _) => page('page notifications')),
            GoRoute(path: AppRouter.groupesPath, builder: (_, _) => page('page groupes')),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith((ref) => Stream<Session?>.value(null)),
          navigationEspaceProvider.overrideWithValue(navigation),
          notificationsNonLuesProvider.overrideWithValue(3),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets("téléphone : barre d'onglets sur les écrans d'un onglet, absente sur un formulaire", (tester) async {
    final router = await afficher(tester, const Size(390, 844), AppRouter.marchePath);
    expect(find.byType(BarreOnglets), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    await tester.tap(find.text('Mes achats').last);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.achatsPath);
    expect(find.text('page achats'), findsOneWidget);

    router.go('${AppRouter.achatsPath}/c1');
    await tester.pumpAndSettle();
    expect(find.byType(BarreOnglets), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget, reason: 'Android : NavigationBar Material 3');

    router.go('${AppRouter.achatsPath}/c1/payer');
    await tester.pumpAndSettle();
    expect(find.byType(BarreOnglets), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('téléphone : « Plus » ouvre ce qui n’a pas d’onglet — groupes, compte, déconnexion', (tester) async {
    final router = await afficher(tester, const Size(390, 844), AppRouter.marchePath);
    await tester.tap(find.text('Plus'));
    await tester.pumpAndSettle();
    expect(find.text('Changer de groupe'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);

    await tester.tap(find.text('Mes groupes'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.groupesPath);
    // La barre reste là : « Plus » est l'onglet allumé.
    expect(find.byType(BarreOnglets), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    "téléphone iOS : barre d'onglets iOS, pas de NavigationBar Material",
    (tester) async {
      await afficher(tester, const Size(390, 844), AppRouter.marchePath);
      expect(find.byType(BarreOnglets), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  test("tontine : cinq onglets au téléphone, membres et déclarations sous l'accueil", () {
    final nav = NavigationEspace(
      principales: const [],
      generales: const [],
      ongletsMobiles: [
        for (final c in [AppRouter.accueilPath, AppRouter.echeancierPath, AppRouter.cagnottePath])
          SectionNavigation(chemin: c, icone: Icons.circle, iconeActive: Icons.circle, libelle: (_) => c, prefixes: [
            if (c == AppRouter.accueilPath) ...[AppRouter.membresPath, AppRouter.declarationsPath],
          ]),
      ],
    );
    expect(nav.ongletMobile('${AppRouter.membresPath}/m1')?.chemin, AppRouter.accueilPath);
    expect(nav.afficheBarreMobile(AppRouter.declarationsPath), isTrue);
    expect(nav.afficheBarreMobile('${AppRouter.membresPath}/ajouter'), isFalse);
    expect(nav.afficheBarreMobile('${AppRouter.reglagesPath}/tontine'), isFalse);
  });

  testWidgets('tablette : rail du groupe, barre du haut, pas de barre en bas', (tester) async {
    await afficher(tester, const Size(820, 1180), AppRouter.marchePath);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byTooltip('Mon compte'), findsOneWidget);
    expect(find.byType(BarreOnglets), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ordinateur : les espaces à gauche, groupes et réglages dans le menu du compte, pastille des notifications', (tester) async {
    final router = await afficher(tester, const Size(1440, 900), AppRouter.marchePath);
    expect(find.byType(BarreOnglets), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    // Le client : marché, achats et notifications à gauche ; groupes et
    // réglages derrière le menu du compte.
    for (final libelle in ['Marché', 'Mes achats', 'Notifications']) {
      expect(find.text(libelle), findsWidgets, reason: libelle);
    }
    expect(find.text('Mes groupes'), findsNothing);
    expect(find.byTooltip('Mon compte'), findsOneWidget);
    await tester.tap(find.byTooltip('Mon compte'));
    await tester.pumpAndSettle();
    expect(find.text('Mes groupes'), findsOneWidget);
    expect(find.text('Réglages'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
    await tester.tap(find.text('Mes groupes'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.groupesPath);
    router.go(AppRouter.marchePath);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Notifications').first);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, AppRouter.notificationsPath);
    expect(tester.takeException(), isNull);
  });
}
