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

/// Cycle de vie d'une commande à crédit (voir la migration
/// `20261204120000_marketplace.sql`).
enum StatutCommande {
  /// Demande envoyée, la boutique ne s'est pas encore prononcée.
  enAttente('enAttente'),
  refusee('refusee'),

  /// Retirée par le client, ou annulée par la boutique (séquestre remboursé).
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

enum ModePaiement {
  /// Payé dans l'application : encaissé par DjanguiBook, en séquestre.
  application('application'),

  /// Payé directement à la boutique, déclaré avec une preuve.
  horsApplication('horsApplication');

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
  final CategorieBoutique categorie;
  final String ville;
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
    this.description,
  });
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

  const Produit({
    required this.id,
    required this.boutiqueId,
    required this.nom,
    required this.prix,
    required this.echeances,
    required this.periodicite,
    this.description,
    this.actif = true,
  });

  /// Échéance courante (arrondie à l'unité supérieure ; la dernière solde).
  int get montantEcheance => montantEcheanceDe(prix, echeances);

  Produit copyWith({String? nom, String? description, int? prix, int? echeances, PeriodiciteAchat? periodicite, bool? actif}) =>
      Produit(
        id: id,
        boutiqueId: boutiqueId,
        nom: nom ?? this.nom,
        description: description ?? this.description,
        prix: prix ?? this.prix,
        echeances: echeances ?? this.echeances,
        periodicite: periodicite ?? this.periodicite,
        actif: actif ?? this.actif,
      );
}

int montantEcheanceDe(int total, int echeances) => (total + echeances - 1) ~/ echeances;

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
  });
}

/// Une échéance du plan de paiement et sa couverture.
class Echeance {
  final int numero;
  final DateTime date;
  final int montant;

  /// Part déjà couverte par les paiements acquis (0 → [montant]).
  final int couvert;

  const Echeance({required this.numero, required this.date, required this.montant, required this.couvert});

  bool get payee => couvert >= montant;
}

/// Commande à crédit et ses paiements.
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
  });

  Commande avecPaiements(List<PaiementCommande> liste) => Commande(
        id: id,
        boutiqueId: boutiqueId,
        produitId: produitId,
        clientId: clientId,
        nomClient: nomClient,
        telephoneClient: telephoneClient,
        nomBoutique: nomBoutique,
        telephoneBoutique: telephoneBoutique,
        nomProduit: nomProduit,
        total: total,
        echeances: echeances,
        periodicite: periodicite,
        statut: statut,
        message: message,
        motif: motif,
        premiereEcheance: premiereEcheance,
        remiseSignaleeLe: remiseSignaleeLe,
        creeLe: creeLe,
        decideeLe: decideeLe,
        cloturee: cloturee,
        paiements: liste,
      );

  int _somme(bool Function(PaiementCommande) garder) =>
      paiements.where(garder).fold(0, (total, p) => total + p.montant);

  /// Confirmé hors application, ou encaissé dans l'application.
  int get paye => _somme((p) => p.statut.acquis);

  /// Déclaré hors application, pas encore confirmé par la boutique.
  int get enVerification => _somme((p) => p.statut == StatutPaiementCommande.enAttente);

  /// Encaissé dans l'application, retenu jusqu'à la réception.
  int get enSequestre => _somme((p) => p.statut == StatutPaiementCommande.sequestre);

  int get reste => (total - paye).clamp(0, total);

  /// Ce qu'on peut encore payer ou déclarer (sans compter deux fois une
  /// déclaration en attente). Même règle que le serveur.
  int get payable => (total - paye - enVerification).clamp(0, total);

  double get progression => total == 0 ? 0 : (paye / total).clamp(0, 1);

  int get montantEcheance => montantEcheanceDe(total, echeances);

  List<PaiementCommande> get aVerifier =>
      paiements.where((p) => p.statut == StatutPaiementCommande.enAttente).toList();

  /// Plan de paiement : chaque échéance, couverte dans l'ordre par le
  /// montant payé.
  List<Echeance> get plan {
    final premiere = premiereEcheance;
    if (premiere == null) return const [];
    var disponible = paye;
    final courante = montantEcheance;
    return [
      for (var i = 0; i < echeances; i++)
        () {
          final montant = i == echeances - 1 ? total - courante * (echeances - 1) : courante;
          final couvert = disponible.clamp(0, montant);
          disponible -= couvert;
          return Echeance(numero: i + 1, date: periodicite.echeance(premiere, i), montant: montant, couvert: couvert);
        }(),
    ];
  }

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
    return plan
        .where((e) => e.date.isBefore(jour))
        .fold(0, (total, e) => total + (e.montant - e.couvert));
  }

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
      statut == StatutCommande.enAttente ||
      aVerifier.isNotEmpty ||
      (statut == StatutCommande.soldee && remiseSignaleeLe == null) ||
      statut == StatutCommande.litige;
}
