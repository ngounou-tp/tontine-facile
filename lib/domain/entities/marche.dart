import '../enums/categorie_boutique.dart';
import '../enums/operateur_mobile_money.dart';

/// Rythme des échéances d'un achat à crédit.
enum PeriodiciteAchat {
  hebdomadaire('hebdomadaire'),
  mensuelle('mensuelle');

  const PeriodiciteAchat(this.id);

  final String id;

  static PeriodiciteAchat fromId(String id) =>
      values.firstWhere((p) => p.id == id, orElse: () => PeriodiciteAchat.mensuelle);

  /// Date de l'échéance n° [index] (0 = première), à partir de [premiere].
  DateTime echeance(DateTime premiere, int index) => switch (this) {
        PeriodiciteAchat.hebdomadaire => DateTime(premiere.year, premiere.month, premiere.day + 7 * index),
        PeriodiciteAchat.mensuelle => _moisPlus(premiere, index),
      };

  static DateTime _moisPlus(DateTime date, int mois) {
    final cible = DateTime(date.year, date.month + mois);
    final dernierJour = DateTime(cible.year, cible.month + 1, 0).day;
    return DateTime(cible.year, cible.month, date.day > dernierJour ? dernierJour : date.day);
  }
}

/// Ce que devient l'argent déjà payé si l'achat est abandonné.
enum PolitiqueAnnulation {
  /// Tout est rendu au client.
  remboursementIntegral('remboursementIntegral'),

  /// Rendu au client, moins un pourcentage de frais gardé par la boutique.
  remboursementMoinsFrais('remboursementMoinsFrais'),

  /// Rien n'est rendu en argent : un avoir du même montant chez la boutique.
  avoir('avoir');

  const PolitiqueAnnulation(this.id);

  final String id;

  static PolitiqueAnnulation fromId(String? id) =>
      values.firstWhere((p) => p.id == id, orElse: () => PolitiqueAnnulation.remboursementIntegral);
}

/// Conditions d'un plan de paiement : fixées par produit, copiées sur la
/// commande et acceptées par le client (voir la migration
/// `20261207120000_marketplace_workflows.sql`).
class ConditionsPlan {
  /// Payé à la première date, avant les échéances régulières.
  final int acompte;

  /// Pénalité par échéance en retard au-delà du délai de grâce (0 = aucune).
  final int penaliteRetard;
  final int joursGrace;
  final PolitiqueAnnulation politique;

  /// Frais gardés en cas d'abandon (politique « moins frais »), 0 à 30 %.
  final int pourcentageFrais;

  const ConditionsPlan({
    this.acompte = 0,
    this.penaliteRetard = 0,
    this.joursGrace = 3,
    this.politique = PolitiqueAnnulation.remboursementMoinsFrais,
    this.pourcentageFrais = 10,
  });

  /// Commandes antérieures aux conditions : remboursement intégral, sans
  /// pénalité.
  static const historiques = ConditionsPlan(joursGrace: 0, politique: PolitiqueAnnulation.remboursementIntegral, pourcentageFrais: 0);

  ConditionsPlan copyWith({int? acompte, int? penaliteRetard, int? joursGrace, PolitiqueAnnulation? politique, int? pourcentageFrais}) =>
      ConditionsPlan(
        acompte: acompte ?? this.acompte,
        penaliteRetard: penaliteRetard ?? this.penaliteRetard,
        joursGrace: joursGrace ?? this.joursGrace,
        politique: politique ?? this.politique,
        pourcentageFrais: pourcentageFrais ?? this.pourcentageFrais,
      );
}

/// Cycle de vie d'une commande à crédit (voir la migration
/// `20261204120000_marketplace.sql`).
enum StatutCommande {
  /// Demande envoyée (ou vente proposée par la boutique), pas encore acceptée.
  enAttente('enAttente'),
  refusee('refusee'),

  /// Retirée, annulée par la boutique, ou abandonnée (politique appliquée).
  annulee('annulee'),

  /// Acceptée : le client paie ses échéances.
  enCours('enCours'),

  /// Payée en entier : en attente de la remise du produit.
  soldee('soldee'),

