import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/domain/entities/adhesion.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/boutique.dart';
import 'package:tontinefacile/domain/entities/marche.dart';
import 'package:tontinefacile/domain/enums/categorie_boutique.dart';
import 'package:tontinefacile/domain/enums/operateur_mobile_money.dart';
import 'package:tontinefacile/domain/enums/role_membre.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/domain/value_objects/numero_cameroun.dart';
import 'package:tontinefacile/features/auth/application/auth_providers.dart';
import 'package:tontinefacile/features/boutique/application/boutique_providers.dart';
import 'package:tontinefacile/features/boutique/presentation/pages/boutique_home_page.dart';
import 'package:tontinefacile/features/boutique/presentation/pages/creer_boutique_page.dart';
import 'package:tontinefacile/features/boutique/presentation/pages/versement_page.dart';
import 'package:tontinefacile/features/caisse_tontine/application/caisse_providers.dart';
import 'package:tontinefacile/features/marche/application/marche_providers.dart';
import 'package:tontinefacile/features/notifications/application/notifications_providers.dart';
import 'package:tontinefacile/shared/widgets/app_button.dart';

import '../../support/fakes.dart';

const _uid = 'uid-mireille';

void main() {
  late FakeAuthService auth;
  late FakeBoutiqueRepository boutiques;
  late FakeGroupesRepository groupes;
  late FakePreferencesSession preferences;
  late FakeMarcheRepository marche;

  setUp(() {
    auth = FakeAuthService(utilisateur: const AppUser(uid: _uid, email: 'm@example.com', emailVerified: true));
    boutiques = FakeBoutiqueRepository(auth: auth);
    groupes = FakeGroupesRepository(auth: auth, boutiques: boutiques);
    preferences = FakePreferencesSession();
    marche = FakeMarcheRepository(auth: auth);
  });

  Future<void> pump(WidgetTester tester, String initialLocation) async {
    // Écran de téléphone courant : les débordements se voient comme en vrai.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        notificationsRepositoryProvider.overrideWithValue(FakeNotificationsRepository()),
        caisseTontineRepositoryProvider.overrideWithValue(FakeCaisseTontineRepository()),
        groupesRepositoryProvider.overrideWithValue(groupes),
        preferencesSessionProvider.overrideWithValue(preferences),
        boutiqueRepositoryProvider.overrideWithValue(boutiques),
        marcheRepositoryProvider.overrideWithValue(marche),
      ],
    );
    addTearDown(container.dispose);
    container.listen(sessionProvider, (_, _) {});
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: AppRouter.choixPath, builder: (_, _) => const Text('BIENVENUE')),
        GoRoute(path: AppRouter.creerBoutiquePath, builder: (_, _) => const CreerBoutiquePage()),
        GoRoute(path: AppRouter.boutiquePath, builder: (_, _) => const BoutiqueHomePage()),
        GoRoute(path: AppRouter.versementPath, builder: (_, _) => const VersementPage()),
        GoRoute(path: AppRouter.groupesPath, builder: (_, _) => const Text('GROUPES')),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
  }

  Finder bouton(String libelle) => find.widgetWithText(AppButton, libelle);

  /// Valeur saisie dans le n-ième champ de l'écran (le texte d'exemple d'un
  /// champ reste dans l'arbre : `find.text` le confondrait avec la saisie).
  String champ(WidgetTester tester, int index) =>
      tester.widget<TextField>(find.byType(TextField).at(index)).controller!.text;

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Future<void> remplirIdentiteEtContact(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'Électro Akwa');
    await toucher(tester, find.text('Électroménager'));
    await toucher(tester, bouton('Suivant'));
    expect(find.text('2/4'), findsOneWidget);

    await toucher(tester, find.text('Douala'));
    // Étape contact : ville, quartier, téléphone, propriétaire.
    await tester.enterText(find.byType(TextField).at(2), '677123456');
    await tester.enterText(find.byType(TextField).at(3), 'Mireille Ngo');
    await toucher(tester, bouton('Suivant'));
    expect(find.text('3/4'), findsOneWidget);
  }

  group('ouverture de boutique', () {
    testWidgets("on circule librement ; l'étape quittée montre ses erreurs et l'ouverture reste bloquée", (tester) async {
      await pump(tester, AppRouter.creerBoutiquePath);
      expect(find.text('1/4'), findsOneWidget);

      await toucher(tester, bouton('Suivant'));
      expect(find.text('2/4'), findsOneWidget);

      await toucher(tester, find.byTooltip('Étape précédente'));
      expect(find.text('1/4'), findsOneWidget);
      expect(find.text("Donnez un nom d'au moins 2 lettres."), findsOneWidget);
      expect(find.text('Choisissez ce que vous vendez.'), findsOneWidget);

      for (var i = 0; i < 3; i++) {
        await toucher(tester, bouton('Suivant'));
      }
      expect(find.text('4/4'), findsOneWidget);
      expect(find.text('Pour terminer, complétez :'), findsOneWidget);
      expect(tester.widget<AppButton>(bouton('Ouvrir ma boutique')).onPressed, isNull);
      expect(boutiques.boutiques, isEmpty);
    });

    testWidgets("l'aperçu suit la saisie", (tester) async {
      await pump(tester, AppRouter.creerBoutiquePath);

      await tester.enterText(find.byType(TextField).at(0), 'Électro Akwa');
      await toucher(tester, find.text('Téléphonie'));

      // Au téléphone, la carte d'aperçu est au récapitulatif.
      for (var i = 0; i < 3; i++) {
        await toucher(tester, bouton('Suivant'));
      }
      expect(find.text('Électro Akwa'), findsWidgets);
      expect(find.text('ÉA'), findsOneWidget);
    });

    testWidgets(
      'parcours complet : le versement est pré-rempli depuis le contact, puis la boutique ouvre',
      (tester) async {
        await pump(tester, AppRouter.creerBoutiquePath);
        await remplirIdentiteEtContact(tester);

        expect(champ(tester, 0), '6 77 12 34 56', reason: 'numéro repris du contact');
        expect(find.text("MTN MoMo reconnu d'après le numéro"), findsOneWidget);
        expect(champ(tester, 1), 'Mireille Ngo', reason: 'titulaire repris');

        await toucher(tester, bouton('Suivant'));
        expect(find.text('Tout est prêt ?'), findsOneWidget);
        expect(find.text('MTN MoMo\n6 •• •• 34 56 · Mireille Ngo'), findsOneWidget);

        await toucher(tester, bouton('Ouvrir ma boutique'));

        expect(find.text('Votre boutique est ouverte'), findsOneWidget);
        final ouverte = boutiques.boutiques.values.single;
        expect(ouverte.nom, 'Électro Akwa');
        expect(ouverte.ville, 'Douala');
        expect(ouverte.categorie, CategorieBoutique.electromenager);
        expect(ouverte.versement?.operateur, OperateurMobileMoney.mtn);
        expect(ouverte.versement?.numero.chiffres, '677123456');

        await toucher(tester, bouton('Aller à ma boutique'));
        expect(find.text('Premiers pas'), findsOneWidget);
      },
    );

    testWidgets('le versement peut attendre : la boutique ouvre sans', (tester) async {
      await pump(tester, AppRouter.creerBoutiquePath);
      await remplirIdentiteEtContact(tester);

      await toucher(tester, bouton('Ajouter plus tard'));

      expect(find.text('À ajouter plus tard'), findsOneWidget);
      await toucher(tester, bouton('Ouvrir ma boutique'));
      expect(boutiques.boutiques.values.single.versement, isNull);
    });

    testWidgets("« Modifier » ramène à l'étape concernée", (tester) async {
      await pump(tester, AppRouter.creerBoutiquePath);
      await remplirIdentiteEtContact(tester);
      await toucher(tester, bouton('Suivant'));

      await toucher(tester, find.text('Modifier').first);

      expect(find.text('1/4'), findsOneWidget);
    });

    testWidgets('retour depuis la première étape : vers le choix du parcours', (tester) async {
      await pump(tester, AppRouter.creerBoutiquePath);

      await toucher(tester, find.byTooltip('Retour'));

      expect(find.text('BIENVENUE'), findsOneWidget);
    });
  });

  testWidgets('petit écran, nom très long, texte agrandi : tout le parcours reste lisible', (tester) async {
    await pump(tester, AppRouter.creerBoutiquePath);
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).at(0),
      'Établissements Ngo et Fils — Électroménager, Téléphonie et Accessoires de Bonapriso',
    );
    // L'utilisateur ferme le clavier (« OK ») avant de choisir la catégorie.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await toucher(tester, find.text('Mode & beauté'));
    await toucher(tester, bouton('Suivant'));
    await toucher(tester, find.text('Bamenda'));
    await tester.enterText(find.byType(TextField).at(1), 'Bonapriso, derrière le marché des fleurs');
    await tester.enterText(find.byType(TextField).at(2), '699123456');
    await tester.enterText(find.byType(TextField).at(3), 'Marie-Chantal Ngo Mbappé Épse Tchuente');
    await toucher(tester, bouton('Suivant'));
    expect(find.text("Orange Money reconnu d'après le numéro"), findsOneWidget);
    await toucher(tester, bouton('Suivant'));
    expect(find.text('Tout est prêt ?'), findsOneWidget);
    await toucher(tester, bouton('Ouvrir ma boutique'));
    expect(find.text('Votre boutique est ouverte'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('accueil de la boutique', () {
    void boutiqueOuverte({required Set<RoleMembre> roles, CompteVersement? versement}) {
      boutiques
        ..boutiques['b1'] = Boutique(
          id: 'b1',
          nom: 'Électro Akwa',
          categorie: CategorieBoutique.electromenager,
          ville: 'Douala',
          telephoneContact: NumeroCameroun.lire('677123456')!,
          description: 'Téléviseurs et réfrigérateurs.',
          versement: versement,
        )
        ..proprietaires['b1'] = roles.contains(RoleMembre.proprietaire) ? _uid : 'uid-autre';
      groupes.ajouterAdhesion(
        _uid,
        Adhesion(groupeId: 'b1', membreId: 'm1', nomGroupe: 'Électro Akwa', type: TypeGroupe.commerce, roles: roles),
      );
    }

    testWidgets('la propriétaire voit ce qui reste à faire, puis ajoute son compte de versement', (tester) async {
      boutiqueOuverte(roles: {RoleMembre.proprietaire, RoleMembre.tresorier});
      await pump(tester, AppRouter.boutiquePath);

      expect(find.text('Premiers pas'), findsOneWidget);
      expect(find.text('1 sur 4'), findsOneWidget);
      // La vente à crédit est ouverte : raccourcis et visibilité sur le
      // marché, plus aucune tâche « Bientôt ».
      expect(find.text('Bientôt'), findsNothing);
      expect(find.text('Produits'), findsOneWidget);
      expect(find.text('Commandes'), findsOneWidget);
      expect(find.text('Visible sur le marché'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Téléviseurs et réfrigérateurs.'), 200);
      expect(find.text('Aucun compte de versement'), findsOneWidget);

      await toucher(tester, bouton('Ajouter le compte'));
      expect(find.text('Compte de versement'), findsOneWidget);
      expect(champ(tester, 0), '6 77 12 34 56', reason: 'numéro de la boutique proposé');

      await tester.enterText(find.byType(TextField).at(1), 'Mireille Ngo');
      await toucher(tester, bouton('Enregistrer le compte'));

      expect(find.text('2 sur 4'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('MTN MoMo'), 200);
      expect(find.text('6 •• •• 34 56 · Mireille Ngo'), findsOneWidget);
      expect(find.text('Compte de versement enregistré.'), findsOneWidget);
    });

    testWidgets('un produit en vente coche « premiers pas », une demande apparaît à traiter', (tester) async {
      boutiqueOuverte(roles: {RoleMembre.proprietaire, RoleMembre.tresorier});
      await marche.enregistrerProduit(
        const Produit(id: '', boutiqueId: 'b1', nom: 'Réfrigérateur', prix: 240000, echeances: 6, periodicite: PeriodiciteAchat.mensuelle),
      );
      marche.boutiquesMarche.add(
        const BoutiqueMarche(
          id: 'b1',
          nom: 'Électro Akwa',
          categorie: CategorieBoutique.electromenager,
          ville: 'Douala',
          telephone: '677123456',
          nombreProduits: 1,
          prixMin: 240000,
        ),
      );
      await marche.demanderAchat(
        produitId: marche.produitsParId.keys.single,
        nomComplet: 'Paul Biya Ondoa',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await pump(tester, AppRouter.boutiquePath);

      expect(find.text('2 sur 4'), findsOneWidget);
      expect(find.text('1 à traiter'), findsOneWidget);
    });

    testWidgets('la visibilité sur le marché se règle depuis l’accueil', (tester) async {
      boutiqueOuverte(roles: {RoleMembre.proprietaire, RoleMembre.tresorier});
      await pump(tester, AppRouter.boutiquePath);

      await toucher(tester, find.text('Visible sur le marché'));

      expect(marche.publiees, {'b1'});
      expect(find.text('Votre boutique est visible sur le marché.'), findsOneWidget);
    });

    testWidgets("le trésorier voit l'état de l'encaissement, sans pouvoir le changer", (tester) async {
      boutiqueOuverte(roles: {RoleMembre.tresorier});
      await pump(tester, AppRouter.boutiquePath);

      await tester.scrollUntilVisible(find.text("Le propriétaire doit l'ajouter."), 200);
      expect(bouton('Ajouter le compte'), findsNothing);
    });

    testWidgets("un client ne voit ni les premiers pas ni l'encaissement", (tester) async {
      boutiqueOuverte(
        roles: {RoleMembre.membre},
        versement: CompteVersement(
          operateur: OperateurMobileMoney.orange,
          numero: NumeroCameroun.lire('699123456')!,
          titulaire: 'Mireille Ngo',
        ),
      );
      await pump(tester, AppRouter.boutiquePath);

      expect(find.text('Électro Akwa'), findsWidgets);
      expect(find.text('Premiers pas'), findsNothing);
      expect(find.text('Encaissement'), findsNothing);
    });

    testWidgets('petit écran, texte agrandi, noms longs : rien ne déborde', (tester) async {
      boutiqueOuverte(
        roles: {RoleMembre.proprietaire, RoleMembre.president, RoleMembre.tresorier},
        versement: CompteVersement(
          operateur: OperateurMobileMoney.orange,
          numero: NumeroCameroun.lire('699123456')!,
          titulaire: 'Marie-Chantal Ngo Mbappé Épse Tchuente et Associés',
        ),
      );
      await pump(tester, AppRouter.boutiquePath);
      tester.view.physicalSize = const Size(640, 1136);
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Orange Money'), 200);
      await toucher(tester, find.text('Orange Money'));
      expect(find.text('Compte de versement'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
