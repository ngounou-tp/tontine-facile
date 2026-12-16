// Doubles en mémoire partagés par les tests : repositories, service
// d'authentification et préférences de session.
import 'dart:async';
import 'dart:typed_data';

import 'package:tontinefacile/core/errors/app_exception.dart';
import 'package:tontinefacile/data/repositories/boutique_repository.dart';
import 'package:tontinefacile/data/repositories/caisse_tontine_repository.dart';
import 'package:tontinefacile/data/repositories/groupes_repository.dart';
import 'package:tontinefacile/data/repositories/marche_repository.dart';
import 'package:tontinefacile/data/repositories/notifications_repository.dart';
import 'package:tontinefacile/data/repositories/tontine_repository.dart';
import 'package:tontinefacile/data/services/auth_service.dart';
import 'package:tontinefacile/data/services/preferences_session.dart';
import 'package:tontinefacile/domain/entities/adhesion.dart';
import 'package:tontinefacile/domain/entities/app_user.dart';
import 'package:tontinefacile/domain/entities/boutique.dart';
import 'package:tontinefacile/domain/entities/caisse_tontine.dart';
import 'package:tontinefacile/domain/entities/changement.dart';
import 'package:tontinefacile/domain/entities/cotisation.dart';
import 'package:tontinefacile/domain/entities/declaration.dart';
import 'package:tontinefacile/domain/entities/invitation.dart';
import 'package:tontinefacile/domain/entities/marche.dart';
import 'package:tontinefacile/domain/entities/membre.dart';
import 'package:tontinefacile/domain/entities/nom.dart';
import 'package:tontinefacile/domain/entities/notification_app.dart';
import 'package:tontinefacile/domain/entities/preuve.dart';
import 'package:tontinefacile/domain/entities/tontine.dart';
import 'package:tontinefacile/domain/entities/tour.dart';
import 'package:tontinefacile/domain/enums/operateur_mobile_money.dart';
import 'package:tontinefacile/domain/enums/role_membre.dart';
import 'package:tontinefacile/domain/enums/statut_cotisation.dart';
import 'package:tontinefacile/domain/enums/origine_cotisation.dart';
import 'package:tontinefacile/domain/enums/statut_declaration.dart';
import 'package:tontinefacile/domain/enums/type_groupe.dart';
import 'package:tontinefacile/domain/value_objects/numero_cameroun.dart';

class FakeTontineRepository implements TontineRepository {
  final Map<String, Tontine> saved = {};
  final Map<String, Membre> membres = {};
  final Map<String, Nom> noms = {};
  final Map<String, Tour> tours = {};
  final Map<String, Cotisation> cotisations = {};
  final Map<String, Declaration> declarations = {};
  final Map<String, Preuve> preuves = {};
  final Map<String, Changement> changements = {};
  final Map<String, String> codesInvitation = {};
  var _nextId = 0;

  String _id(String prefixe) => '$prefixe-${_nextId++}';

  List<Tour> get _toursOrdonnes =>
      tours.values.toList()..sort((a, b) => a.position.compareTo(b.position));

  @override
  Future<Tontine?> getTontine(String groupeId) async => saved[groupeId];
  @override
  Stream<Tontine?> watchTontine(String groupeId) => Stream.value(saved[groupeId]);
  @override
  Future<void> saveTontine(Tontine tontine) async => saved[tontine.id] = tontine;

  @override
  Future<List<Membre>> getMembres(String groupeId) async => membres.values.toList();
  @override
  Stream<List<Membre>> watchMembres(String groupeId) => Stream.value(membres.values.toList());
  @override
  Future<void> saveMembre(String groupeId, Membre membre) async => membres[membre.id] = membre;

  @override
  Future<Invitation> inviterMembre(
    String groupeId, {
    required String nomComplet,
    String? email,
    String? whatsapp,
  }) async {
    final code = 'CODE${_nextId.toString().padLeft(2, '0')}';
    final membre = Membre(
      id: _id('membre'),
      nomComplet: nomComplet,
      email: email,
      whatsapp: whatsapp,
      codeInvitation: code,
    );
    membres[membre.id] = membre;
    codesInvitation[code] = membre.id;
    return Invitation(
      code: code,
      tontineId: groupeId,
      membreId: membre.id,
      nomTontine: saved[groupeId]?.nom ?? '',
      nombreMembres: membres.length,
    );
  }

  @override
  String nouvelIdNom(String groupeId) => _id('nom');
  @override
  Future<List<Nom>> getNoms(String groupeId) async => noms.values.toList();
  @override
  Stream<List<Nom>> watchNoms(String groupeId) => Stream.value(noms.values.toList());
  @override
  Future<void> saveNom(String groupeId, Nom nom) async => noms[nom.id] = nom;

  @override
  String nouvelIdTour(String groupeId) => _id('tour');
  @override
  Future<List<Tour>> getTours(String groupeId) async => _toursOrdonnes;
  @override
  Stream<List<Tour>> watchTours(String groupeId) => Stream.value(_toursOrdonnes);
  @override
  Future<void> saveTour(String groupeId, Tour tour) async => tours[tour.id] = tour;
  @override
  Future<void> saveTours(String groupeId, List<Tour> liste) async {
    for (final tour in liste) {
      tours[tour.id] = tour;
    }
  }

  @override
  Future<void> reorganiserTours(
    String groupeId, {
    required List<Tour> tours,
    required List<Changement> changements,
    required String motif,
  }) async {
    for (final tour in tours) {
      this.tours[tour.id] = tour;
    }
    for (final changement in changements) {
      this.changements[changement.id] = changement;
    }
  }