  /// Réception confirmée : le séquestre a été versé à la boutique.
  livree('livree'),

  /// Problème signalé par le client : le séquestre est gelé.
  litige('litige');

  const StatutCommande(this.id);

  final String id;

  static StatutCommande fromId(String id) => values.firstWhere((s) => s.id == id);

  bool get ouverte => this == enAttente || this == enCours || this == soldee || this == litige;

  bool get terminee => !ouverte;
}

/// D'où vient la commande.
enum OrigineCommande {
  /// Demande du client depuis le marché.
  client('client'),

  /// Vente créée par la boutique (client avec ou sans l'application).
  boutique('boutique');

  const OrigineCommande(this.id);

  final String id;

  static OrigineCommande fromId(String? id) => id == 'boutique' ? boutique : client;
}

enum ModePaiement {
  /// Payé dans l'application : encaissé par DjanguiBook, en séquestre.
  application('application'),

  /// Payé directement à la boutique, déclaré avec une preuve.
  horsApplication('horsApplication'),

  /// Reçu en main propre par la boutique, qui l'enregistre (reçu numéroté).
  especes('especes');

  const ModePaiement(this.id);

  final String id;

  static ModePaiement fromId(String id) => values.firstWhere((m) => m.id == id);
}

enum StatutPaiementCommande {
  /// Hors application : déclaré, à confirmer par la boutique.
  enAttente('enAttente'),
  confirme('confirme'),
  conteste('conteste'),

  /// Dans l'application : encaissé, retenu jusqu'à la réception.
  sequestre('sequestre'),

  /// Versé à la boutique après la réception.
  verse('verse'),
  rembourse('rembourse');

  const StatutPaiementCommande(this.id);

  final String id;

  static StatutPaiementCommande fromId(String id) => values.firstWhere((s) => s.id == id);

  /// Compte dans le montant payé de la commande.
  bool get acquis => this == confirme || this == sequestre || this == verse;
}

/// Boutique présentée sur le marché.
class BoutiqueMarche {
  final String id;
  final String nom;

  /// Catégorie principale.
  final CategorieBoutique categorie;

  /// Autres catégories vendues.
  final List<CategorieBoutique> autresCategories;
  final String ville;
  final String? quartier;
  final String? description;
  final String telephone;
  final int nombreProduits;
  final int prixMin;

  const BoutiqueMarche({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.ville,
    required this.telephone,
    required this.nombreProduits,
    required this.prixMin,
    this.autresCategories = const [],
    this.quartier,
    this.description,
  });

  List<CategorieBoutique> get categories => [categorie, ...autresCategories.where((c) => c != categorie).toSet()];

  /// « Akwa · Douala », ou la ville seule.
  String get lieu => quartier == null || quartier!.trim().isEmpty ? ville : '${quartier!.trim()} · $ville';
}

/// Disponibilité d'un produit : prêt à remettre, ou commandé pour le client.
enum DisponibiliteProduit {
  enStock('en_stock'),
  surCommande('sur_commande');

  const DisponibiliteProduit(this.id);

  final String id;

  static DisponibiliteProduit fromId(String? id) => values.firstWhere((d) => d.id == id, orElse: () => enStock);
}

class Produit {
  final String id;
  final String boutiqueId;
  final String nom;
  final String? description;
  final int prix;
  final int echeances;
  final PeriodiciteAchat periodicite;
  final bool actif;
  final ConditionsPlan conditions;

  /// Photo dans le bucket `product-photos` (`<boutique>/<fichier>.jpg`).
  final String? cheminPhoto;

  /// Catégorie du produit ; à défaut, celle de la boutique.
  final CategorieBoutique? categorie;
  final DisponibiliteProduit disponibilite;

  /// Garantie en mois (`null` : non précisée ; 0 : sans garantie).
  final int? garantieMois;

  /// Livraison : zones et délai (« Douala, sous 48 h »), facultative.
  final String? livraison;

