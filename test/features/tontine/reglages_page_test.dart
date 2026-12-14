import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/locale_controller.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/tontine/presentation/pages/reglages_page.dart';

Future<void> _pump(WidgetTester tester, Size taille, double ratio) async {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/reglages',
    routes: [
      GoRoute(path: '/reglages', builder: (_, _) => const ReglagesPage()),
      GoRoute(path: '/groupes', builder: (_, _) => const Text('GROUPES_PAGE')),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWith(
          (ref) => Stream.value(const Session(utilisateur: AppUser(uid: 'u-1', email: 'awa@example.com'))),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Android : compte en tête, groupe, préférences, session', (tester) async {
    await _pump(tester, const Size(1080, 3200), 3);

    expect(tester.takeException(), isNull);
    expect(find.text('awa@example.com'), findsOneWidget);
    expect(find.text('Mes groupes'), findsOneWidget);
    expect(find.text('Numéro de versement'), findsOneWidget);
    expect(find.text('Langue du téléphone'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
    expect(find.text('Supprimer mon compte'), findsOneWidget);

    await tester.tap(find.text('Mes groupes'));
    await tester.pumpAndSettle();
    expect(find.text('GROUPES_PAGE'), findsOneWidget);
  });

  testWidgets(
    'iOS : listes groupées, valeur grise à droite, pas de sous-titre',
    (tester) async {
      await _pump(tester, const Size(1170, 2532), 3);

      expect(tester.takeException(), isNull);
      expect(find.text('PRÉFÉRENCES'), findsOneWidget);
      expect(find.text('Langue du téléphone'), findsOneWidget);
      // Sur iOS, la ligne « Réglages de la tontine » n'a pas de sous-titre.
      expect(find.text('Nom, montant, pénalité, nombre de noms'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('bureau : grille de cartes et langue choisie sur place', (tester) async {
    await _pump(tester, const Size(1440, 1100), 1);

    expect(tester.takeException(), isNull);
    expect(find.text('Votre groupe, votre compte et la façon dont DjanguiBook travaille pour vous.'), findsOneWidget);
    expect(find.text('Compte et paiements'), findsOneWidget);
    expect(find.text('Session et compte'), findsOneWidget);
    expect(find.text('Vous pourrez vous reconnecter avec awa@example.com'), findsOneWidget);
    // Langue : contrôle segmenté Auto / FR / EN.
    expect(find.text('Auto'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(ReglagesPage)));
    expect(container.read(localeControllerProvider)?.languageCode, 'en');
  });
}