  @override
  String nouvelIdCotisation(String groupeId) => _id('cotisation');
  @override
  Future<List<Cotisation>> getCotisations(String groupeId) async => cotisations.values.toList();
  @override
  Stream<List<Cotisation>> watchCotisations(String groupeId) =>
      Stream.value(cotisations.values.toList());
  @override
  Future<void> saveCotisation(String groupeId, Cotisation cotisation) async =>
      cotisations[cotisation.id] = cotisation;

  @override
  String nouvelIdDeclaration(String groupeId) => _id('declaration');
  @override
  Future<List<Declaration>> getDeclarations(String groupeId) async => declarations.values.toList();
  @override
  Stream<List<Declaration>> watchDeclarations(String groupeId) =>
      Stream.value(declarations.values.toList());
  @override
  Future<void> deposerDeclaration(String groupeId, Declaration declaration) async =>
      declarations[declaration.id] = declaration;

  /// Même effet que la fonction SQL `validate_declaration`.
  @override
  Future<String> validerDeclaration(
    String groupeId, {
    required String declarationId,
    required int montantDu,
    required int penalite,
  }) async {
    final declaration = declarations[declarationId]!;
    if (declaration.statut != StatutDeclaration.enAttente) {
      throw const DonneesInvalidesException('declaration_not_pending');
    }
    final cotisation = Cotisation(
      id: _id('cotisation'),
      tourId: declaration.tourId,
      nomId: declaration.nomId,
      membreId: declaration.membreId,
      montantDu: montantDu,
      montantVerse: declaration.montantDeclare,
      datePaiement: declaration.datePaiement,
      origine: OrigineCotisation.membre,
      statut: StatutCotisation.validee,
      auteurUid: 'serveur',
      penalite: penalite,
      preuveId: declaration.preuveId,
    );
    cotisations[cotisation.id] = cotisation;
    declarations[declarationId] = _avecStatut(declaration, StatutDeclaration.validee);
    return cotisation.id;
  }

  @override
  Future<void> contesterDeclaration(
    String groupeId, {
    required String declarationId,
    required String motif,
  }) async {
    declarations[declarationId] =
        _avecStatut(declarations[declarationId]!, StatutDeclaration.contestee, motif: motif);
  }

  Declaration _avecStatut(Declaration d, StatutDeclaration statut, {String? motif}) => Declaration(
        id: d.id,
        tourId: d.tourId,
        nomId: d.nomId,
        membreId: d.membreId,
        montantDeclare: d.montantDeclare,
        datePaiement: d.datePaiement,
        preuveId: d.preuveId,
        statut: statut,
        motifContestation: motif ?? d.motifContestation,
        createdAt: d.createdAt,
        updatedAt: DateTime.now(),
      );

  @override
  String nouvelIdPreuve(String groupeId) => _id('preuve');
  @override
  Future<void> savePreuve(String groupeId, Preuve preuve) async => preuves[preuve.id] = preuve;
  @override
  Future<Preuve?> getPreuve(String groupeId, String preuveId) async => preuves[preuveId];

  @override
  Future<List<Changement>> getChangements(String groupeId) async => changements.values.toList();
  @override
  Stream<List<Changement>> watchChangements(String groupeId) =>
      Stream.value(changements.values.toList());
}

/// Service d'authentification en mémoire. [confirmationRequise] simule un
/// projet où l'email doit être confirmé avant toute session.
class FakeAuthService implements AuthService {
  FakeAuthService({AppUser? utilisateur, this.confirmationRequise = false})
      : _currentUser = utilisateur {
    _controleur.add(utilisateur);
  }

  AppUser? _currentUser;
  bool confirmationRequise;
  final comptes = <String, String>{};
  final confirmationsRenvoyees = <String>[];
  final _controleur = StreamController<AppUser?>.broadcast();
  var _prochainUid = 0;

  void connecterDirectement(AppUser? utilisateur) {
    _currentUser = utilisateur;
    _controleur.add(utilisateur);
  }

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _controleur.stream;
  }

  @override
  Future<ResultatInscription> signUp({required String email, required String password}) async {
    if (comptes.containsKey(email)) throw const EmailAlreadyInUseException();
    if (password.length < 6) throw const WeakPasswordException();
    comptes[email] = password;
    final utilisateur = AppUser(uid: 'uid-${_prochainUid++}', email: email, emailVerified: !confirmationRequise);
    if (!confirmationRequise) connecterDirectement(utilisateur);
    return (utilisateur: utilisateur, connecte: !confirmationRequise);
  }

  @override
  Future<AppUser> signIn({required String email, required String password}) async {
    if (comptes[email] != password) throw const InvalidCredentialsException();
    final utilisateur = AppUser(uid: 'uid-$email', email: email, emailVerified: true);
    connecterDirectement(utilisateur);
    return utilisateur;
  }

  @override
  Future<AppUser?> signInWithGoogle() async => null;

  @override
  Future<bool> googleDisponible() async => true;
  @override
  Future<AppUser?> signInWithApple() async => null;

  @override
  Future<void> signOut() async => connecterDirectement(null);

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> resendConfirmation(String email) async => confirmationsRenvoyees.add(email);

  final _recuperations = StreamController<void>.broadcast();
  String? dernierMotDePasse;

  void ouvrirLienReinitialisation() => _recuperations.add(null);

  @override
  Stream<void> get passwordRecovery => _recuperations.stream;

  @override
  Future<void> updatePassword(String password) async => dernierMotDePasse = password;

  @override
  Future<AppUser?> reloadUser() async => _currentUser;
}