  const Produit({
    required this.id,
    required this.boutiqueId,
    required this.nom,
    required this.prix,
    required this.echeances,
    required this.periodicite,
    this.description,
    this.actif = true,
    this.conditions = const ConditionsPlan(),
    this.cheminPhoto,
    this.categorie,
    this.disponibilite = DisponibiliteProduit.enStock,
    this.garantieMois,
    this.livraison,
  });

  /// Échéance régulière (hors acompte), arrondie à l'unité supérieure.
  int get montantEcheance => montantEcheanceDe(prix - conditions.acompte, echeances);

  Produit copyWith({
    String? id,
    String? nom,
    String? description,
    int? prix,
    int? echeances,
    PeriodiciteAchat? periodicite,
    bool? actif,
    ConditionsPlan? conditions,
    String? cheminPhoto,
    Object? categorie = _inchangeProduit,
    DisponibiliteProduit? disponibilite,
    Object? garantieMois = _inchangeProduit,
    Object? livraison = _inchangeProduit,
  }) =>
      Produit(
        id: id ?? this.id,
        boutiqueId: boutiqueId,
        nom: nom ?? this.nom,
        description: description ?? this.description,
        prix: prix ?? this.prix,
        echeances: echeances ?? this.echeances,
        periodicite: periodicite ?? this.periodicite,
        actif: actif ?? this.actif,
        conditions: conditions ?? this.conditions,
        cheminPhoto: cheminPhoto ?? this.cheminPhoto,
        categorie: identical(categorie, _inchangeProduit) ? this.categorie : categorie as CategorieBoutique?,
        disponibilite: disponibilite ?? this.disponibilite,
        garantieMois: identical(garantieMois, _inchangeProduit) ? this.garantieMois : garantieMois as int?,
        livraison: identical(livraison, _inchangeProduit) ? this.livraison : livraison as String?,
      );
}

const _inchangeProduit = Object();

/// Plus grosse échéance d'un montant réparti en [echeances] (la répartition
/// donne l'unité de plus aux premières).
int montantEcheanceDe(int total, int echeances) => echeances <= 0 ? total : (total + echeances - 1) ~/ echeances;

/// Échéance minimale acceptée par le serveur.
const echeanceMinimale = 500;

class PaiementCommande {
  final String id;
  final String commandeId;
  final int montant;
  final ModePaiement mode;
  final StatutPaiementCommande statut;
  final DateTime datePaiement;
  final DateTime creeLe;
  final OperateurMobileMoney? operateur;
  final String? referenceFournisseur;
  final String? cheminPreuve;
  final String? motifContestation;

  /// Numéro de reçu, propre à la boutique, attribué dès que le paiement est
  /// acquis.
  final int? numeroRecu;
  final String? note;

  /// Abandon : part rendue au client (le reste est allé à la boutique).
  final int montantRembourse;

  const PaiementCommande({
    required this.id,
    required this.commandeId,
    required this.montant,
    required this.mode,
    required this.statut,
    required this.datePaiement,
    required this.creeLe,
    this.operateur,
    this.referenceFournisseur,
    this.cheminPreuve,
    this.motifContestation,
    this.numeroRecu,
    this.note,
    this.montantRembourse = 0,
  });

  PaiementCommande avecStatut(StatutPaiementCommande statut, {String? motif, int? numeroRecu}) => PaiementCommande(
        id: id,
        commandeId: commandeId,
        montant: montant,
        mode: mode,
        statut: statut,
        datePaiement: datePaiement,
        creeLe: creeLe,
        operateur: operateur,
        referenceFournisseur: referenceFournisseur,
        cheminPreuve: cheminPreuve,
        motifContestation: motif ?? motifContestation,
        numeroRecu: numeroRecu ?? this.numeroRecu,
        note: note,
        montantRembourse: montantRembourse,
      );
}

enum StatutPenalite {
  due('due'),

  /// Contestée par le client : ne compte pas tant que la boutique ne l'a pas
  /// maintenue.
  contestee('contestee'),

  /// Levée par la boutique.
  annulee('annulee');

  const StatutPenalite(this.id);

  final String id;

  static StatutPenalite fromId(String id) => values.firstWhere((s) => s.id == id, orElse: () => due);
}

