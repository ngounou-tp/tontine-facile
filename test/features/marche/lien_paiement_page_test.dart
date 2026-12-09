import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/marche.dart';
import 'package:tontinefacile/domain/value_objects/numero_cameroun.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/boutique/application/boutique_providers.dart';
import 'package:tontinefacile/features/caisse_tontine/application/caisse_providers.dart';
import 'package:tontinefacile/features/marche/application/marche_providers.dart';
import 'package:tontinefacile/features/notifications/application/notifications_providers.dart';
import 'package:tontinefacile/shared/widgets/app_button.dart';

import '../../support/fakes.dart';

/// Lien de paiement envoyé par WhatsApp : la page s'ouvre sans compte, le
/// client lit les conditions, les accepte, puis peut payer.
void main() {
  late FakeAuthService auth;
  late FakeMarcheRepository marche;
  late String jeton;
  late String commandeId;

  setUp(() async {
    // La boutique crée la vente avec son compte…
    final boutique = FakeAuthService(
      utilisateur: const AppUser(uid: 'uid-boutique', email: 'shop@example.com', emailVerified: true),
    );
    marche = FakeMarcheRepository(auth: boutique);
    marche.produitsParId['frigo'] = const Produit(
      id: 'frigo',
      boutiqueId: 'b1',
      nom: 'Réfrigérateur 250 L',
      prix: 120000,
      echeances: 4,
      periodicite: PeriodiciteAchat.mensuelle,
    );
    commandeId = await marche.creerVente(
      produitId: 'frigo',
      nomClient: 'Bruno Ekotto',
      telephone: NumeroCameroun.lire('699000111')!,
    );
    jeton = marche.commandes[commandeId]!.jetonLien!;
    // … le client, lui, n'est pas connecté.
    auth = FakeAuthService();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final boutiques = FakeBoutiqueRepository(auth: auth);
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()),
        caisseTontineRepositoryProvider.overrideWithValue(FakeCaisseTontineRepository()),
        groupesRepositoryProvider.overrideWithValue(FakeGroupesRepository(auth: auth, boutiques: boutiques)),
        preferencesSessionProvider.overrideWithValue(FakePreferencesSession()),
        boutiqueRepositoryProvider.overrideWithValue(boutiques),
        marcheRepositoryProvider.overrideWithValue(marche),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionProvider, (_, _) {});
    final router = GoRouter(initialLocation: AppRouter.lienPaiementPath(jeton), routes: AppRouter.routes);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder bouton(String libelle) => find.widgetWithText(AppButton, libelle);

  testWidgets('sans compte : lire, accepter les conditions, puis payer', (tester) async {
    await pump(tester);

    expect(find.text('Bonjour Bruno Ekotto'), findsOneWidget);
    expect(find.text('Réfrigérateur 250 L'), findsWidgets);
    expect(find.text('Lisez le plan et les conditions, puis acceptez pour commencer à payer.'), findsOneWidget);

    // Le bouton reste inactif tant que les conditions ne sont pas cochées.
    final accepter = bouton('Accepter l’achat');
    await tester.ensureVisible(accepter);
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(accepter).onPressed, isNull);

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.tap(accepter);
    await tester.pumpAndSettle();

    expect(marche.appels, contains('accepterLien'));
    expect(marche.commandes[commandeId]!.statut, StatutCommande.enCours);
    expect(marche.commandes[commandeId]!.conditionsAccepteesLe, isNotNull);
    expect(find.text('Payer par Mobile Money'), findsOneWidget);
  });

  testWidgets('un lien inconnu ne révèle rien', (tester) async {
    jeton = 'inconnu';
    await pump(tester);
    expect(find.text('Bonjour Bruno Ekotto'), findsNothing);
    expect(find.text('Payer par Mobile Money'), findsNothing);
  });
}