/// Groupes en mémoire : reproduit les règles des fonctions SQL utiles aux
/// tests (code introuvable, déjà utilisé, déjà membre).
class FakeGroupesRepository implements GroupesRepository {
  FakeGroupesRepository({this.tontines, this.boutiques, this.auth});

  /// Si fourni, les tontines créées y sont aussi enregistrées.
  final FakeTontineRepository? tontines;

  /// Si fourni, les boutiques ouvertes y sont aussi enregistrées.
  final FakeBoutiqueRepository? boutiques;

  /// Si fourni, le compte courant est celui de ce service (comme côté
  /// serveur, où `auth.uid()` vient de la session).
  final AuthService? auth;
  final adhesionsParUid = <String, List<Adhesion>>{};
  final invitations = <String, ({String groupeId, String membreId, String nomGroupe})>{};
  final codesUtilises = <String>{};
  final _changements = StreamController<String>.broadcast();
  var _prochainId = 0;
  String? _uid;
  String? get uidCourant => auth?.currentUser?.uid ?? _uid;
  set uidCourant(String? uid) => _uid = uid;

  void ajouterAdhesion(String uid, Adhesion adhesion) {
    adhesionsParUid.putIfAbsent(uid, () => []).add(adhesion);
    _changements.add(uid);
  }

  @override
  Stream<List<Adhesion>> watchAdhesions(String uid) async* {
    yield List.of(adhesionsParUid[uid] ?? const []);
    yield* _changements.stream.where((u) => u == uid).map((_) => List.of(adhesionsParUid[uid]!));
  }

  @override
  Future<String> creerTontine({required Tontine tontine, required String nomCompletAdmin}) async {
    final uid = uidCourant;
    if (uid == null) throw const SignInRequiredException();
    final groupeId = 'groupe-${_prochainId++}';
    final membreId = 'membre-admin-$groupeId';
    tontines?.saved[groupeId] = Tontine(
      id: groupeId,
      nom: tontine.nom,
      adminUid: uid,
      montantParNom: tontine.montantParNom,
      nombreDeNoms: tontine.nombreDeNoms,
      datePremiereEcheance: tontine.datePremiereEcheance,
      periodicite: tontine.periodicite,
      reglePenalite: tontine.reglePenalite,
      delaiGraceJours: tontine.delaiGraceJours,
      valeurPenalite: tontine.valeurPenalite,
      modeParts: tontine.modeParts,
    );
    ajouterAdhesion(
      uid,
      Adhesion(
        groupeId: groupeId,
        membreId: membreId,
        nomGroupe: tontine.nom,
        type: TypeGroupe.tontine,
        roles: const {RoleMembre.proprietaire, RoleMembre.tresorier},
      ),
    );
    return groupeId;
  }

  @override
  Future<String> creerBoutique({required Boutique boutique, required String nomCompletProprietaire}) async {
    final uid = uidCourant;
    if (uid == null) throw const SignInRequiredException();
    final groupeId = 'groupe-${_prochainId++}';
    boutiques?.boutiques[groupeId] = Boutique(
      id: groupeId,
      nom: boutique.nom,
      categorie: boutique.categorie,
      autresCategories: boutique.autresCategories,
      ville: boutique.ville,
      quartier: boutique.quartier,
      telephoneContact: boutique.telephoneContact,
      description: boutique.description,
      versement: boutique.versement,
    );
    boutiques?.proprietaires[groupeId] = uid;
    boutiques?.notifier(groupeId);
    ajouterAdhesion(
      uid,
      Adhesion(
        groupeId: groupeId,
        membreId: 'membre-proprietaire-$groupeId',
        nomGroupe: boutique.nom,
        type: TypeGroupe.commerce,
        roles: const {RoleMembre.proprietaire, RoleMembre.tresorier},
      ),
    );
    return groupeId;
  }

  @override
  Future<ApercuInvitation?> apercuInvitation(String code) async {
    final invitation = invitations[code];
    if (invitation == null) return null;
    return (nomGroupe: invitation.nomGroupe, nombreMembres: 3, dejaUtilisee: codesUtilises.contains(code));
  }

  var compteSupprime = false;
  bool refuserSuppression = false;

  /// Obstacles renvoyés par [obstaclesSuppressionCompte].
  List<String> obstaclesSuppression = const [];

  @override
  Future<List<String>> obstaclesSuppressionCompte() async => obstaclesSuppression;

  @override
  Future<void> supprimerMonCompte() async {
    if (refuserSuppression) throw const TransfertProprieteRequisException();
    compteSupprime = true;
    adhesionsParUid.remove(uidCourant);
  }

  @override
  Future<({String groupeId, String membreId})> rejoindre(String code) async {
    final uid = uidCourant;
    if (uid == null) throw const SignInRequiredException();
    final invitation = invitations[code];
    if (invitation == null) throw const InvitationIntrouvableException();
    if (codesUtilises.contains(code)) throw const InvitationDejaUtiliseeException();
    if ((adhesionsParUid[uid] ?? const []).any((a) => a.groupeId == invitation.groupeId)) {
      throw const DejaMembreException();
    }
    codesUtilises.add(code);
    ajouterAdhesion(
      uid,
      Adhesion(
        groupeId: invitation.groupeId,
        membreId: invitation.membreId,
        nomGroupe: invitation.nomGroupe,
        type: TypeGroupe.tontine,
        roles: const {RoleMembre.membre},
      ),
    );
    return (groupeId: invitation.groupeId, membreId: invitation.membreId);
  }
}