/// Pénalité de retard appliquée à une échéance.
class PenaliteCommande {
  final String id;
  final int echeance;
  final int montant;
  final StatutPenalite statut;
  final String? motifContestation;
  final String? reponse;
  final DateTime creeLe;

  const PenaliteCommande({
    required this.id,
    required this.echeance,
    required this.montant,
    required this.statut,
    required this.creeLe,
    this.motifContestation,
    this.reponse,
  });
}

enum StatutReechelonnement {
  propose('propose'),
  accepte('accepte'),
  refuse('refuse'),
  retire('retire');

  const StatutReechelonnement(this.id);

  final String id;

  static StatutReechelonnement fromId(String id) => values.firstWhere((s) => s.id == id, orElse: () => retire);
}

/// Nouveau plan proposé par la boutique pour le reste dû.
class Reechelonnement {
  final String id;
  final int echeances;
  final PeriodiciteAchat periodicite;
  final DateTime premiereEcheance;
  final String? note;
  final StatutReechelonnement statut;
  final DateTime creeLe;

  const Reechelonnement({
    required this.id,
    required this.echeances,
    required this.periodicite,
    required this.premiereEcheance,
    required this.statut,
    required this.creeLe,
    this.note,
  });
}

enum StatutIntention {
  /// Demandé au fournisseur ; le client valide sur son téléphone.
  enCours('enCours'),
  reussi('reussi'),
  echoue('echoue');

  const StatutIntention(this.id);

  final String id;

  static StatutIntention fromId(String id) => values.firstWhere((s) => s.id == id, orElse: () => echoue);
}

/// Paiement dans l'application en cours chez le fournisseur.
class IntentionPaiement {
  final String id;
  final int montant;
  final StatutIntention statut;
  final DateTime creeLe;
  final String? codeEchec;

  const IntentionPaiement({
    required this.id,
    required this.montant,
    required this.statut,
    required this.creeLe,
    this.codeEchec,
  });
}

/// Une échéance du plan de paiement et sa couverture.
class Echeance {
  final int numero;
  final DateTime date;
  final int montant;

  /// Part déjà couverte par les paiements acquis (0 → [montant]).
  final int couvert;

  /// Acompte (première échéance d'un plan qui en a un).
  final bool acompte;

  const Echeance({required this.numero, required this.date, required this.montant, required this.couvert, this.acompte = false});

  bool get payee => couvert >= montant;

  int get reste => montant - couvert;
}

/// Plan de paiement, même règle que `private.order_schedule` côté serveur :
/// l'acompte (s'il y en a un) à la première date, puis les échéances une
/// période plus tard chacune ; après un rééchelonnement, le reste dû réparti
/// à partir de la nouvelle première date (sans acompte). Le montant financé
/// est réparti à l'unité près, les premières échéances portant l'unité de
/// plus. Les paiements ([paye] − [base]) couvrent les échéances dans l'ordre.
List<Echeance> calculerPlan({
  required int total,
  required int echeances,
  required PeriodiciteAchat periodicite,
  required DateTime? premiere,
  required int paye,
  int acompte = 0,
  int base = 0,
  bool reechelonne = false,
}) {
  if (premiere == null || echeances <= 0) return const [];
  final avecAcompte = !reechelonne && acompte > 0;
  final decalage = avecAcompte ? 1 : 0;
  final finance = total - base - (avecAcompte ? acompte : 0);
  final part = finance ~/ echeances;
  final surplus = finance - part * echeances;
  var disponible = paye - base;
  Echeance couvrir(int numero, DateTime date, int montant, {bool estAcompte = false}) {
    final couvert = disponible.clamp(0, montant);
    disponible -= couvert;
    return Echeance(numero: numero, date: date, montant: montant, couvert: couvert, acompte: estAcompte);
  }

  return [
    if (avecAcompte) couvrir(1, periodicite.echeance(premiere, 0), acompte, estAcompte: true),
    for (var k = 0; k < echeances; k++)
      couvrir(k + 1 + decalage, periodicite.echeance(premiere, k + decalage), part + (k < surplus ? 1 : 0)),
  ];
}

