import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/domain/entities/adhesion.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/boutique.dart';
import 'package:tontinefacile/domain/entities/marche.dart';
import 'package:tontinefacile/domain/enums/categorie_boutique.dart';
import 'package:tontinefacile/domain/enums/role_membre.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/domain/value_objects/numero_cameroun.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/boutique/application/boutique_providers.dart';
import 'package:tontinefacile/features/caisse_tontine/application/caisse_providers.dart';
import 'package:tontinefacile/features/marche/application/marche_providers.dart';
import 'package:tontinefacile/features/notifications/application/notifications_providers.dart';
import 'package:tontinefacile/shared/widgets/app_button.dart';

import '../../support/fakes.dart';

const _compte = 'uid-awa';
const _boutique = 'b1';

void main() {
  late FakeAuthService auth;
  late FakeBoutiqueRepository boutiques;
  late FakeGroupesRepository groupes;
  late FakeMarcheRepository marche;

  setUp(() {
    auth = FakeAuthService(utilisateur: const AppUser(uid: _compte, email: 'awa@example.com', emailVerified: true));
    boutiques = FakeBoutiqueRepository(auth: auth);
    groupes = FakeGroupesRepository(auth: auth, boutiques: boutiques);
    marche = FakeMarcheRepository(auth: auth);
    marche.boutiquesMarche.add(
      const BoutiqueMarche(
        id: _boutique,
        nom: 'Électro Akwa',
        categorie: CategorieBoutique.electromenager,
        ville: 'Douala',
        telephone: '677123456',
        nombreProduits: 1,
        prixMin: 240000,
      ),
    );
    marche.produitsParId['tv'] = const Produit(
      id: 'tv',
      boutiqueId: _boutique,
      nom: 'Téléviseur 43 pouces',
      prix: 240000,
      echeances: 6,
      periodicite: PeriodiciteAchat.mensuelle,
    );
  });

  /// La boutique est tenue par le même compte : il voit ses achats et les
  /// paiements reçus.
  void tenirLaBoutique() {
    boutiques.boutiques[_boutique] = Boutique(
      id: _boutique,
      nom: 'Électro Akwa',
      categorie: CategorieBoutique.electromenager,
      ville: 'Douala',
      telephoneContact: NumeroCameroun.lire('677123456')!,
    );
    groupes.ajouterAdhesion(
      _compte,
      const Adhesion(
        groupeId: _boutique,
        membreId: 'm1',
        nomGroupe: 'Électro Akwa',
        type: TypeGroupe.commerce,
        roles: {RoleMembre.proprietaire, RoleMembre.tresorier},
      ),
    );
  }

  /// Un achat accepté et 40 000 FCFA déclarés hors application, preuve jointe.
  Future<String> paiementDeclare() async {
    final id = await marche.demanderAchat(
      produitId: 'tv',
      nomComplet: 'Paul Essomba',
      telephone: NumeroCameroun.lire('699000111')!,
      accepterConditions: true,
    );
    await marche.repondreDemande(id, accepter: true);
    await marche.declarerPaiement(commandeId: id, montant: 40000, datePaiement: DateTime.now(), preuve: Uint8List(1));
    return id;
  }

  Future<void> pump(WidgetTester tester, String chemin, {Size taille = const Size(390, 844)}) async {
    tester.view.physicalSize = taille * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()),
        caisseTontineRepositoryProvider.overrideWithValue(FakeCaisseTontineRepository()),
        groupesRepositoryProvider.overrideWithValue(groupes),
        preferencesSessionProvider.overrideWithValue(FakePreferencesSession()),
        boutiqueRepositoryProvider.overrideWithValue(boutiques),
        marcheRepositoryProvider.overrideWithValue(marche),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: GoRouter(initialLocation: chemin, routes: AppRouter.routes),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  StatutPaiementCommande statut(String commandeId) => marche.commandes[commandeId]!.paiements.single.statut;

  testWidgets('boutique, téléphone : le paiement à vérifier se confirme depuis la liste', (tester) async {
    tenirLaBoutique();
    final id = await paiementDeclare();
    await pump(tester, AppRouter.paiementsBoutiquePath);

    expect(find.text('1 paiement attend votre vérification'), findsOneWidget);
    expect(find.text('Paul Essomba'), findsOneWidget);
    expect(find.text('Voir la preuve'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirmer'));
    await tester.pumpAndSettle();

    expect(statut(id), StatutPaiementCommande.confirme);
    expect(find.text('Confirmé'), findsWidgets);
    expect(find.text('1 paiement attend votre vérification'), findsNothing);
  });

  testWidgets('boutique, bureau : tableau, détail en panneau, contestation motivée', (tester) async {
    tenirLaBoutique();
    final id = await paiementDeclare();
    await pump(tester, AppRouter.paiementsBoutiquePath, taille: const Size(1440, 1000));

    expect(find.text('PAYÉ PAR'), findsOneWidget);
    await tester.tap(find.text('Paul Essomba'));
    await tester.pumpAndSettle();
    expect(find.text('Ouvrir la commande'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Contester').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Rien reçu sur le compte');
    await tester.tap(find.widgetWithText(FilledButton, 'Contester').last);
    await tester.pumpAndSettle();

    expect(statut(id), StatutPaiementCommande.conteste);
    expect(marche.commandes[id]!.paiements.single.motifContestation, 'Rien reçu sur le compte');
    // Le panneau, relu en direct, montre la décision.
    expect(find.text('Rien reçu sur le compte'), findsWidgets);
  });

  testWidgets('client : ses paiements, et la confirmation de la boutique arrive en direct', (tester) async {
    final id = await paiementDeclare();
    await pump(tester, AppRouter.mesPaiementsPath);

    expect(find.text('Mes paiements'), findsWidgets);
    expect(find.text('Électro Akwa'), findsOneWidget);
    expect(find.text('À vérifier'), findsWidgets);
    expect(find.widgetWithText(FilledButton, 'Confirmer'), findsNothing);

    final paiement = marche.commandes[id]!.paiements.single;
    await marche.examinerPaiement(paiement.id, confirmer: true);
    await tester.pumpAndSettle();

    expect(find.text('Confirmé'), findsWidgets);
  });

  testWidgets('reçu : annoncé avant confirmation, puis à envoyer par WhatsApp ou en PDF (boutique)', (tester) async {
    tenirLaBoutique();
    final id = await paiementDeclare();
    await pump(tester, AppRouter.paiementsBoutiquePath, taille: const Size(1440, 1000));

    await tester.tap(find.text('Paul Essomba'));
    await tester.pumpAndSettle();
    expect(find.text('Le reçu sera créé dès que le paiement sera confirmé.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Confirmer').last);
    await tester.pumpAndSettle();

    final numero = marche.commandes[id]!.paiements.single.numeroRecu;
    expect(numero, isNotNull);
    expect(find.text('Reçu n° $numero'), findsWidgets);
    expect(find.widgetWithText(AppButton, 'Envoyer par WhatsApp'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Télécharger le reçu (PDF)'), findsOneWidget);
    // Dans le tableau aussi, sous le panneau.
    expect(find.widgetWithText(TextButton, 'Reçu'), findsOneWidget);
  });

  testWidgets('reçu : le client le télécharge depuis son paiement confirmé', (tester) async {
    final id = await paiementDeclare();
    await marche.examinerPaiement(marche.commandes[id]!.paiements.single.id, confirmer: true);
    await pump(tester, AppRouter.mesPaiementsPath);

    expect(find.widgetWithText(TextButton, 'Reçu'), findsOneWidget);
    await tester.tap(find.text('Électro Akwa'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Télécharger le reçu (PDF)'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Envoyer par WhatsApp'), findsNothing);
  });

  testWidgets('client : un paiement contesté se déclare à nouveau', (tester) async {
    final id = await paiementDeclare();
    await marche.examinerPaiement(marche.commandes[id]!.paiements.single.id, confirmer: false, motif: 'Montant différent');
    await pump(tester, AppRouter.mesPaiementsPath);

    await tester.tap(find.text('Électro Akwa'));
    await tester.pumpAndSettle();
    expect(find.text('Montant différent'), findsWidgets);

    await tester.ensureVisible(find.text('Déclarer à nouveau'));
    await tester.tap(find.text('Déclarer à nouveau'));
    await tester.pumpAndSettle();
    expect(find.text('Déclarer à nouveau'), findsNothing);
  });
}