/// Boutiques en mémoire. [proprietaires] reproduit la règle SQL de
/// `set_shop_payout` : seul le propriétaire change le compte de versement.
class FakeBoutiqueRepository implements BoutiqueRepository {
  FakeBoutiqueRepository({this.auth});

  /// Si fourni, le compte courant est celui de ce service.
  final AuthService? auth;
  final boutiques = <String, Boutique>{};

  /// Uid du propriétaire de chaque boutique ; absent = aucun contrôle.
  final proprietaires = <String, String>{};
  final _changements = StreamController<String>.broadcast();

  void notifier(String groupeId) => _changements.add(groupeId);

  @override
  Future<Boutique?> getBoutique(String groupeId) async => boutiques[groupeId];

  @override
  Stream<Boutique?> watchBoutique(String groupeId) async* {
    yield boutiques[groupeId];
    yield* _changements.stream.where((id) => id == groupeId).map((_) => boutiques[groupeId]);
  }

  @override
  Future<void> definirVersement(String groupeId, CompteVersement compte) async {
    final proprietaire = proprietaires[groupeId];
    if (proprietaire != null && proprietaire != auth?.currentUser?.uid) {
      throw const ActionNonAutoriseeException();
    }
    final boutique = boutiques[groupeId];
    if (boutique == null) throw const DonneesInvalidesException('not_a_shop');
    boutiques[groupeId] = Boutique(
      id: boutique.id,
      nom: boutique.nom,
      categorie: boutique.categorie,
      autresCategories: boutique.autresCategories,
      ville: boutique.ville,
      quartier: boutique.quartier,
      telephoneContact: boutique.telephoneContact,
      description: boutique.description,
      versement: compte,
    );
    notifier(groupeId);
  }
}

class FakePreferencesSession implements PreferencesSession {
  final _groupes = <String, String>{};
  final _changements = StreamController<String>.broadcast();
  String? _code;

  @override
  String? groupeCourant(String uid) => _groupes[uid];

  @override
  Future<void> choisirGroupe(String uid, String groupeId) async {
    _groupes[uid] = groupeId;
    _changements.add(uid);
  }

  @override
  Stream<String> get changementsGroupe => _changements.stream;

  @override
  String? get codeInvitationEnAttente => _code;

  @override
  Future<void> setCodeInvitationEnAttente(String? code) async => _code = code;
}

/// Marché en mémoire : catalogue, commandes et paiements, avec les
/// principales règles du serveur (états, montants, une commande ouverte
/// par produit). Le séquestre est simulé : un paiement « dans
/// l'application » passe directement à `sequestre`, sauf si
/// [paiementsEnAttente] (le fournisseur n'a pas encore tranché).
class FakeMarcheRepository implements MarcheRepository {
  FakeMarcheRepository({this.auth});

  final AuthService? auth;
  final boutiquesMarche = <BoutiqueMarche>[];
  final produitsParId = <String, Produit>{};
  final commandes = <String, Commande>{};
  final publiees = <String>{};
  final appels = <String>[];
  var paiementsEnAttente = false;
  var _sequence = 0;
  var _recu = 0;
  final _changements = StreamController<void>.broadcast();

  String _id(String prefixe) => '$prefixe-${++_sequence}';

  String get _uid => auth?.currentUser?.uid ?? 'client';

  void _notifier() => _changements.add(null);

  Stream<T> _suivre<T>(T Function() lire) async* {
    yield lire();
    yield* _changements.stream.map((_) => lire());
  }

  Commande _commande(String id) {
    final commande = commandes[id];
    if (commande == null) throw const DonneesInvalidesException('order_not_found');
    return commande;
  }

  Commande _parJeton(String jeton) {
    final commande = commandes.values.where((c) => c.jetonLien == jeton).firstOrNull;
    if (commande == null) throw const DonneesInvalidesException('order_not_found');
    return commande;
  }

  void _maj(Commande base, {StatutCommande? statut, String? motif, DateTime? premiere, DateTime? remise, List<PaiementCommande>? paiements}) {
    final maintenant = DateTime.now();
    commandes[base.id] = base.copier(
      statut: statut,
      motif: motif ?? base.motif,
      premiereEcheance: premiere ?? base.premiereEcheance,
      remiseSignaleeLe: remise ?? base.remiseSignaleeLe,
      decideeLe: statut != null && base.statut == StatutCommande.enAttente ? maintenant : base.decideeLe,
      cloturee: statut != null && !statut.ouverte ? maintenant : base.cloturee,
      paiements: paiements,
    );
    _notifier();
  }

  void _remplacer(Commande commande) {
    commandes[commande.id] = commande;
    _notifier();
  }

  void _ajouterPaiement(Commande commande, PaiementCommande paiement) {
    final paiements = [paiement, ...commande.paiements];
    final apres = commande.avecPaiements(paiements);
    _maj(commande, paiements: paiements, statut: apres.reste == 0 ? StatutCommande.soldee : null);
  }

  Commande _nouvelle({
    required Produit produit,
    required String? clientId,
    required String nomClient,
    required String telephone,
    required OrigineCommande origine,
    String? message,
    DateTime? accepteesLe,
  }) {
    final boutique = boutiquesMarche.where((b) => b.id == produit.boutiqueId).firstOrNull;
    final id = _id('commande');
    final commande = Commande(
      id: id,
      boutiqueId: produit.boutiqueId,
      produitId: produit.id,
      clientId: clientId,
      nomClient: nomClient.trim(),
      telephoneClient: telephone,
      nomBoutique: boutique?.nom ?? 'Boutique',
      telephoneBoutique: boutique?.telephone ?? '690000000',
      nomProduit: produit.nom,
      total: produit.prix,
      echeances: produit.echeances,
      periodicite: produit.periodicite,
      statut: StatutCommande.enAttente,
      message: message,
      creeLe: DateTime.now(),
      conditions: produit.conditions,
      conditionsAccepteesLe: accepteesLe,
      origine: origine,
    );
    commandes[id] = commande;
    _notifier();
    return commande;
  }