/// Répartition de l'argent déjà payé si l'achat est abandonné : même règle
/// que `repartirAbandon` (Edge Function).
class RepartitionAbandon {
  /// Séquestre versé à la boutique (frais, ou tout si avoir).
  final int retenue;

  /// Séquestre rendu au client sur son numéro.
  final int rembourse;

  /// Argent payé hors application que la boutique doit rendre elle-même.
  final int remboursementDu;

  /// Avoir chez la boutique.
  final int avoir;

  const RepartitionAbandon({required this.retenue, required this.rembourse, required this.remboursementDu, required this.avoir});

  static RepartitionAbandon calculer({
    required PolitiqueAnnulation politique,
    required int pourcentage,
    required int sequestre,
    required int horsApplication,
  }) {
    final paye = sequestre + horsApplication;
    var retenue = 0;
    var remboursementDu = 0;
    var avoir = 0;
    switch (politique) {
      case PolitiqueAnnulation.remboursementIntegral:
        remboursementDu = horsApplication;
      case PolitiqueAnnulation.remboursementMoinsFrais:
        final frais = paye * pourcentage ~/ 100;
        retenue = frais < sequestre ? frais : sequestre;
        final reste = horsApplication - (frais - retenue);
        remboursementDu = reste < 0 ? 0 : reste;
      case PolitiqueAnnulation.avoir:
        retenue = sequestre;
        avoir = paye;
    }
    return RepartitionAbandon(retenue: retenue, rembourse: sequestre - retenue, remboursementDu: remboursementDu, avoir: avoir);
  }
}

/// Commande à crédit et ce qui s'y rattache (paiements, pénalités,
/// rééchelonnements, paiements en cours chez le fournisseur).
class Commande {
  final String id;
  final String boutiqueId;
  final String produitId;
  final String? clientId;
  final String nomClient;
  final String telephoneClient;
  final String nomBoutique;
  final String telephoneBoutique;
  final String nomProduit;
  final int total;
  final int echeances;
  final PeriodiciteAchat periodicite;
  final StatutCommande statut;
  final String? message;
  final String? motif;
  final DateTime? premiereEcheance;
  final DateTime? remiseSignaleeLe;
  final DateTime creeLe;
  final DateTime? decideeLe;
  final DateTime? cloturee;
  final List<PaiementCommande> paiements;

  final ConditionsPlan conditions;
  final DateTime? conditionsAccepteesLe;
  final OrigineCommande origine;

  /// Jeton du lien de paiement (créé à la demande par la boutique).
  final String? jetonLien;

  /// Rééchelonnement : montant déjà acquis quand le nouveau plan est parti.
  final int baseEcheancier;
  final DateTime? reechelonneeLe;
  final String? cheminPhotoRemise;
  final String? reponseProbleme;

  /// Abandon : séquestre gardé par la boutique, avoir, argent hors
  /// application que la boutique doit rendre.
  final int retenue;
  final int avoir;
  final int remboursementDu;
  final OrigineCommande? abandonneePar;

  final List<PenaliteCommande> penalites;
  final List<Reechelonnement> reechelonnements;
  final List<IntentionPaiement> intentions;

  const Commande({
    required this.id,
    required this.boutiqueId,
    required this.produitId,
    required this.nomClient,
    required this.telephoneClient,
    required this.nomBoutique,
    required this.telephoneBoutique,
    required this.nomProduit,
    required this.total,
    required this.echeances,
    required this.periodicite,
    required this.statut,
    required this.creeLe,
    this.clientId,
    this.message,
    this.motif,
    this.premiereEcheance,
    this.remiseSignaleeLe,
    this.decideeLe,
    this.cloturee,
    this.paiements = const [],
    this.conditions = ConditionsPlan.historiques,
    this.conditionsAccepteesLe,
    this.origine = OrigineCommande.client,
    this.jetonLien,
    this.baseEcheancier = 0,
    this.reechelonneeLe,
    this.cheminPhotoRemise,
    this.reponseProbleme,
    this.retenue = 0,
    this.avoir = 0,
    this.remboursementDu = 0,
    this.abandonneePar,
    this.penalites = const [],
    this.reechelonnements = const [],
    this.intentions = const [],
  });

