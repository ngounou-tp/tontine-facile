import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/domain/entities/adhesion.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/enums/role_membre.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/auth/presentation/pages/nouveau_mot_de_passe_page.dart';
import 'package:tontinefacile/features/caisse_tontine/application/caisse_providers.dart';
import 'package:tontinefacile/features/groupes/presentation/pages/mes_groupes_page.dart';
import 'package:tontinefacile/features/notifications/application/notifications_providers.dart';

import '../../support/fakes.dart';

const _uid = 'uid-1';

void main() {
  late FakeAuthService auth;
  late FakeGroupesRepository groupes;
  late FakePreferencesSession preferences;

  setUp(() {
    auth = FakeAuthService(utilisateur: const AppUser(uid: _uid, email: 'a@b.c', emailVerified: true));
    groupes = FakeGroupesRepository(auth: auth)
      ..ajouterAdhesion(
        _uid,
        const Adhesion(
          groupeId: 'g1',
          membreId: 'm1',
          nomGroupe: 'Tontine des Dames',
          type: TypeGroupe.tontine,
          roles: {RoleMembre.proprietaire, RoleMembre.tresorier},
        ),
      )
      ..ajouterAdhesion(
        _uid,
        const Adhesion(
          groupeId: 'g2',
          membreId: 'm2',
          nomGroupe: 'Njangi du quartier',
          type: TypeGroupe.tontine,
          roles: {RoleMembre.membre},
        ),
      );
    preferences = FakePreferencesSession();
  });

  Future<GoRouter> pump(WidgetTester tester, String initialLocation, {Size taille = const Size(390, 844), double dpr = 3}) async {
    tester.view.physicalSize = taille * dpr;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()),
        caisseTontineRepositoryProvider.overrideWithValue(FakeCaisseTontineRepository()),
        groupesRepositoryProvider.overrideWithValue(groupes),
        preferencesSessionProvider.overrideWithValue(preferences),
        // La carte du groupe affiché montre son avancement (tours, déclarations).
        tontineRepositoryProvider.overrideWithValue(FakeTontineRepository()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionProvider, (_, _) {});
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: AppRouter.rootPath, builder: (_, _) => const Text('ACCUEIL')),
        GoRoute(path: AppRouter.groupesPath, builder: (_, _) => const MesGroupesPage()),
        GoRoute(path: AppRouter.creerTontinePath, builder: (_, _) => const Text('CREER')),
        GoRoute(path: AppRouter.creerBoutiquePath, builder: (_, _) => const Text('CREER_BOUTIQUE')),
        GoRoute(path: AppRouter.rejoindrePath, builder: (_, _) => const Text('REJOINDRE')),
        GoRoute(path: AppRouter.nouveauMotDePassePath, builder: (_, _) => const NouveauMotDePassePage()),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('liste les groupes avec les rôles, et marque le groupe affiché', (tester) async {
    await pump(tester, AppRouter.groupesPath);

    expect(find.text('Tontine des Dames'), findsOneWidget);
    expect(find.text('Tontine · Propriétaire · Trésorier(ère)'), findsOneWidget);
    expect(find.text('Njangi du quartier'), findsOneWidget);
    expect(find.text('Tontine · Membre'), findsOneWidget);
    expect(find.text('Affiché'), findsOneWidget);
  });

  testWidgets('toucher un groupe le rend affiché et ramène à l’accueil', (tester) async {
    await pump(tester, AppRouter.groupesPath);

    await tester.tap(find.text('Njangi du quartier'));
    await tester.pumpAndSettle();

    expect(preferences.groupeCourant(_uid), 'g2');
    expect(find.text('ACCUEIL'), findsOneWidget);
  });

  testWidgets('on peut rejoindre avec un code sur place, ou créer un groupe', (tester) async {
    await pump(tester, AppRouter.groupesPath);

    expect(find.text('Rejoindre avec un code'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ab1');
    await tester.ensureVisible(find.text('Rejoindre'));
    await tester.tap(find.text('Rejoindre'));
    await tester.pumpAndSettle();
    expect(find.text('Saisissez les 6 caractères du code d’invitation.'), findsOneWidget);

    await tester.tap(find.text('Créer un groupe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créer une tontine'));
    await tester.pumpAndSettle();
    expect(find.text('CREER'), findsOneWidget);
  });

  testWidgets('bureau : cartes des groupes, rejoindre et créer côte à côte', (tester) async {
    await pump(tester, AppRouter.groupesPath, taille: const Size(1440, 1000), dpr: 1);

    expect(tester.takeException(), isNull);
    expect(find.text('Changer, créer ou rejoindre'), findsOneWidget);
    expect(find.text('Ouvrir le groupe'), findsNWidgets(2));
    expect(find.text('Créer une tontine'), findsOneWidget);

    await tester.tap(find.text('Ouvrir le groupe').last);
    await tester.pumpAndSettle();
    expect(preferences.groupeCourant(_uid), 'g2');
  });

  testWidgets('nouveau mot de passe : confirmation obligatoire, puis enregistrement', (tester) async {
    await pump(tester, AppRouter.nouveauMotDePassePath);

    await tester.enterText(find.byType(TextFormField).at(0), 'nouveau-secret');
    await tester.enterText(find.byType(TextFormField).at(1), 'autre-chose');
    await tester.ensureVisible(find.text('Enregistrer le mot de passe'));
    await tester.tap(find.text('Enregistrer le mot de passe'));
    await tester.pumpAndSettle();
    expect(find.text('Les mots de passe ne correspondent pas.'), findsOneWidget);
    expect(auth.dernierMotDePasse, isNull);

    await tester.enterText(find.byType(TextFormField).at(1), 'nouveau-secret');
    await tester.ensureVisible(find.text('Enregistrer le mot de passe'));
    await tester.tap(find.text('Enregistrer le mot de passe'));
    await tester.pumpAndSettle();
    expect(auth.dernierMotDePasse, 'nouveau-secret');
    expect(find.text('ACCUEIL'), findsOneWidget);
  });

  testWidgets("une boutique se reconnaît à son type, et l'on peut en ouvrir une", (tester) async {
    groupes.ajouterAdhesion(
      _uid,
      const Adhesion(
        groupeId: 'b1',
        membreId: 'm3',
        nomGroupe: 'Électro Akwa',
        type: TypeGroupe.commerce,
        roles: {RoleMembre.proprietaire},
      ),
    );
    await pump(tester, AppRouter.groupesPath);

    expect(find.text('Boutique · Propriétaire'), findsOneWidget);

    await tester.tap(find.text('Créer un groupe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ouvrir une boutique'));
    await tester.pumpAndSettle();

    expect(find.text('CREER_BOUTIQUE'), findsOneWidget);
  });
}
