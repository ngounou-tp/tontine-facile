import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tontinefacile/app/router.dart';
import 'package:tontinefacile/app/theme.dart';
import 'package:tontinefacile/core/utils/amount_formatter.dart';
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

const _client = 'uid-awa';
const _boutique = 'b1';

void main() {
  late FakeAuthService auth;
  late FakeBoutiqueRepository boutiques;
  late FakeGroupesRepository groupes;
  late FakeMarcheRepository marche;

  setUp(() {
    auth = FakeAuthService(utilisateur: const AppUser(uid: _client, email: 'awa@example.com', emailVerified: true));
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
        description: 'Téléviseurs et réfrigérateurs.',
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

  Future<void> pump(WidgetTester tester, String initialLocation, {Size taille = const Size(390, 844)}) async {
    tester.view.physicalSize = taille * 3;
    tester.view.devicePixelRatio = 3;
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
    final router = GoRouter(initialLocation: initialLocation, routes: AppRouter.routes);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder bouton(String libelle) => find.widgetWithText(AppButton, libelle);

  /// Bouton de la boîte de dialogue ouverte (la page derrière peut porter
  /// le même libellé).
  Finder dansDialogue(String libelle) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, libelle));

  /// Les listes se construisent au fil du défilement : fait venir [cible]
  /// à l'écran (vers le bas, ou vers le haut si [pas] est négatif).
  Future<void> voir(WidgetTester tester, Finder cible, {double pas = 200}) async {
    if (cible.evaluate().isNotEmpty) return;
    await tester.scrollUntilVisible(
      cible,
      pas,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    );
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await voir(tester, cible);
    await tester.ensureVisible(cible);
    await tester.pumpAndSettle();
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  group('client', () {
    testWidgets('bureau : bannière, filtres déroulants, vitrine en grille ou tableau', (tester) async {
      await pump(tester, AppRouter.marchePath, taille: const Size(1440, 1000));

      expect(tester.takeException(), isNull);
      expect(find.text('Achetez maintenant, payez petit à petit'), findsOneWidget);
      // Filtres en menus déroulants à choix multiples, « Tous » par défaut.
      expect(find.text('Catégories : '), findsOneWidget);
      expect(find.text('Prix : '), findsOneWidget);
      await toucher(tester, find.text('Prix : '));
      expect(find.text('Tous'), findsWidgets);
      await toucher(tester, find.textContaining('Moins de'));
      expect(find.text('Téléviseur 43 pouces'), findsNothing, reason: 'filtré');
      await tester.tap(find.textContaining('Moins de').last);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      // Vitrine : carte du produit, prix comptant et plan à crédit.
      expect(find.text('Téléviseur 43 pouces'), findsOneWidget);
      expect(find.textContaining('6 × ${formatNumber(40000)}'), findsOneWidget);

      // Vue liste : le tableau des équipements, plan en colonne.
      await toucher(tester, find.byTooltip('Liste'));
      expect(find.text('6 × ${formatNumber(40000)}'), findsOneWidget);
      await toucher(tester, find.byTooltip('Grille'));

      await toucher(tester, find.text('Voir'));
      expect(find.text('Téléviseur 43 pouces'), findsWidgets);
    });

    testWidgets('écran moyen (1 100 px) : filtres en ligne au-dessus, tableau sur toute la largeur', (tester) async {
      await pump(tester, AppRouter.marchePath, taille: const Size(1100, 900));

      expect(tester.takeException(), isNull);
      expect(find.text('Catégories : '), findsOneWidget);
      expect(find.byTooltip('Liste'), findsOneWidget);
      expect(find.text('Téléviseur 43 pouces'), findsOneWidget);
      expect(find.textContaining('6 × ${formatNumber(40000)}'), findsOneWidget);
    });

    testWidgets('du marché à la demande : le plan est clair avant d’envoyer', (tester) async {
      await pump(tester, AppRouter.marchePath);

      // Le marché s'ouvre sur les équipements de toutes les boutiques, avec
      // leur plan à crédit en une ligne.
      expect(find.text('Téléviseur 43 pouces'), findsOneWidget);
      expect(find.textContaining('ou 6 × ${formatNumber(40000)}/mois'), findsOneWidget);
      expect(find.textContaining('paiement protégé'), findsOneWidget);
      await toucher(tester, find.text('Boutiques (1)'));
      expect(find.text('Électro Akwa'), findsOneWidget);
      await toucher(tester, find.text('Électro Akwa'));

      expect(find.text('Téléviseur 43 pouces'), findsOneWidget);
      expect(find.text('6 mois × ${formatAmount(40000)}'), findsOneWidget);
      await toucher(tester, bouton('Acheter à crédit'));

      // La fiche : le plan avant tout engagement, « Demander » collé en bas.
      expect(find.text('Votre plan de paiement'), findsOneWidget);
      expect(find.textContaining('À l’acceptation'), findsOneWidget);
      expect(find.text('+ 3 autres échéances'), findsOneWidget);
      await voir(tester, find.text('Poser une question'));
      expect(find.text('Poser une question'), findsOneWidget);
      await toucher(tester, find.text('Demander'));

      // Android : trois étapes. Le plan, puis les coordonnées — on ne passe
      // pas sans elles.
      await toucher(tester, bouton('Suivant'));
      await toucher(tester, bouton('Suivant'));
      expect(find.text('Indiquez votre nom (2 caractères au moins).'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'Awa Ndiaye');
      await tester.enterText(find.byType(TextField).at(1), '699000111');
      await toucher(tester, bouton('Suivant'));

      // Rien n'est envoyé tant que les conditions du plan ne sont pas
      // acceptées (de façon horodatée).
      await toucher(tester, bouton('Envoyer la demande'));
      expect(marche.commandes, isEmpty);
      expect(find.text('Acceptez les conditions du plan pour continuer.'), findsOneWidget);
      await toucher(tester, find.byType(CheckboxListTile));
      await toucher(tester, bouton('Envoyer la demande'));

      final commande = marche.commandes.values.single;
      expect(commande.statut, StatutCommande.enAttente);
      expect(commande.telephoneClient, '699000111');
      // « Ma demande » : les étapes, la boutique examine.
      expect(find.text('Demande envoyée'), findsWidgets);
      expect(find.text('En examen'), findsOneWidget);
      expect(bouton('Retirer ma demande'), findsOneWidget);
    });

    testWidgets('iOS : la demande s’ouvre en feuille, « Envoyer » dans la barre', (tester) async {
      await pump(tester, AppRouter.demandeAchatPath(_boutique, 'tv'));
      await toucher(tester, find.text('Demander'));
      expect(find.text('Achat à crédit'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Awa Ndiaye');
      await tester.enterText(find.byType(TextField).at(1), '699000111');
      await toucher(tester, find.byType(CheckboxListTile));
      await toucher(tester, find.text('Envoyer'));

      expect(marche.commandes.values.single.statut, StatutCommande.enAttente);
      expect(find.text('ÉTAPES'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('bureau : fiche à gauche, demande et questions à droite', (tester) async {
      await pump(tester, AppRouter.demandeAchatPath(_boutique, 'tv'), taille: const Size(1440, 1100));
      expect(tester.takeException(), isNull);
      expect(find.text("Demande d'achat à crédit"), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'Disponibilité'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Awa Ndiaye');
      await tester.enterText(find.byType(TextField).at(1), '699000111');
      await toucher(tester, find.byType(CheckboxListTile));
      await toucher(tester, bouton('Envoyer la demande'));

      expect(marche.commandes.values.single.statut, StatutCommande.enAttente);
      expect(find.text('Mes achats / Ma demande'), findsOneWidget);
    });

    testWidgets('payer une échéance dans l’application : l’argent est protégé', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.achatPath(id));

      expect(find.textContaining('Prochaine échéance : ${formatAmount(40000)}'), findsOneWidget);
      // Mobile : « Payer » reste collé en bas d'écran, avec le montant du moment.
      await toucher(tester, find.widgetWithText(FilledButton, 'Payer ${formatAmount(40000)}'));

      expect(find.text('Recommandé'), findsOneWidget);
      // Montant pré-rempli : l'échéance du moment.
      expect(tester.widget<TextField>(find.byType(TextField).first).controller!.text, '40000');

      // Le numéro fait deviner l'opérateur.
      await voir(tester, find.text('Numéro Mobile Money à débiter'));
      await tester.enterText(find.byType(TextField).at(1), '699000111');
      await toucher(tester, bouton('Payer maintenant'));

      final commande = marche.commandes[id]!;
      expect(commande.enSequestre, 40000);
      expect(marche.appels.where((a) => a.startsWith('payer:')), hasLength(1));
      await voir(tester, find.text('${formatAmount(40000)} protégés'), pas: -200);
      expect(find.text('${formatAmount(40000)} protégés'), findsOneWidget);
      expect(find.text('${formatNumber(40000)} payés sur ${formatNumber(240000)}'), findsOneWidget);
    });

    testWidgets('détail d’un achat (bureau) : plan en tableau, action à droite', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.achatPath(id), taille: const Size(1440, 1200));

      expect(tester.takeException(), isNull);
      expect(find.text('Prix total'), findsOneWidget);
      expect(find.text('N°'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('À venir'), findsWidgets);

      await toucher(tester, bouton('Payer ${formatAmount(40000)}'));
      expect(find.text('Recommandé'), findsOneWidget);
    });

    testWidgets('payer hors application exige une preuve', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.payerAchatPath(id));

      await toucher(tester, find.text('Directement à la boutique'));
      await toucher(tester, bouton('Envoyer la preuve'));

      expect(find.text('Une preuve est obligatoire pour déclarer un paiement.'), findsOneWidget);
      expect(marche.commandes[id]!.paiements, isEmpty);
    });

    testWidgets('montant au-delà du reste : refusé avant tout appel', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.payerAchatPath(id));

      await tester.enterText(find.byType(TextField).first, '999999');
      await voir(tester, find.text('Numéro Mobile Money à débiter'));
      await tester.enterText(find.byType(TextField).at(1), '699000111');
      await toucher(tester, bouton('Payer maintenant'));

      expect(find.text('Au plus ${formatAmount(240000)}.'), findsOneWidget);
      expect(marche.appels.where((a) => a.startsWith('payer:')), isEmpty);
    });

    testWidgets('tout payé : confirmer la réception verse le séquestre à la boutique', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await marche.payerDansApplication(
        commandeId: id,
        montant: 240000,
        operateur: NumeroCameroun.lire('699000111')!.operateurProbable!,
        telephone: NumeroCameroun.lire('699000111')!,
        cleIdempotence: 'k1',
      );
      await pump(tester, AppRouter.achatPath(id));

      expect(find.text('Tout est payé'), findsOneWidget);
      await toucher(tester, bouton('J’ai reçu mon produit'));
      await toucher(tester, dansDialogue('J’ai reçu mon produit'));

      final commande = marche.commandes[id]!;
      expect(commande.statut, StatutCommande.livree);
      expect(commande.paiements.single.statut, StatutPaiementCommande.verse);
      await voir(tester, find.text('Produit reçu'), pas: -200);
      expect(find.text('Produit reçu'), findsOneWidget);
    });

    testWidgets('mes achats : le reste à payer en tête, les achats par état', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.achatsPath);

      expect(find.text('Reste à payer'), findsOneWidget);
      expect(find.text(formatAmount(240000)), findsOneWidget);
      expect(find.text('À payer'), findsOneWidget);
      expect(find.text('Téléviseur 43 pouces'), findsOneWidget);
    });

    testWidgets('mes achats (bureau) : trois chiffres, tableau filtrable, relevé PDF', (tester) async {
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Awa Ndiaye',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.achatsPath, taille: const Size(1440, 1000));

      expect(tester.takeException(), isNull);
      expect(find.text('Partout · achats à crédit'), findsOneWidget);
      expect(find.text('Sur 1 achat'), findsOneWidget);
      expect(find.text('ARTICLE'), findsOneWidget);
      expect(find.text('Exporter PDF'), findsOneWidget);
      expect(find.textContaining('Payer '), findsOneWidget);

      await tester.tap(find.text('En attente · 0'));
      await tester.pumpAndSettle();
      expect(find.text('Téléviseur 43 pouces'), findsNothing);

      await tester.tap(find.text('À payer · 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Téléviseur 43 pouces'));
      await tester.pumpAndSettle();
      // Le détail de l'achat s'ouvre, titré par le produit, avec son plan.
      expect(find.text('Plan de paiement'), findsOneWidget);
    });

    testWidgets('petit écran, texte agrandi : la demande d’achat reste lisible', (tester) async {
      await pump(tester, AppRouter.demandeAchatPath(_boutique, 'tv'), taille: const Size(320, 568));
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();

      expect(find.text('Demander'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await toucher(tester, find.text('Demander'));
      await toucher(tester, bouton('Suivant'));
      expect(find.byType(TextField), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('boutique', () {
    setUp(() {
      boutiques.boutiques[_boutique] = Boutique(
        id: _boutique,
        nom: 'Électro Akwa',
        categorie: CategorieBoutique.electromenager,
        ville: 'Douala',
        telephoneContact: NumeroCameroun.lire('677123456')!,
      );
      groupes.ajouterAdhesion(
        _client,
        const Adhesion(
          groupeId: _boutique,
          membreId: 'm1',
          nomGroupe: 'Électro Akwa',
          type: TypeGroupe.commerce,
          roles: {RoleMembre.proprietaire, RoleMembre.tresorier},
        ),
      );
    });

    Future<String> demandeDe(String nom) async {
      final id = 'c-$nom';
      marche.commandes[id] = Commande(
        id: id,
        boutiqueId: _boutique,
        produitId: 'tv',
        clientId: 'uid-$nom',
        nomClient: nom,
        telephoneClient: '699000111',
        nomBoutique: 'Électro Akwa',
        telephoneBoutique: '677123456',
        nomProduit: 'Téléviseur 43 pouces',
        total: 240000,
        echeances: 6,
        periodicite: PeriodiciteAchat.mensuelle,
        statut: StatutCommande.enAttente,
        message: 'Je passe le samedi.',
        creeLe: DateTime.now(),
      );
      return id;
    }

    testWidgets('une demande à traiter : accepter démarre le plan', (tester) async {
      final id = await demandeDe('Paul');
      await pump(tester, AppRouter.commandesBoutiquePath);

      expect(find.text('À traiter (1)'), findsOneWidget);
      expect(find.text('Nouvelle demande : acceptez ou refusez'), findsOneWidget);
      await toucher(tester, find.text('Paul'));

      expect(find.text('Je passe le samedi.'), findsOneWidget);
      await toucher(tester, bouton('Accepter'));
      await toucher(tester, dansDialogue('Accepter'));

      expect(marche.commandes[id]!.statut, StatutCommande.enCours);
      await voir(tester, find.text('Plan de paiement'));
      expect(find.text('Plan de paiement'), findsOneWidget);
    });

    testWidgets('bureau : du panneau à la fiche complète, le panneau se ferme ; fiche en cartes alignées', (tester) async {
      final id = await demandeDe('Paul');
      await marche.repondreDemande(id, accepter: true);
      await pump(tester, AppRouter.commandesBoutiquePath, taille: const Size(1440, 1000));

      await tester.tap(find.text('Paul').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Fermer'), findsOneWidget);

      await tester.tap(bouton('Ouvrir la commande'));
      await tester.pumpAndSettle();

      // Plus de panneau ni de voile par-dessus la fiche.
      expect(find.byTooltip('Fermer'), findsNothing);
      expect(find.text('Ouvrir la commande'), findsNothing);
      // Récapitulatif face à l'action du moment, titres à la même hauteur ;
      // puis le plan face aux paiements.
      expect(find.text('Téléviseur 43 pouces'), findsWidgets);
      expect(tester.getTopLeft(find.text('Récapitulatif')).dy, tester.getTopLeft(find.textContaining('Prochaine échéance')).dy);
      final plan = tester.getTopLeft(find.text('Plan de paiement'));
      expect(tester.getTopLeft(find.text('Client')).dy, lessThan(plan.dy));
      expect(find.text('Je passe le samedi.'), findsOneWidget);
    });

    testWidgets('refuser exige un motif, transmis au client', (tester) async {
      final id = await demandeDe('Paul');
      await pump(tester, AppRouter.commandeBoutiquePath(id));

      await toucher(tester, bouton('Refuser'));
      await toucher(tester, dansDialogue('Refuser'));
      expect(find.text('Indiquez un motif.'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, 'Rupture de stock');
      await toucher(tester, dansDialogue('Refuser'));

      expect(marche.commandes[id]!.statut, StatutCommande.refusee);
      expect(marche.commandes[id]!.motif, 'Rupture de stock');
    });

    testWidgets('un paiement déclaré se confirme d’un geste', (tester) async {
      final id = await demandeDe('Paul');
      await marche.repondreDemande(id, accepter: true);
      await marche.declarerPaiement(
        commandeId: id,
        montant: 40000,
        datePaiement: DateTime.now(),
        preuve: Uint8List(1),
      );
      await pump(tester, AppRouter.commandeBoutiquePath(id));

      await voir(tester, find.text('À vérifier'));
      expect(find.text('À vérifier'), findsOneWidget);
      await toucher(tester, find.widgetWithText(FilledButton, 'Confirmer'));

      expect(marche.commandes[id]!.paye, 40000);
      expect(find.text('Confirmé'), findsOneWidget);
    });

    testWidgets('ajouter un produit : l’échéance se calcule sous les yeux', (tester) async {
      await pump(tester, AppRouter.nouveauProduitPath);

      await tester.enterText(find.byType(TextField).at(0), 'Climatiseur 1,5 CV');
      await tester.enterText(find.byType(TextField).at(2), '300000');
      await tester.pumpAndSettle();
      expect(find.text('6 mois × ${formatAmount(50000)}'), findsOneWidget);

      await toucher(tester, find.byTooltip('Plus'));
      await toucher(tester, find.byTooltip('Plus'));
      expect(find.text('8 mois × ${formatAmount(37500)}'), findsOneWidget);

      await toucher(tester, bouton('Ajouter le produit'));
      final produit = marche.produitsParId.values.singleWhere((p) => p.nom == 'Climatiseur 1,5 CV');
      expect(produit.prix, 300000);
      expect(produit.echeances, 8);
      expect(produit.boutiqueId, _boutique);
    });

    Future<String> preparerPireCas() async {
      const nomLong = 'Établissements Ngo et Fils — Électroménager, Téléphonie et Accessoires de Bonapriso';
      marche.produitsParId['tv'] = const Produit(
        id: 'tv',
        boutiqueId: _boutique,
        nom: 'Réfrigérateur américain double porte avec distributeur de glaçons 650 litres',
        prix: 48500000,
        echeances: 52,
        periodicite: PeriodiciteAchat.hebdomadaire,
      );
      marche.boutiquesMarche
        ..clear()
        ..add(const BoutiqueMarche(
          id: _boutique,
          nom: nomLong,
          categorie: CategorieBoutique.electromenager,
          ville: 'Bamenda',
          telephone: '677123456',
          nombreProduits: 1,
          prixMin: 48500000,
        ));
      final id = await marche.demanderAchat(
        produitId: 'tv',
        nomComplet: 'Marie-Chantal Ngo Mbappé Épse Tchuente et Associés',
        telephone: NumeroCameroun.lire('699000111')!,
        accepterConditions: true,
      );
      await marche.repondreDemande(id, accepter: true);
      await marche.payerDansApplication(
        commandeId: id,
        montant: 932693,
        operateur: NumeroCameroun.lire('699000111')!.operateurProbable!,
        telephone: NumeroCameroun.lire('699000111')!,
        cleIdempotence: 'k1',
      );
      // Le client et la boutique sont ici le même compte : la commande
      // apparaît des deux côtés.
      return id;
    }

    // Pire cas : petit écran, texte agrandi, noms longs, gros montants.
    // Un test par écran, pour qu'un débordement nomme l'écran fautif.
    final ecransPireCas = <String, String Function(String commandeId)>{
      'marché': (_) => AppRouter.marchePath,
      'vitrine': (_) => AppRouter.boutiqueMarchePath(_boutique),
      'demande': (_) => AppRouter.demandeAchatPath(_boutique, 'tv'),
      'mes achats': (_) => AppRouter.achatsPath,
      'achat': AppRouter.achatPath,
      'payer': AppRouter.payerAchatPath,
      'produits': (_) => AppRouter.produitsBoutiquePath,
      'fiche produit': (_) => AppRouter.produitPath('tv'),
      'commandes': (_) => AppRouter.commandesBoutiquePath,
      'commande': AppRouter.commandeBoutiquePath,
      'statistiques': (_) => AppRouter.statistiquesBoutiquePath,
    };
    for (final MapEntry(key: nom, value: chemin) in ecransPireCas.entries) {
      testWidgets('pire cas ($nom) : petit écran, texte agrandi, noms longs, gros montants — rien ne déborde', (tester) async {
        final id = await preparerPireCas();
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pump(tester, chemin(id), taille: const Size(320, 568));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('statistiques : chiffre du mois, graphique et tableau des valeurs', (tester) async {
      final id = await demandeDe('Paul');
      await marche.repondreDemande(id, accepter: true);
      await marche.payerDansApplication(
        commandeId: id,
        montant: 40000,
        operateur: NumeroCameroun.lire('699000111')!.operateurProbable!,
        telephone: NumeroCameroun.lire('699000111')!,
        cleIdempotence: 'k1',
      );
      await pump(tester, AppRouter.statistiquesBoutiquePath);

      expect(find.text('Encaissé ce mois-ci'), findsOneWidget);
      expect(find.text(formatAmount(40000)), findsWidgets);
      expect(find.text('Encaissements sur 6 mois'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Mois'), 200);
      expect(find.text(formatNumber(40000)), findsWidgets, reason: 'la valeur du mois figure dans le tableau');
      expect(tester.takeException(), isNull);
    });
  });
}