  static const _inchange = Object();

  /// Copie modifiée (doubles de test, mises à jour locales). Les champs
  /// facultatifs acceptent `null` explicitement.
  Commande copier({
    StatutCommande? statut,
    Object? clientId = _inchange,
    Object? motif = _inchange,
    Object? premiereEcheance = _inchange,
    Object? remiseSignaleeLe = _inchange,
    Object? decideeLe = _inchange,
    Object? cloturee = _inchange,
    List<PaiementCommande>? paiements,
    int? echeances,
    PeriodiciteAchat? periodicite,
    Object? conditionsAccepteesLe = _inchange,
    Object? jetonLien = _inchange,
    int? baseEcheancier,
    Object? reechelonneeLe = _inchange,
    Object? cheminPhotoRemise = _inchange,
    Object? reponseProbleme = _inchange,
    int? retenue,
    int? avoir,
    int? remboursementDu,
    Object? abandonneePar = _inchange,
    List<PenaliteCommande>? penalites,
    List<Reechelonnement>? reechelonnements,
    List<IntentionPaiement>? intentions,
  }) {
    T? garder<T>(Object? nouveau, T? ancien) => identical(nouveau, _inchange) ? ancien : nouveau as T?;
    return Commande(
      id: id,
      boutiqueId: boutiqueId,
      produitId: produitId,
      clientId: garder(clientId, this.clientId),
      nomClient: nomClient,
      telephoneClient: telephoneClient,
      nomBoutique: nomBoutique,
      telephoneBoutique: telephoneBoutique,
      nomProduit: nomProduit,
      total: total,
      echeances: echeances ?? this.echeances,
      periodicite: periodicite ?? this.periodicite,
      statut: statut ?? this.statut,
      message: message,
      motif: garder(motif, this.motif),
      premiereEcheance: garder(premiereEcheance, this.premiereEcheance),
      remiseSignaleeLe: garder(remiseSignaleeLe, this.remiseSignaleeLe),
      creeLe: creeLe,
      decideeLe: garder(decideeLe, this.decideeLe),
      cloturee: garder(cloturee, this.cloturee),
      paiements: paiements ?? this.paiements,
      conditions: conditions,
      conditionsAccepteesLe: garder(conditionsAccepteesLe, this.conditionsAccepteesLe),
      origine: origine,
      jetonLien: garder(jetonLien, this.jetonLien),
      baseEcheancier: baseEcheancier ?? this.baseEcheancier,
      reechelonneeLe: garder(reechelonneeLe, this.reechelonneeLe),
      cheminPhotoRemise: garder(cheminPhotoRemise, this.cheminPhotoRemise),
      reponseProbleme: garder(reponseProbleme, this.reponseProbleme),
      retenue: retenue ?? this.retenue,
      avoir: avoir ?? this.avoir,
      remboursementDu: remboursementDu ?? this.remboursementDu,
      abandonneePar: garder(abandonneePar, this.abandonneePar),
      penalites: penalites ?? this.penalites,
      reechelonnements: reechelonnements ?? this.reechelonnements,
      intentions: intentions ?? this.intentions,
    );
  }

  Commande avecPaiements(List<PaiementCommande> liste) => copier(paiements: liste);

  int _somme(bool Function(PaiementCommande) garder) =>
      paiements.where(garder).fold(0, (total, p) => total + p.montant);

  /// Pénalités dues (une pénalité contestée ne compte pas tant qu'elle
  /// n'est pas maintenue).
  int get penalitesDues =>
      penalites.where((p) => p.statut == StatutPenalite.due).fold(0, (total, p) => total + p.montant);

  /// Prix + pénalités dues.
  int get du => total + penalitesDues;

  /// Confirmé hors application, en espèces, ou encaissé dans l'application.
  int get paye => _somme((p) => p.statut.acquis);

  /// Déclaré hors application, pas encore confirmé par la boutique.
  int get enVerification => _somme((p) => p.statut == StatutPaiementCommande.enAttente);

