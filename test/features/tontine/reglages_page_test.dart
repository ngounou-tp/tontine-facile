import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/locale_controller.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/profil.dart';
import 'package:tontinefacile/domain/entities/session.dart';
import 'package:tontinefacile/domain/enums/role_membre.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/caisse_tontine/application/caisse_providers.dart';
import 'package:tontinefacile/features/tontine/presentation/pages/reglages_page.dart';

import '../../support/fakes.dart';

const _presidente = Profil(
  uid: 'u-1',
  tontineId: 't-1',
  membreId: 'm-1',
  roles: {RoleMembre.proprietaire, RoleMembre.president},
  type: TypeGroupe.tontine,
);

/// Réglages, avec ou sans groupe ; [obstacles] : ce qui empêche la
/// suppression du compte côté serveur.
Future<FakeGroupesRepository> _pump(
  WidgetTester tester,
  Size taille,
  double ratio, {
  Profil? profil,
  List<String> obstacles = const [],
}) async {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final groupes = FakeGroupesRepository()..obstaclesSuppression = obstacles;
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
          (ref) => Stream.value(Session(utilisateur: const AppUser(uid: 'u-1', email: 'awa@example.com'), profil: profil)),
        ),
        groupesRepositoryProvider.overrideWithValue(groupes),
        authServiceProvider.overrideWithValue(FakeAuthService(utilisateur: const AppUser(uid: 'u-1', email: 'awa@example.com'))),
        preferencesSessionProvider.overrideWithValue(FakePreferencesSession()),
        caisseTontineRepositoryProvider.overrideWithValue(FakeCaisseTontineRepository()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return groupes;
}

void main() {
  testWidgets('tontine (Android) : compte, groupe, numéro de versement, préférences, session', (tester) async {
    await _pump(tester, const Size(1080, 3200), 3, profil: _presidente);

    expect(tester.takeException(), isNull);
    expect(find.text('awa@example.com'), findsOneWidget);
    expect(find.text('Mes groupes'), findsOneWidget);
    expect(find.text('Réglages de la tontine'), findsOneWidget);
    expect(find.text('Numéro de versement'), findsOneWidget);
    expect(find.text('Langue du téléphone'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
    expect(find.text('Supprimer mon compte'), findsOneWidget);

    await tester.tap(find.text('Mes groupes'));
    await tester.pumpAndSettle();
    expect(find.text('GROUPES_PAGE'), findsOneWidget);
  });

  testWidgets('client du marché, sans groupe : le compte seul, rien de la tontine', (tester) async {
    await _pump(tester, const Size(1080, 3200), 3);

    expect(tester.takeException(), isNull);
    expect(find.text('Mes groupes'), findsOneWidget);
    expect(find.text('Réglages de la tontine'), findsNothing);
    expect(find.text('Numéro de versement'), findsNothing);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });

  testWidgets('suppression impossible (argent en jeu, groupe à transmettre) : l’option n’apparaît pas', (tester) async {
    await _pump(tester, const Size(1080, 3200), 3, profil: _presidente, obstacles: const ['transfer_ownership_required']);
    expect(find.text('Supprimer mon compte'), findsNothing);
    expect(find.text('Se déconnecter'), findsOneWidget);
  });

  testWidgets('suppression : le bouton ne s’active qu’une fois le mot tapé', (tester) async {
    final groupes = await _pump(tester, const Size(1080, 3200), 3);
    await tester.tap(find.text('Supprimer mon compte'));
    await tester.pumpAndSettle();

    FilledButton bouton() => tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Supprimer définitivement'));
    expect(bouton().onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'supprimer');
    await tester.pump();
    expect(bouton().onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Supprimer définitivement'));
    await tester.pumpAndSettle();
    expect(groupes.compteSupprime, isTrue);
  });

  testWidgets(
    'iOS : listes groupées, valeur grise à droite, pas de sous-titre',
    (tester) async {
      await _pump(tester, const Size(1170, 2532), 3, profil: _presidente);

      expect(tester.takeException(), isNull);
      expect(find.text('PRÉFÉRENCES'), findsOneWidget);
      expect(find.text('Langue du téléphone'), findsOneWidget);
      // Sur iOS, la ligne « Réglages de la tontine » n'a pas de sous-titre.
      expect(find.text('Nom, montant, pénalité, nombre de noms'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('bureau : grille de cartes sans texte d’explication, langue choisie sur place', (tester) async {
    await _pump(tester, const Size(1440, 1100), 1, profil: _presidente);

    expect(tester.takeException(), isNull);
    expect(find.text('Votre groupe, votre compte et la façon dont DjanguiBook travaille pour vous.'), findsNothing);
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
