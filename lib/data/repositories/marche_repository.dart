import 'dart:typed_data';

import '../../domain/entities/marche.dart';
import '../../domain/enums/operateur_mobile_money.dart';
import '../../domain/value_objects/numero_cameroun.dart';

/// Marché des boutiques et achats à crédit.
///
/// Toutes les règles (qui peut faire quoi, montants, états) sont appliquées
/// par le serveur : fonctions SQL pour les actions courantes, fonction Edge
/// `marketplace-escrow` pour l'argent qui passe par l'application.
abstract interface class MarcheRepository {
  // ------------------------------------------------------------ catalogue

  /// Boutiques publiées ayant au moins un produit en vente.
  Future<List<BoutiqueMarche>> boutiques();

  /// Produits en vente d'une boutique.
  Future<List<Produit>> produits(String boutiqueId);

  // ---------------------------------------------------------------- client

  /// Envoie une demande d'achat. Renvoie l'identifiant de la commande.
  Future<String> demanderAchat({
    required String produitId,
    required String nomComplet,
    required NumeroCameroun telephone,
    String? message,
  });

  /// Achats du compte connecté (avec leurs paiements), en direct.
  Stream<List<Commande>> watchMesAchats(String uid);

  Future<void> annulerDemande(String commandeId);

  /// Paie une échéance dans l'application (séquestre). [cleIdempotence]
  /// évite un double débit si l'appel est rejoué.
  Future<void> payerDansApplication({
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

  Future<Uint8List> preuve(String chemin);

  // -------------------------------------------------------------- boutique

  /// Tous les produits de la boutique (actifs ou non), en direct.
  Stream<List<Produit>> watchProduitsBoutique(String boutiqueId);

  /// Crée ([Produit.id] vide) ou met à jour un produit.
  Future<void> enregistrerProduit(Produit produit);

  /// Refusé par le serveur si le produit a déjà été commandé.
  Future<void> supprimerProduit(String produitId);

  /// Commandes reçues (avec leurs paiements), en direct.
  Stream<List<Commande>> watchCommandesBoutique(String boutiqueId);

  Future<void> repondreDemande(String commandeId, {required bool accepter, String? motif});

  Future<void> examinerPaiement(String paiementId, {required bool confirmer, String? motif});

  Future<void> signalerRemise(String commandeId);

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