  /// Encaissé dans l'application, retenu jusqu'à la réception.
  int get enSequestre => _somme((p) => p.statut == StatutPaiementCommande.sequestre);

  /// Payé directement à la boutique (hors application ou espèces), confirmé.
  int get payeHorsApplication => _somme((p) => p.statut == StatutPaiementCommande.confirme);

  /// Paiements dans l'application dont le fournisseur n'a pas encore rendu
  /// l'issue (le client valide sur son téléphone).
  int get enCoursFournisseur =>
      intentions.where((i) => i.statut == StatutIntention.enCours).fold(0, (total, i) => total + i.montant);

  int get reste => (du - paye).clamp(0, du);

  /// Ce qu'on peut encore payer ou déclarer (sans compter deux fois une
  /// déclaration en attente ni un paiement en cours). Même règle que le
  /// serveur (`private.order_payable`).
  int get payable => (du - paye - enVerification - enCoursFournisseur).clamp(0, du);

  double get progression => du == 0 ? 0 : (paye / du).clamp(0, 1);

  bool get reechelonnee => reechelonneeLe != null;

  /// Acompte encore applicable (un rééchelonnement le fait disparaître).
  int get acompte => reechelonnee ? 0 : conditions.acompte;

  /// Échéance régulière (la plus grosse).
  int get montantEcheance => montantEcheanceDe(total - baseEcheancier - acompte, echeances);

  List<PaiementCommande> get aVerifier =>
      paiements.where((p) => p.statut == StatutPaiementCommande.enAttente).toList();

  List<PenaliteCommande> get penalitesContestees =>
      penalites.where((p) => p.statut == StatutPenalite.contestee).toList();

  Reechelonnement? get reechelonnementPropose =>
      reechelonnements.where((r) => r.statut == StatutReechelonnement.propose).firstOrNull;

  /// Plan de paiement : chaque échéance, couverte dans l'ordre par le
  /// montant payé.
  List<Echeance> get plan => calculerPlan(
        total: total,
        echeances: echeances,
        periodicite: periodicite,
        premiere: premiereEcheance,
        paye: paye,
        acompte: conditions.acompte,
        base: baseEcheancier,
        reechelonne: reechelonnee,
      );

  /// Première échéance pas encore entièrement couverte.
  Echeance? get prochaineEcheance {
    for (final echeance in plan) {
      if (!echeance.payee) return echeance;
    }
    return null;
  }

  /// Montant dû à [aujourdhui] et pas encore payé (échéances passées).
  int retard(DateTime aujourdhui) {
    final jour = DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day);
    return plan.where((e) => e.date.isBefore(jour)).fold(0, (total, e) => total + e.reste);
  }

  /// Échéances non couvertes au-delà du délai de grâce (même règle que
  /// `private.order_overdue_count`).
  int echeancesEnRetard(DateTime aujourdhui) {
    final jour = DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day);
    return plan
        .where((e) => !e.payee && DateTime(e.date.year, e.date.month, e.date.day + conditions.joursGrace).isBefore(jour))
        .length;
  }

  /// La boutique peut constater l'abandon après 3 échéances impayées.
  bool abandonParBoutiquePossible(DateTime aujourdhui) =>
      statut == StatutCommande.enCours && echeancesEnRetard(aujourdhui) >= 3;

  /// Ce que deviendrait l'argent payé en cas d'abandon maintenant.
  RepartitionAbandon get repartitionAbandon => RepartitionAbandon.calculer(
        politique: conditions.politique,
        pourcentage: conditions.pourcentageFrais,
        sequestre: enSequestre,
        horsApplication: payeHorsApplication,
      );

  /// La boutique peut débloquer le séquestre elle-même 7 jours après avoir
  /// signalé la remise, sans réclamation du client.
  bool liberableParBoutique(DateTime maintenant) {
    final remise = remiseSignaleeLe;
    return statut == StatutCommande.soldee &&
        remise != null &&
        !maintenant.isBefore(remise.add(const Duration(days: 7)));
  }

  /// Ce qui attend la boutique sur cette commande.
  bool get demandeActionBoutique =>
      (statut == StatutCommande.enAttente && origine == OrigineCommande.client) ||
      aVerifier.isNotEmpty ||
      penalitesContestees.isNotEmpty ||
      (statut == StatutCommande.soldee && remiseSignaleeLe == null) ||
      (statut == StatutCommande.litige && reponseProbleme == null);

  /// Ce qui attend le client : accepter une vente, répondre à un
  /// rééchelonnement.
  bool get demandeActionClient =>
      (statut == StatutCommande.enAttente && origine == OrigineCommande.boutique) || reechelonnementPropose != null;
}

