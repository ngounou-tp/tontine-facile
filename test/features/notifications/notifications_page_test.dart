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

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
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
    expect(find.text('Tout lire'), findsNothing);
  });

  testWidgets('groupées par jour ; « Tout lire » vide la pastille', (tester) async {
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
    await pump(tester);

    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(find.text('Hier'), findsOneWidget);
    expect(find.text('Échéance dans 3 jours'), findsOneWidget);
    expect(find.text('Pénalité de retard appliquée'), findsOneWidget);
    expect(find.text('Nouvelle activité'), findsOneWidget, reason: 'un type inconnu reste lisible');

    await tester.tap(find.text('Tout lire'));
    await tester.pumpAndSettle();
    expect(notifications.notifications.every((n) => n.lue), isTrue);
    expect(find.text('Tout lire'), findsNothing);
  });

  testWidgets('toucher une notification sans destination la marque lue', (tester) async {
    notifications.ajouter(NotificationApp(id: 'n1', type: 'typeFutur', creeLe: DateTime.now()));
    await pump(tester);

    await tester.tap(find.text('Nouvelle activité'));
    await tester.pumpAndSettle();
    expect(notifications.notifications.single.lue, isTrue);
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
