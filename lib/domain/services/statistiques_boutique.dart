import '../entities/marche.dart';

/// Encaissements d'un mois (barres du graphique).
class EncaissementMensuel {
  final DateTime mois;
  final int dansApplication;
  final int horsApplication;

  const EncaissementMensuel({required this.mois, required this.dansApplication, required this.horsApplication});

  int get total => dansApplication + horsApplication;
}

class VenteProduit {
  final String nom;
  final int commandes;
  final int chiffre;

  const VenteProduit({required this.nom, required this.commandes, required this.chiffre});
}

/// Tableau de bord d'une boutique, calculé à partir de ses commandes.
class StatistiquesBoutique {
  /// Acquis (confirmé ou encaissé) sur le mois en cours.
  final int encaisseCeMois;

  /// Acquis sur le mois précédent (pour la tendance).
  final int encaisseMoisPrecedent;

  /// Encaissé dans l'application, retenu jusqu'à la réception.
  final int enSequestre;

  /// Déjà versé à la boutique après réception.
  final int verse;

  /// Reste à payer sur les commandes en cours.
  final int resteAEncaisser;

  /// Déclarations à vérifier.
  final int aVerifier;
  final int commandesEnCours;
  final int demandesEnAttente;
  final int commandesLivrees;

  /// Part des demandes traitées qui ont été acceptées (0 → 1), `null`
  /// sans demande traitée.
  final double? tauxAcceptation;

  /// Part acquise dans l'application, sur tout l'historique (0 → 1).
  final double? partApplication;

  final List<EncaissementMensuel> parMois;
  final List<VenteProduit> meilleursProduits;

  const StatistiquesBoutique({
    required this.encaisseCeMois,
    required this.encaisseMoisPrecedent,
    required this.enSequestre,
    required this.verse,
    required this.resteAEncaisser,
    required this.aVerifier,
    required this.commandesEnCours,
    required this.demandesEnAttente,
    required this.commandesLivrees,
    required this.tauxAcceptation,
    required this.partApplication,
    required this.parMois,
    required this.meilleursProduits,
  });

  /// [mois] : nombre de mois affichés, le mois en cours compris.
  factory StatistiquesBoutique.calculer(List<Commande> commandes, {required DateTime aujourdhui, int mois = 6}) {
    final moisCourant = DateTime(aujourdhui.year, aujourdhui.month);
    final debuts = [for (var i = mois - 1; i >= 0; i--) DateTime(moisCourant.year, moisCourant.month - i)];
    final app = List.filled(mois, 0);
    final horsApp = List.filled(mois, 0);
    var precedent = 0;
    var enSequestre = 0;
    var verse = 0;
    var reste = 0;
    var aVerifier = 0;
    var totalApp = 0;
    var totalAcquis = 0;
    final ventes = <String, ({int commandes, int chiffre})>{};

    for (final commande in commandes) {
      for (final paiement in commande.paiements) {
        if (paiement.statut == StatutPaiementCommande.enAttente) aVerifier++;
        if (paiement.statut == StatutPaiementCommande.sequestre) enSequestre += paiement.montant;
        if (paiement.statut == StatutPaiementCommande.verse) verse += paiement.montant;
        if (!paiement.statut.acquis) continue;
        totalAcquis += paiement.montant;
        if (paiement.mode == ModePaiement.application) totalApp += paiement.montant;
        final m = DateTime(paiement.datePaiement.year, paiement.datePaiement.month);
        final index = debuts.indexOf(m);
        if (index >= 0) {
          (paiement.mode == ModePaiement.application ? app : horsApp)[index] += paiement.montant;
        }
        if (m == DateTime(moisCourant.year, moisCourant.month - 1)) precedent += paiement.montant;
      }
      if (commande.statut == StatutCommande.enCours || commande.statut == StatutCommande.litige) {
        reste += commande.reste;
      }
      if (commande.statut == StatutCommande.livree || commande.statut == StatutCommande.soldee || commande.statut == StatutCommande.enCours) {
        final actuel = ventes[commande.nomProduit] ?? (commandes: 0, chiffre: 0);
        ventes[commande.nomProduit] = (commandes: actuel.commandes + 1, chiffre: actuel.chiffre + commande.paye);
      }
    }

    final acceptees = commandes.where((c) => c.decideeLe != null && c.statut != StatutCommande.refusee).length;
    final refusees = commandes.where((c) => c.statut == StatutCommande.refusee).length;
    final meilleurs = ventes.entries
        .map((e) => VenteProduit(nom: e.key, commandes: e.value.commandes, chiffre: e.value.chiffre))
        .toList()
      ..sort((a, b) => b.chiffre.compareTo(a.chiffre));

    return StatistiquesBoutique(
      encaisseCeMois: app.last + horsApp.last,
      encaisseMoisPrecedent: precedent,
      enSequestre: enSequestre,
      verse: verse,
      resteAEncaisser: reste,
      aVerifier: aVerifier,
      commandesEnCours: commandes.where((c) => c.statut == StatutCommande.enCours).length,
      demandesEnAttente: commandes.where((c) => c.statut == StatutCommande.enAttente).length,
      commandesLivrees: commandes.where((c) => c.statut == StatutCommande.livree).length,
      tauxAcceptation: acceptees + refusees == 0 ? null : acceptees / (acceptees + refusees),
      partApplication: totalAcquis == 0 ? null : totalApp / totalAcquis,
      parMois: [
        for (var i = 0; i < mois; i++)
          EncaissementMensuel(mois: debuts[i], dansApplication: app[i], horsApplication: horsApp[i]),
      ],
      meilleursProduits: meilleurs.take(5).toList(),
    );
  }
}
