import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/notification_app.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/boutique/application/boutique_providers.dart';
import 'package:tontinefacile/features/marche/application/marche_providers.dart';
import 'package:tontinefacile/features/notifications/application/notifications_providers.dart';
import 'package:tontinefacile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:tontinefacile/l10n/gen/app_localizations.dart';

import '../../support/fakes.dart';

void main() {
  late FakeAuthService auth;
  late FakeBoutiqueRepository boutiques;
  late FakeGroupesRepository groupes;
  late FakeNotificationsRepository notifications;

  setUp(() {
    auth = FakeAuthService(utilisateur: const AppUser(uid: 'uid-awa', email: 'awa@example.com', emailVerified: true));
    boutiques = FakeBoutiqueRepository(auth: auth);
    groupes = FakeGroupesRepository(auth: auth, boutiques: boutiques);
    notifications = FakeNotificationsRepository();
  });

  Future<void> pump(WidgetTester tester, {Size taille = const Size(390, 844), double dpr = 3}) async {
    tester.view.physicalSize = taille * dpr;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        groupesRepositoryProvider.overrideWithValue(groupes),
        preferencesSessionProvider.overrideWithValue(FakePreferencesSession()),
        boutiqueRepositoryProvider.overrideWithValue(boutiques),
        marcheRepositoryProvider.overrideWithValue(FakeMarcheRepository(auth: auth)),
        notificationsRepositoryProvider.overrideWithValue(notifications),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionProvider, (_, _) {});
    final router = GoRouter(initialLocation: AppRouter.notificationsPath, routes: AppRouter.routes);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('boîte vide : elle explique ce qui arrivera ici', (tester) async {
    await pump(tester);
    expect(find.text('Rien de nouveau'), findsOneWidget);
    expect(find.byTooltip('Tout lire'), findsNothing);
  });

  testWidgets('non lues sous « Nouveau », lues sous « Plus tôt » ; « Tout lire » vide la pastille', (tester) async {
    final maintenant = DateTime.now();
    notifications
      ..ajouter(NotificationApp(
        id: 'n1',
        type: 'echeanceProche',
        creeLe: maintenant.subtract(const Duration(days: 1)),
        commandeId: 'c1',
        libelle: 'Téléviseur',
        montant: 40000,
      ))
      ..ajouter(NotificationApp(id: 'n2', type: 'penalite', creeLe: maintenant, commandeId: 'c1', libelle: 'Téléviseur'))
      ..ajouter(NotificationApp(id: 'n3', type: 'typeFutur', creeLe: maintenant));
    await notifications.marquerLues(['n1']);
    await pump(tester);

    expect(find.text('Nouveau'), findsOneWidget);
    expect(find.text('Plus tôt'), findsOneWidget);
    expect(find.text('Échéance dans 3 jours'), findsOneWidget);
    expect(find.text('Pénalité de retard appliquée'), findsOneWidget);
    expect(find.text('Nouvelle activité'), findsOneWidget, reason: 'un type inconnu reste lisible');

    await tester.tap(find.byTooltip('Tout lire'));
    await tester.pumpAndSettle();
    expect(notifications.notifications.every((n) => n.lue), isTrue);
    expect(find.byTooltip('Tout lire'), findsNothing);
  });

  testWidgets('toucher une notification sans destination la marque lue', (tester) async {
    notifications.ajouter(NotificationApp(id: 'n1', type: 'typeFutur', creeLe: DateTime.now()));
    await pump(tester);

    await tester.tap(find.text('Nouvelle activité'));
    await tester.pumpAndSettle();
    expect(notifications.notifications.single.lue, isTrue);
  });

  testWidgets('une échéance dépassée affiche ses jours de retard', (tester) async {
    final maintenant = DateTime.now();
    notifications.ajouter(NotificationApp(
      id: 'n1',
      type: 'retard',
      creeLe: maintenant,
      commandeId: 'c1',
      libelle: 'Réfrigérateur 250 L',
      montant: 30000,
      echeance: maintenant.subtract(const Duration(days: 16)),
    ));
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('16 j'), findsOneWidget);
  });

  testWidgets('bureau : filtres Toutes / Non lues / Tontine / Achats', (tester) async {
    final maintenant = DateTime.now();
    notifications
      ..ajouter(NotificationApp(id: 'n1', type: 'penalite', creeLe: maintenant, commandeId: 'c1', libelle: 'Téléviseur'))
      ..ajouter(NotificationApp(id: 'n2', type: 'versementTontineEffectue', creeLe: maintenant, groupeId: 'g1'));
    await pump(tester, taille: const Size(1440, 1000), dpr: 1);

    expect(tester.takeException(), isNull);
    expect(find.text('Tous vos groupes et achats'), findsOneWidget);
    expect(find.text('À traiter'), findsOneWidget);
    expect(find.text('Pénalité de retard appliquée'), findsOneWidget);

    await tester.tap(find.text('Tontine'));
    await tester.pumpAndSettle();
    expect(find.text('Pénalité de retard appliquée'), findsNothing);

    await tester.tap(find.text('Achats'));
    await tester.pumpAndSettle();
    expect(find.text('Pénalité de retard appliquée'), findsOneWidget);
  });

  test('chaque type envoyé par le serveur a son titre', () {
    final l10n = lookupAppLocalizations(const Locale('fr'));
    const types = [
      'demandeAcceptee', 'demandeRefusee', 'commandeAnnulee', 'achatSolde', 'remiseSignalee', 'reponseProbleme',
      'paiementEnregistre', 'paiementConteste', 'paiementConfirme', 'penalite', 'penaliteLevee', 'penaliteMaintenue',
      'reechelonnementPropose', 'echeanceProche', 'echeanceAujourdhui', 'retard', 'nouvelleDemande', 'venteAcceptee',
      'abandonClient', 'problemeSignale', 'commandeSoldee', 'receptionConfirmee', 'paiementAVerifier', 'paiementRecu',
      'penaliteContestee', 'reechelonnementAccepte', 'reechelonnementRefuse', 'retardClient',
      'versementTontinePrepare', 'versementTontineEffectue',
    ];
    for (final type in types) {
      expect(titreNotification(l10n, type), isNot(l10n.notifGeneric), reason: type);
    }
  });
}