/// Commande vue depuis un lien de paiement (page publique, sans compte) :
/// ce que renvoie `link_order`.
class CommandeLien {
  final String id;
  final StatutCommande statut;
  final OrigineCommande origine;
  final String nomBoutique;
  final String telephoneBoutique;
  final String nomProduit;
  final String nomClient;
  final int total;
  final int echeances;
  final PeriodiciteAchat periodicite;
  final ConditionsPlan conditions;
  final DateTime? conditionsAccepteesLe;
  final DateTime? premiereEcheance;
  final int baseEcheancier;
  final bool reechelonnee;
  final int du;
  final int paye;
  final int payable;
  final int enCoursFournisseur;
  final Reechelonnement? reechelonnement;

  const CommandeLien({
    required this.id,
    required this.statut,
    required this.origine,
    required this.nomBoutique,
    required this.telephoneBoutique,
    required this.nomProduit,
    required this.nomClient,
    required this.total,
    required this.echeances,
    required this.periodicite,
    required this.conditions,
    required this.du,
    required this.paye,
    required this.payable,
    this.conditionsAccepteesLe,
    this.premiereEcheance,
    this.baseEcheancier = 0,
    this.reechelonnee = false,
    this.enCoursFournisseur = 0,
    this.reechelonnement,
  });

  bool get aAccepter => statut == StatutCommande.enAttente && origine == OrigineCommande.boutique;

  int get reste => (du - paye).clamp(0, du);

  double get progression => du == 0 ? 0 : (paye / du).clamp(0, 1);

  int get montantEcheance =>
      montantEcheanceDe(total - baseEcheancier - (reechelonnee ? 0 : conditions.acompte), echeances);

  List<Echeance> get plan => calculerPlan(
        total: total,
        echeances: echeances,
        periodicite: periodicite,
        premiere: premiereEcheance,
        paye: paye,
        acompte: conditions.acompte,
        base: baseEcheancier,
        reechelonne: reechelonnee,
      );

  Echeance? get prochaineEcheance => plan.where((e) => !e.payee).firstOrNull;
}

/// Fournisseur de paiement actif côté serveur (Edge Functions).
enum FournisseurPaiements { simule, mesomb, indisponible }

/// Ce que l'application montre hors production avant de payer : argent
/// simulé ou réel, et si MeSomb accepte les clés (vérifié sans paiement).
class EtatPaiements {
  final FournisseurPaiements fournisseur;

  /// Le fournisseur répond (MeSomb a accepté les clés).
  final bool joignable;

  /// Application MeSomb passée en production : argent réel.
  final bool enDirect;

  /// `provider_misconfigured`, `provider_unavailable`, `provider_not_configured`.
  final String? code;

  const EtatPaiements({required this.fournisseur, this.joignable = true, this.enDirect = false, this.code});

  factory EtatPaiements.depuisJson(Object? json) {
    final m = json is Map ? json : const {};
    return EtatPaiements(
      fournisseur: switch (m['mode']) {
        'simule' => FournisseurPaiements.simule,
        'mesomb' => FournisseurPaiements.mesomb,
        _ => FournisseurPaiements.indisponible,
      },
      joignable: m['joignable'] == true,
      enDirect: m['enDirect'] == true,
      code: m['code'] as String?,
    );
  }
}

/// Issue d'un paiement dans l'application.
class ResultatPaiement {
  /// Le fournisseur n'a pas encore tranché : le client valide sur son
  /// téléphone, le paiement apparaîtra dès sa confirmation.
  final bool enAttente;

  const ResultatPaiement({this.enAttente = false});
}