  DateTime get _aujourdhui {
    final maintenant = DateTime.now();
    return DateTime(maintenant.year, maintenant.month, maintenant.day);
  }

  ResultatPaiement _payer(Commande commande, int montant, OperateurMobileMoney operateur, String cle) {
    if (commande.statut != StatutCommande.enCours) throw const DonneesInvalidesException('order_not_active');
    if (montant <= 0 || montant > commande.payable) throw const DonneesInvalidesException('amount_exceeds_remaining');
    final maintenant = DateTime.now();
    if (paiementsEnAttente) {
      _remplacer(commande.copier(intentions: [
        IntentionPaiement(id: _id('intention'), montant: montant, statut: StatutIntention.enCours, creeLe: maintenant),
        ...commande.intentions,
      ]));
      return const ResultatPaiement(enAttente: true);
    }
    _ajouterPaiement(
      commande,
      PaiementCommande(
        id: _id('paiement'),
        commandeId: commande.id,
        montant: montant,
        mode: ModePaiement.application,
        statut: StatutPaiementCommande.sequestre,
        datePaiement: maintenant,
        creeLe: maintenant,
        operateur: operateur,
        referenceFournisseur: 'SIM-$cle',
        numeroRecu: ++_recu,
      ),
    );
    return const ResultatPaiement();
  }

  @override
  Future<List<BoutiqueMarche>> boutiques() async => List.of(boutiquesMarche);

  @override
  Future<List<Produit>> produits(String boutiqueId) async =>
      produitsParId.values.where((p) => p.boutiqueId == boutiqueId && p.actif).toList();

  @override
  Future<Uint8List> photoProduit(String chemin) async => Uint8List(0);

  @override
  Future<String> demanderAchat({
    required String produitId,
    required String nomComplet,
    required NumeroCameroun telephone,
    required bool accepterConditions,
    String? message,
  }) async {
    appels.add('demanderAchat');
    if (!accepterConditions) throw const DonneesInvalidesException('terms_required');
    final produit = produitsParId[produitId];
    if (produit == null || !produit.actif) throw const DonneesInvalidesException('product_unavailable');
    if (commandes.values.any((c) => c.produitId == produitId && c.clientId == _uid && c.statut.ouverte)) {
      throw const DonneesInvalidesException('order_already_open');
    }
    return _nouvelle(
      produit: produit,
      clientId: _uid,
      nomClient: nomComplet,
      telephone: telephone.chiffres,
      origine: OrigineCommande.client,
      message: message,
      accepteesLe: DateTime.now(),
    ).id;
  }

  @override
  Stream<List<Commande>> watchMesAchats(String uid) =>
      _suivre(() => commandes.values.where((c) => c.clientId == uid).toList());

