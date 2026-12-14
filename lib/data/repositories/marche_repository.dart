import 'dart:typed_data';

import '../../domain/entities/marche.dart';
import '../../domain/enums/operateur_mobile_money.dart';
import '../../domain/value_objects/numero_cameroun.dart';

/// Marché des boutiques et achats à crédit.
///
/// Toutes les règles (qui peut faire quoi, montants, états) sont appliquées
/// par le serveur : fonctions SQL pour les actions courantes, fonctions Edge
/// `marketplace-escrow` et `payment-link` pour l'argent qui passe par
/// l'application.
abstract interface class MarcheRepository {
  // ------------------------------------------------------------ catalogue

  /// Boutiques publiées ayant au moins un produit en vente.
  Future<List<BoutiqueMarche>> boutiques();

  /// Produits en vente d'une boutique.
  Future<List<Produit>> produits(String boutiqueId);

  /// Photo d'un produit (bucket `product-photos`).
  Future<Uint8List> photoProduit(String chemin);

  // ---------------------------------------------------------------- client

  /// Envoie une demande d'achat ; [accepterConditions] horodate l'accord du
  /// client sur les conditions du plan (refusé par le serveur sinon).
  /// Renvoie l'identifiant de la commande.
  Future<String> demanderAchat({
    required String produitId,
    required String nomComplet,
    required NumeroCameroun telephone,
    required bool accepterConditions,
    String? message,
  });

  /// Achats du compte connecté (avec leurs paiements), en direct.
  Stream<List<Commande>> watchMesAchats(String uid);

  Future<void> annulerDemande(String commandeId);

  /// Paie dans l'application (séquestre). [cleIdempotence] évite un double
  /// débit si l'appel est rejoué.
  Future<ResultatPaiement> payerDansApplication({
    required String commandeId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  });

  /// Déclare un paiement fait hors application, preuve à l'appui.
  Future<void> declarerPaiement({
    required String commandeId,
    required int montant,
    required DateTime datePaiement,
    required Uint8List preuve,
  });

  /// Réception confirmée : le séquestre est versé à la boutique.
  Future<void> confirmerReception(String commandeId);

  Future<void> signalerProbleme(String commandeId, String motif);

  Future<void> leverProbleme(String commandeId);

  /// Le client abandonne son achat (ou la boutique le constate après 3
  /// échéances impayées) : la politique d'annulation est appliquée.
  Future<RepartitionAbandon> abandonner(String commandeId, String motif);

  Future<void> contesterPenalite(String penaliteId, String motif);

  Future<void> repondreReechelonnement(String reechelonnementId, {required bool accepter});

  Future<Uint8List> preuve(String chemin);

  // ------------------------------------------- lien de paiement (sans compte)

  /// Commande d'un lien de paiement. Lisible sans compte, avec le jeton.
  Future<CommandeLien> commandeLien(String jeton);

  /// Le client accepte les conditions d'une vente créée par la boutique.
  Future<void> accepterLien(String jeton);

  Future<ResultatPaiement> payerParLien({
    required String jeton,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  });

  Future<void> repondreReechelonnementLien(String jeton, String reechelonnementId, {required bool accepter});

  /// Fournisseur de paiement actif (simulé, MeSomb, aucun). Ne fait bouger
  /// aucun argent ; sert au bandeau affiché hors production.
  Future<EtatPaiements> etatPaiements();

  /// Compte connecté : rattache la commande du lien à « Mes achats ».
  Future<String> rattacherCommande(String jeton);

  // -------------------------------------------------------------- boutique

  /// Tous les produits de la boutique (actifs ou non), en direct.
  Stream<List<Produit>> watchProduitsBoutique(String boutiqueId);

  /// Crée ([Produit.id] vide) ou met à jour un produit ; [photo] (JPEG
  /// compressé) remplace la photo actuelle.
  Future<void> enregistrerProduit(Produit produit, {Uint8List? photo});

  /// Refusé par le serveur si le produit a déjà été commandé.
  Future<void> supprimerProduit(String produitId);

  /// Commandes reçues (avec leurs paiements), en direct.
  Stream<List<Commande>> watchCommandesBoutique(String boutiqueId);

  Future<void> repondreDemande(String commandeId, {required bool accepter, String? motif});

  /// Vente à un client (avec ou sans l'application) : il accepte depuis son
  /// lien. Renvoie l'identifiant de la commande.
  Future<String> creerVente({
    required String produitId,
    required String nomClient,
    required NumeroCameroun telephone,
    String? message,
  });

  /// Jeton du lien de paiement d'une commande ouverte.
  Future<String> lienPaiement(String commandeId);

  /// Retire une vente que le client n'a pas encore acceptée.
  Future<void> annulerVente(String commandeId);

  Future<void> examinerPaiement(String paiementId, {required bool confirmer, String? motif});

  /// Paiement reçu en main propre (reçu numéroté).
  Future<void> enregistrerEspeces(String commandeId, {required int montant, required DateTime date, String? note});

  /// Remise du produit, avec une photo facultative.
  Future<void> signalerRemise(String commandeId, {Uint8List? photo});

  Future<void> repondreProbleme(String commandeId, String reponse);

  /// Lève ([lever]) ou maintient une pénalité (motif obligatoire pour la
  /// maintenir).
  Future<void> deciderPenalite(String penaliteId, {required bool lever, String? reponse});

  Future<void> proposerReechelonnement(
    String commandeId, {
    required int echeances,
    required PeriodiciteAchat periodicite,
    required DateTime premiereEcheance,
    String? note,
  });

  /// Annule une commande acceptée : le séquestre est remboursé au client.
  Future<void> annulerCommande(String commandeId, String motif);

  Future<void> definirVisibilite(String boutiqueId, {required bool publiee});

  /// État de publication sur le marché.
  Future<bool> estPubliee(String boutiqueId);

  // ---------------------------------------------------------- développement

  /// (Re)crée les données de démonstration autour du compte connecté
  /// (projet de développement seulement).
  Future<void> chargerDonneesDemo();
}