  @override
  Future<void> annulerDemande(String commandeId) async {
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enAttente) throw const DonneesInvalidesException('order_not_pending');
    _maj(commande, statut: StatutCommande.annulee);
  }

  @override
  Future<ResultatPaiement> payerDansApplication({
    required String commandeId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) async {
    appels.add('payer:$cleIdempotence');
    return _payer(_commande(commandeId), montant, operateur, cleIdempotence);
  }

  @override
  Future<void> declarerPaiement({
    required String commandeId,
    required int montant,
    required DateTime datePaiement,
    required Uint8List preuve,
  }) async {
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enCours) throw const DonneesInvalidesException('order_not_active');
    if (montant <= 0 || montant > commande.payable) throw const DonneesInvalidesException('amount_exceeds_remaining');
    final id = _id('paiement');
    _maj(
      commande,
      paiements: [
        PaiementCommande(
          id: id,
          commandeId: commandeId,
          montant: montant,
          mode: ModePaiement.horsApplication,
          statut: StatutPaiementCommande.enAttente,
          datePaiement: datePaiement,
          creeLe: DateTime.now(),
          cheminPreuve: '$commandeId/$id.jpg',
        ),
        ...commande.paiements,
      ],
    );
  }

  List<PaiementCommande> _avecStatut(Commande commande, StatutPaiementCommande de, StatutPaiementCommande vers) => [
        for (final p in commande.paiements) p.statut == de ? p.avecStatut(vers) : p,
      ];

  @override
  Future<void> confirmerReception(String commandeId) async {
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.soldee) throw const DonneesInvalidesException('order_not_paid');
    _maj(
      commande,
      statut: StatutCommande.livree,
      paiements: _avecStatut(commande, StatutPaiementCommande.sequestre, StatutPaiementCommande.verse),
    );
  }

  @override
  Future<void> signalerProbleme(String commandeId, String motif) async =>
      _remplacer(_commande(commandeId).copier(statut: StatutCommande.litige, motif: motif, reponseProbleme: null));

  @override
  Future<void> leverProbleme(String commandeId) async {
    final commande = _commande(commandeId);
    _maj(commande, statut: commande.reste == 0 ? StatutCommande.soldee : StatutCommande.enCours);
  }

  @override
  Future<RepartitionAbandon> abandonner(String commandeId, String motif) async {
    appels.add('abandonner');
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enCours) throw const DonneesInvalidesException('order_not_active');
    final parBoutique = commande.clientId != _uid;
    if (parBoutique && !commande.abandonParBoutiquePossible(DateTime.now())) {
      throw const DonneesInvalidesException('abandon_not_allowed');
    }
    final repartition = commande.repartitionAbandon;
    _remplacer(commande.copier(
      statut: StatutCommande.annulee,
      motif: motif,
      cloturee: DateTime.now(),
      retenue: repartition.retenue,
      avoir: repartition.avoir,
      remboursementDu: repartition.remboursementDu,
      abandonneePar: parBoutique ? OrigineCommande.boutique : OrigineCommande.client,
      paiements: _avecStatut(commande, StatutPaiementCommande.sequestre, StatutPaiementCommande.rembourse),
    ));
    return repartition;
  }

  @override
  Future<void> contesterPenalite(String penaliteId, String motif) async {
    final commande = commandes.values.firstWhere((c) => c.penalites.any((p) => p.id == penaliteId));
    _remplacer(commande.copier(penalites: [
      for (final p in commande.penalites)
        p.id == penaliteId
            ? PenaliteCommande(
                id: p.id,
                echeance: p.echeance,
                montant: p.montant,
                statut: StatutPenalite.contestee,
                creeLe: p.creeLe,
                motifContestation: motif,
              )
            : p,
    ]));
  }

  Commande _repondre(Commande commande, String reechelonnementId, bool accepter) {
    final proposition = commande.reechelonnements.where((r) => r.id == reechelonnementId).firstOrNull;
    if (proposition == null || proposition.statut != StatutReechelonnement.propose) {
      throw const DonneesInvalidesException('reschedule_not_pending');
    }
    final reponse = Reechelonnement(
      id: proposition.id,
      echeances: proposition.echeances,
      periodicite: proposition.periodicite,
      premiereEcheance: proposition.premiereEcheance,
      note: proposition.note,
      statut: accepter ? StatutReechelonnement.accepte : StatutReechelonnement.refuse,
      creeLe: proposition.creeLe,
    );
    final liste = [for (final r in commande.reechelonnements) r.id == reechelonnementId ? reponse : r];
    if (!accepter) return commande.copier(reechelonnements: liste);
    return commande.copier(
      reechelonnements: liste,
      echeances: proposition.echeances,
      periodicite: proposition.periodicite,
      premiereEcheance: proposition.premiereEcheance,
      baseEcheancier: commande.paye,
      reechelonneeLe: DateTime.now(),
    );
  }

  @override
  Future<void> repondreReechelonnement(String reechelonnementId, {required bool accepter}) async {
    final commande = commandes.values.firstWhere((c) => c.reechelonnements.any((r) => r.id == reechelonnementId));
    _remplacer(_repondre(commande, reechelonnementId, accepter));
  }

  @override
  Future<Uint8List> preuve(String chemin) async => Uint8List(0);

  // ------------------------------------------------------- lien de paiement

  @override
  Future<CommandeLien> commandeLien(String jeton) async {
    final c = _parJeton(jeton);
    return CommandeLien(
      id: c.id,
      statut: c.statut,
      origine: c.origine,
      nomBoutique: c.nomBoutique,
      telephoneBoutique: c.telephoneBoutique,
      nomProduit: c.nomProduit,
      nomClient: c.nomClient,
      total: c.total,
      echeances: c.echeances,
      periodicite: c.periodicite,
      conditions: c.conditions,
      conditionsAccepteesLe: c.conditionsAccepteesLe,
      premiereEcheance: c.premiereEcheance,
      baseEcheancier: c.baseEcheancier,
      reechelonnee: c.reechelonnee,
      du: c.du,
      paye: c.paye,
      payable: c.payable,
      enCoursFournisseur: c.enCoursFournisseur,
      reechelonnement: c.reechelonnementPropose,
    );
  }

  @override
  Future<void> accepterLien(String jeton) async {
    appels.add('accepterLien');
    final commande = _parJeton(jeton);
    if (commande.statut != StatutCommande.enAttente) throw const DonneesInvalidesException('order_not_pending');
    _remplacer(commande.copier(
      statut: StatutCommande.enCours,
      conditionsAccepteesLe: DateTime.now(),
      decideeLe: DateTime.now(),
      premiereEcheance: _aujourdhui,
    ));
  }

  @override
  Future<ResultatPaiement> payerParLien({
    required String jeton,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) async {
    appels.add('payerParLien:$cleIdempotence');
    return _payer(_parJeton(jeton), montant, operateur, cleIdempotence);
  }

  /// Fournisseur renvoyé par [etatPaiements] (simulé par défaut).
  EtatPaiements etat = const EtatPaiements(fournisseur: FournisseurPaiements.simule);

  @override
  Future<EtatPaiements> etatPaiements() async => etat;

  @override
  Future<void> repondreReechelonnementLien(String jeton, String reechelonnementId, {required bool accepter}) async =>
      _remplacer(_repondre(_parJeton(jeton), reechelonnementId, accepter));

  @override
  Future<String> rattacherCommande(String jeton) async {
    final commande = _parJeton(jeton);
    if (commande.clientId != null && commande.clientId != _uid) throw const ActionNonAutoriseeException();
    _remplacer(commande.copier(clientId: _uid));
    return commande.id;
  }

  // ---------------------------------------------------------------- boutique

  @override
  Stream<List<Produit>> watchProduitsBoutique(String boutiqueId) =>
      _suivre(() => produitsParId.values.where((p) => p.boutiqueId == boutiqueId).toList());

  @override
  Future<void> enregistrerProduit(Produit produit, {Uint8List? photo}) async {
    final id = produit.id.isEmpty ? _id('produit') : produit.id;
    produitsParId[id] = produit.copyWith(
      id: id,
      cheminPhoto: photo == null ? null : '${produit.boutiqueId}/$id.jpg',
    );
    _notifier();
  }

  @override
  Future<void> supprimerProduit(String produitId) async {
    if (commandes.values.any((c) => c.produitId == produitId)) {
      throw const DonneesInvalidesException('product_has_orders');
    }
    produitsParId.remove(produitId);
    _notifier();
  }

  @override
  Stream<List<Commande>> watchCommandesBoutique(String boutiqueId) =>
      _suivre(() => commandes.values.where((c) => c.boutiqueId == boutiqueId).toList());

  @override
  Future<void> repondreDemande(String commandeId, {required bool accepter, String? motif}) async {
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enAttente) throw const DonneesInvalidesException('order_not_pending');
    _maj(
      commande,
      statut: accepter ? StatutCommande.enCours : StatutCommande.refusee,
      motif: motif,
      premiere: accepter ? _aujourdhui : null,
    );
  }

  @override
  Future<String> creerVente({
    required String produitId,
    required String nomClient,
    required NumeroCameroun telephone,
    String? message,
  }) async {
    appels.add('creerVente');
    final produit = produitsParId[produitId];
    if (produit == null || !produit.actif) throw const DonneesInvalidesException('product_unavailable');
    final commande = _nouvelle(
      produit: produit,
      clientId: null,
      nomClient: nomClient,
      telephone: telephone.chiffres,
      origine: OrigineCommande.boutique,
      message: message,
    );
    _remplacer(commande.copier(jetonLien: 'jeton-${commande.id}'));
    return commande.id;
  }

  @override
  Future<String> lienPaiement(String commandeId) async {
    final commande = _commande(commandeId);
    final jeton = commande.jetonLien ?? 'jeton-$commandeId';
    if (commande.jetonLien == null) _remplacer(commande.copier(jetonLien: jeton));
    return jeton;
  }

  @override
  Future<void> annulerVente(String commandeId) async {
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enAttente) throw const DonneesInvalidesException('order_not_pending');
    _maj(commande, statut: StatutCommande.annulee);
  }

  @override
  Future<void> examinerPaiement(String paiementId, {required bool confirmer, String? motif}) async {
    final commande = commandes.values.firstWhere((c) => c.paiements.any((p) => p.id == paiementId));
    final paiements = [
      for (final p in commande.paiements)
        p.id == paiementId
            ? p.avecStatut(
                confirmer ? StatutPaiementCommande.confirme : StatutPaiementCommande.conteste,
                motif: motif,
                numeroRecu: confirmer ? ++_recu : null,
              )
            : p,
    ];
    final apres = commande.avecPaiements(paiements);
    _maj(commande, paiements: paiements, statut: apres.reste == 0 ? StatutCommande.soldee : null);
  }

  @override
  Future<void> enregistrerEspeces(String commandeId, {required int montant, required DateTime date, String? note}) async {
    appels.add('especes:$montant');
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enCours) throw const DonneesInvalidesException('order_not_active');
    if (montant <= 0 || montant > commande.payable) throw const DonneesInvalidesException('amount_exceeds_remaining');
    _ajouterPaiement(
      commande,
      PaiementCommande(
        id: _id('paiement'),
        commandeId: commandeId,
        montant: montant,
        mode: ModePaiement.especes,
        statut: StatutPaiementCommande.confirme,
        datePaiement: date,
        creeLe: DateTime.now(),
        numeroRecu: ++_recu,
        note: note,
      ),
    );
  }

  @override
  Future<void> signalerRemise(String commandeId, {Uint8List? photo}) async {
    final commande = _commande(commandeId);
    _remplacer(commande.copier(
      remiseSignaleeLe: DateTime.now(),
      cheminPhotoRemise: photo == null ? commande.cheminPhotoRemise : '$commandeId/remise.jpg',
    ));
  }

  @override
  Future<void> repondreProbleme(String commandeId, String reponse) async {
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.litige) throw const DonneesInvalidesException('order_not_disputed');
    _remplacer(commande.copier(reponseProbleme: reponse));
  }

  @override
  Future<void> deciderPenalite(String penaliteId, {required bool lever, String? reponse}) async {
    final commande = commandes.values.firstWhere((c) => c.penalites.any((p) => p.id == penaliteId));
    _remplacer(commande.copier(penalites: [
      for (final p in commande.penalites)
        p.id == penaliteId
            ? PenaliteCommande(
                id: p.id,
                echeance: p.echeance,
                montant: p.montant,
                statut: lever ? StatutPenalite.annulee : StatutPenalite.due,
                creeLe: p.creeLe,
                motifContestation: p.motifContestation,
                reponse: reponse,
              )
            : p,
    ]));
  }

  @override
  Future<void> proposerReechelonnement(
    String commandeId, {
    required int echeances,
    required PeriodiciteAchat periodicite,
    required DateTime premiereEcheance,
    String? note,
  }) async {
    appels.add('reechelonner:$echeances');
    final commande = _commande(commandeId);
    if (commande.statut != StatutCommande.enCours) throw const DonneesInvalidesException('order_not_active');
    if (echeances < 1 || montantEcheanceDe(commande.reste, echeances) < echeanceMinimale) {
      throw const DonneesInvalidesException('invalid_plan');
    }
    _remplacer(commande.copier(reechelonnements: [
      Reechelonnement(
        id: _id('reechelonnement'),
        echeances: echeances,
        periodicite: periodicite,
        premiereEcheance: premiereEcheance,
        note: note,
        statut: StatutReechelonnement.propose,
        creeLe: DateTime.now(),
      ),
      for (final r in commande.reechelonnements)
        r.statut == StatutReechelonnement.propose
            ? Reechelonnement(
                id: r.id,
                echeances: r.echeances,
                periodicite: r.periodicite,
                premiereEcheance: r.premiereEcheance,
                note: r.note,
                statut: StatutReechelonnement.retire,
                creeLe: r.creeLe,
              )
            : r,
    ]));
  }

  @override
  Future<void> annulerCommande(String commandeId, String motif) async {
    final commande = _commande(commandeId);
    _maj(
      commande,
      statut: StatutCommande.annulee,
      motif: motif,
      paiements: _avecStatut(commande, StatutPaiementCommande.sequestre, StatutPaiementCommande.rembourse),
    );
  }

  @override
  Future<void> definirVisibilite(String boutiqueId, {required bool publiee}) async {
    publiee ? publiees.add(boutiqueId) : publiees.remove(boutiqueId);
  }

  @override
  Future<bool> estPubliee(String boutiqueId) async => publiees.contains(boutiqueId);

}

/// Boîte de réception en mémoire.
class FakeNotificationsRepository implements NotificationsRepository {
  final notifications = <NotificationApp>[];
  final _changements = StreamController<void>.broadcast();

  void ajouter(NotificationApp notification) {
    notifications.insert(0, notification);
    _changements.add(null);
  }

  @override
  Stream<List<NotificationApp>> watch(String uid) async* {
    yield List.of(notifications);
    yield* _changements.stream.map((_) => List.of(notifications));
  }

  @override
  Future<void> marquerLues([List<String>? ids]) async {
    for (var i = 0; i < notifications.length; i++) {
      final n = notifications[i];
      if (ids == null || ids.contains(n.id)) notifications[i] = n.marqueeLue(DateTime.now());
    }
    _changements.add(null);
  }
}

/// Caisse de la tontine en mémoire : cotisations Mobile Money, cagnottes et
/// versements à deux validations.
class FakeCaisseTontineRepository implements CaisseTontineRepository {
  final versements = <VersementTontine>[];
  final cagnottesParTour = <String, CagnotteTour>{};
  NumeroVersement? numero;
  final appels = <String>[];
  var _sequence = 0;
  final _changements = StreamController<void>.broadcast();

  void _notifier() => _changements.add(null);

  @override
  Future<ResultatPaiement> cotiser({
    required String nomId,
    required String tourId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  }) async {
    appels.add('cotiser:$nomId:$montant');
    if (paiementEnAttente) return const ResultatPaiement(enAttente: true);
    final c = cagnottesParTour[tourId] ?? CagnotteTour(tourId: tourId, collecte: 0, verse: 0, enAttente: 0);
    cagnottesParTour[tourId] = CagnotteTour(tourId: tourId, collecte: c.collecte + montant, verse: c.verse, enAttente: c.enAttente);
    _notifier();
    return const ResultatPaiement();
  }

  /// Le payeur doit valider sur son téléphone : [suivis] donne, appel après
  /// appel, ce que le serveur répond (le dernier se répète).
  var paiementEnAttente = false;
  final suivis = <StatutSuiviPaiement>[StatutSuiviPaiement.reussi];
  var _suivi = 0;

  @override
  Future<StatutSuiviPaiement> suivrePaiement(String cleIdempotence) async {
    appels.add('suivre');
    return suivis[_suivi < suivis.length ? _suivi++ : suivis.length - 1];
  }

  @override
  Future<List<CagnotteTour>> cagnottes(String groupeId) async => cagnottesParTour.values.toList();

  @override
  Stream<List<VersementTontine>> watchVersements(String groupeId) async* {
    yield List.of(versements);
    yield* _changements.stream.map((_) => List.of(versements));
  }

  @override
  Future<NumeroVersement?> monNumero(String groupeId, String uid) async => numero;

  @override
  Future<void> definirMonNumero(String groupeId, NumeroVersement? numero) async {
    this.numero = numero;
    appels.add('numero:${numero?.telephone}');
  }

  @override
  Future<int> preparerVersement(String tourId) async {
    appels.add('preparer:$tourId');
    final c = cagnottesParTour[tourId];
    if (c == null || c.disponible <= 0) throw const DonneesInvalidesException('pot_empty');
    final montant = c.disponible;
    versements.insert(
      0,
      VersementTontine(
        id: 'versement-${++_sequence}',
        tourId: tourId,
        beneficiaireMembreId: 'membre-1',
        montant: montant,
        operateur: OperateurMobileMoney.mtn,
        telephone: '677000000',
        statut: StatutVersementTontine.enAttente,
        demandePar: 'admin',
        creeLe: DateTime.now(),
      ),
    );
    cagnottesParTour[tourId] = CagnotteTour(tourId: tourId, collecte: c.collecte, verse: c.verse, enAttente: c.enAttente + montant);
    _notifier();
    return 1;
  }

  @override
  Future<void> annulerVersement(String versementId) async {
    appels.add('annuler:$versementId');
    versements.removeWhere((v) => v.id == versementId);
    _notifier();
  }

  @override
  Future<void> approuverVersement(String versementId) async {
    appels.add('approuver:$versementId');
    _notifier();
  }
}
