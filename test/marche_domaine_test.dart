import 'package:flutter_test/flutter_test.dart';
import 'package:tontinefacile/domain/entities/marche.dart';
import 'package:tontinefacile/domain/services/statistiques_boutique.dart';

PaiementCommande paiement(
  int montant, {
  StatutPaiementCommande statut = StatutPaiementCommande.sequestre,
  ModePaiement mode = ModePaiement.application,
  DateTime? le,
}) {
  final date = le ?? DateTime(2026, 12, 1);
  return PaiementCommande(
    id: 'p$montant${statut.id}${date.month}',
    commandeId: 'c',
    montant: montant,
    mode: mode,
    statut: statut,
    datePaiement: date,
    creeLe: date,
  );
}

Commande commande({
  int total = 100000,
  int echeances = 4,
  PeriodiciteAchat periodicite = PeriodiciteAchat.mensuelle,
  StatutCommande statut = StatutCommande.enCours,
  DateTime? premiere,
  DateTime? remise,
  DateTime? decidee,
  String produit = 'Téléviseur',
  List<PaiementCommande> paiements = const [],
}) =>
    Commande(
      id: 'c',
      boutiqueId: 'b',
      produitId: 'p',
      nomClient: 'Awa',
      telephoneClient: '690000000',
      nomBoutique: 'Électro Akwa',
      telephoneBoutique: '677000000',
      nomProduit: produit,
      total: total,
      echeances: echeances,
      periodicite: periodicite,
      statut: statut,
      creeLe: DateTime(2026, 10, 1),
      decideeLe: decidee,
      premiereEcheance: premiere ?? DateTime(2026, 10, 31),
      remiseSignaleeLe: remise,
      paiements: paiements,
    );

void main() {
  group('plan de paiement', () {
    test("l'échéance est arrondie au franc supérieur, la dernière solde", () {
      final c = commande(total: 100001, echeances: 3);
      expect(c.plan.map((e) => e.montant), [33334, 33334, 33333]);
      expect(c.plan.fold(0, (t, e) => t + e.montant), 100001);
    });

    test('mensuel : un 31 devient le dernier jour des mois courts', () {
      final dates = commande(premiere: DateTime(2027, 1, 31), echeances: 3).plan.map((e) => e.date);
      expect(dates, [DateTime(2027, 1, 31), DateTime(2027, 2, 28), DateTime(2027, 3, 31)]);
    });

    test('hebdomadaire : une échéance tous les 7 jours', () {
      final dates = commande(periodicite: PeriodiciteAchat.hebdomadaire, premiere: DateTime(2026, 12, 28), echeances: 2).plan;
      expect(dates.last.date, DateTime(2027, 1, 4));
    });

    test('les paiements acquis couvrent les échéances dans l’ordre ; une déclaration en attente ne compte pas', () {
      final c = commande(paiements: [
        paiement(30000),
        paiement(10000, mode: ModePaiement.horsApplication, statut: StatutPaiementCommande.confirme),
        paiement(20000, mode: ModePaiement.horsApplication, statut: StatutPaiementCommande.enAttente),
        paiement(5000, mode: ModePaiement.horsApplication, statut: StatutPaiementCommande.conteste),
      ]);
      expect(c.paye, 40000);
      expect(c.enVerification, 20000);
      expect(c.reste, 60000);
      expect(c.payable, 40000, reason: 'la déclaration en attente ne peut pas être payée deux fois');
      expect(c.plan.first.payee, isTrue);
      expect(c.plan[1].couvert, 15000);
      expect(c.prochaineEcheance?.numero, 2);
    });

    test('le retard ne compte que les échéances passées et non couvertes', () {
      final c = commande(premiere: DateTime(2026, 10, 31), paiements: [paiement(25000)]);
      // Échéances : 31 oct. (payée), 30 nov., 31 déc., 31 janv.
      expect(c.retard(DateTime(2026, 12, 4)), 25000);
      expect(c.retard(DateTime(2026, 11, 30)), 0, reason: 'le jour même n’est pas un retard');
    });

    test('sans acceptation, pas de plan', () {
      final c = Commande(
        id: 'c',
        boutiqueId: 'b',
        produitId: 'p',
        nomClient: 'Awa',
        telephoneClient: '690000000',
        nomBoutique: 'B',
        telephoneBoutique: '677000000',
        nomProduit: 'P',
        total: 1000,
        echeances: 2,
        periodicite: PeriodiciteAchat.mensuelle,
        statut: StatutCommande.enAttente,
        creeLe: DateTime(2026),
      );
      expect(c.plan, isEmpty);
      expect(c.prochaineEcheance, isNull);
      expect(c.retard(DateTime(2027)), 0);
    });
  });

  group('séquestre', () {
    test('la boutique ne débloque que 7 jours après avoir signalé la remise', () {
      final c = commande(statut: StatutCommande.soldee, remise: DateTime(2026, 12, 1, 10));
      expect(c.liberableParBoutique(DateTime(2026, 12, 8, 9)), isFalse);
      expect(c.liberableParBoutique(DateTime(2026, 12, 8, 10)), isTrue);
      expect(commande(statut: StatutCommande.litige, remise: DateTime(2026, 1, 1)).liberableParBoutique(DateTime(2026, 12, 1)), isFalse);
      expect(commande(statut: StatutCommande.soldee).liberableParBoutique(DateTime(2030)), isFalse);
    });

    test('ce qui attend la boutique : demande, déclaration, remise, litige', () {
      expect(commande(statut: StatutCommande.enAttente).demandeActionBoutique, isTrue);
      expect(commande().demandeActionBoutique, isFalse);
      expect(
        commande(paiements: [paiement(1000, mode: ModePaiement.horsApplication, statut: StatutPaiementCommande.enAttente)])
            .demandeActionBoutique,
        isTrue,
      );
      expect(commande(statut: StatutCommande.soldee).demandeActionBoutique, isTrue);
      expect(commande(statut: StatutCommande.soldee, remise: DateTime(2026)).demandeActionBoutique, isFalse);
      expect(commande(statut: StatutCommande.litige).demandeActionBoutique, isTrue);
    });
  });

  group('statistiques de la boutique', () {
    final aujourdhui = DateTime(2026, 12, 4);

    test('encaissé par mois, dans et hors application, et tendance', () {
      final stats = StatistiquesBoutique.calculer([
        commande(paiements: [
          paiement(30000, le: DateTime(2026, 12, 2)),
          paiement(20000, mode: ModePaiement.horsApplication, statut: StatutPaiementCommande.confirme, le: DateTime(2026, 12, 3)),
          paiement(15000, le: DateTime(2026, 11, 10)),
          paiement(9999, statut: StatutPaiementCommande.rembourse, le: DateTime(2026, 12, 3)),
          paiement(7000, mode: ModePaiement.horsApplication, statut: StatutPaiementCommande.enAttente, le: DateTime(2026, 12, 3)),
        ]),
      ], aujourdhui: aujourdhui);

      expect(stats.parMois, hasLength(6));
      expect(stats.parMois.first.mois, DateTime(2026, 7));
      expect(stats.parMois.last.dansApplication, 30000);
      expect(stats.parMois.last.horsApplication, 20000);
      expect(stats.encaisseCeMois, 50000);
      expect(stats.encaisseMoisPrecedent, 15000);
      expect(stats.enSequestre, 45000);
      expect(stats.aVerifier, 1);
      expect(stats.resteAEncaisser, 100000 - 65000);
      expect(stats.partApplication, closeTo(45000 / 65000, 1e-9));
    });

    test('taux d’acceptation et meilleurs produits', () {
      final stats = StatistiquesBoutique.calculer([
        commande(produit: 'Téléviseur', decidee: DateTime(2026, 11), paiements: [paiement(50000)]),
        commande(produit: 'Téléviseur', statut: StatutCommande.livree, decidee: DateTime(2026, 11), paiements: [
          paiement(100000, statut: StatutPaiementCommande.verse),
        ]),
        commande(produit: 'Ventilateur', decidee: DateTime(2026, 11), paiements: [paiement(10000)]),
        commande(produit: 'Fer à repasser', statut: StatutCommande.refusee, decidee: DateTime(2026, 11)),
        commande(produit: 'Fer à repasser', statut: StatutCommande.enAttente),
      ], aujourdhui: aujourdhui);

      expect(stats.tauxAcceptation, 0.75);
      expect(stats.verse, 100000);
      expect(stats.commandesLivrees, 1);
      expect(stats.demandesEnAttente, 1);
      expect(stats.meilleursProduits.map((p) => p.nom), ['Téléviseur', 'Ventilateur']);
      expect(stats.meilleursProduits.first.commandes, 2);
      expect(stats.meilleursProduits.first.chiffre, 150000);
    });

    test('aucune commande : des zéros, pas de division par zéro', () {
      final stats = StatistiquesBoutique.calculer(const [], aujourdhui: aujourdhui);
      expect(stats.encaisseCeMois, 0);
      expect(stats.tauxAcceptation, isNull);
      expect(stats.partApplication, isNull);
      expect(stats.meilleursProduits, isEmpty);
    });
  });

  group('acompte et rééchelonnement', () {
    test("l'acompte tombe à la première date, les échéances une période plus tard", () {
      final plan = calculerPlan(
        total: 100000,
        echeances: 3,
        periodicite: PeriodiciteAchat.mensuelle,
        premiere: DateTime(2027, 1, 15),
        paye: 0,
        acompte: 25000,
      );
      expect(plan.map((e) => e.montant), [25000, 25000, 25000, 25000]);
      expect(plan.first.acompte, isTrue);
      expect(plan.skip(1).any((e) => e.acompte), isFalse);
      expect(plan.map((e) => e.numero), [1, 2, 3, 4]);
      expect(plan[1].date, DateTime(2027, 2, 15));
      expect(plan.last.date, DateTime(2027, 4, 15));
    });

    test("le reste financé est réparti à l'unité, les premières échéances portant l'unité de plus", () {
      final plan = calculerPlan(
        total: 10002,
        echeances: 3,
        periodicite: PeriodiciteAchat.hebdomadaire,
        premiere: DateTime(2027, 1, 4),
        paye: 0,
        acompte: 1000,
      );
      expect(plan.map((e) => e.montant), [1000, 3001, 3001, 3000]);
      expect(plan.fold(0, (t, e) => t + e.montant), 10002);
    });

    test("les paiements couvrent d'abord l'acompte", () {
      final plan = calculerPlan(
        total: 100000,
        echeances: 3,
        periodicite: PeriodiciteAchat.mensuelle,
        premiere: DateTime(2027, 1, 15),
        paye: 30000,
        acompte: 25000,
      );
      expect(plan.first.payee, isTrue);
      expect(plan[1].couvert, 5000);
      expect(plan[1].reste, 20000);
    });

    test('après rééchelonnement : le reste dû repart de la nouvelle date, sans acompte', () {
      final plan = calculerPlan(
        total: 100000,
        echeances: 2,
        periodicite: PeriodiciteAchat.mensuelle,
        premiere: DateTime(2027, 3, 1),
        paye: 40000,
        acompte: 25000,
        base: 40000,
        reechelonne: true,
      );
      expect(plan.map((e) => e.montant), [30000, 30000]);
      expect(plan.any((e) => e.acompte), isFalse);
      expect(plan.first.date, DateTime(2027, 3, 1));
      expect(plan.every((e) => e.couvert == 0), isTrue, reason: 'les paiements antérieurs sont dans la base');
    });

    test('sans première date ou sans échéance, pas de plan', () {
      expect(
        calculerPlan(total: 1000, echeances: 0, periodicite: PeriodiciteAchat.mensuelle, premiere: DateTime(2027), paye: 0),
        isEmpty,
      );
      expect(
        calculerPlan(total: 1000, echeances: 2, periodicite: PeriodiciteAchat.mensuelle, premiere: null, paye: 0),
        isEmpty,
      );
    });
  });

  group("répartition en cas d'abandon", () {
    test('remboursement intégral : le séquestre revient au client, la boutique rend le hors-application', () {
      final r = RepartitionAbandon.calculer(
        politique: PolitiqueAnnulation.remboursementIntegral,
        pourcentage: 10,
        sequestre: 30000,
        horsApplication: 20000,
      );
      expect((r.retenue, r.rembourse, r.remboursementDu, r.avoir), (0, 30000, 20000, 0));
    });

    test('moins des frais : les frais sont pris sur le séquestre en priorité', () {
      final r = RepartitionAbandon.calculer(
        politique: PolitiqueAnnulation.remboursementMoinsFrais,
        pourcentage: 10,
        sequestre: 30000,
        horsApplication: 20000,
      );
      // Frais : 10 % de 50 000 = 5 000, retenus sur le séquestre.
      expect((r.retenue, r.rembourse, r.remboursementDu, r.avoir), (5000, 25000, 20000, 0));
    });

    test('moins des frais : séquestre insuffisant, le reste des frais est déduit du hors-application', () {
      final r = RepartitionAbandon.calculer(
        politique: PolitiqueAnnulation.remboursementMoinsFrais,
        pourcentage: 20,
        sequestre: 2000,
        horsApplication: 48000,
      );
      // Frais : 10 000 ; 2 000 retenus, 8 000 gardés sur les 48 000 payés en main propre.
      expect((r.retenue, r.rembourse, r.remboursementDu, r.avoir), (2000, 0, 40000, 0));
    });

    test('avoir : la boutique garde tout, le client a un avoir du montant payé', () {
      final r = RepartitionAbandon.calculer(
        politique: PolitiqueAnnulation.avoir,
        pourcentage: 0,
        sequestre: 30000,
        horsApplication: 20000,
      );
      expect((r.retenue, r.rembourse, r.remboursementDu, r.avoir), (30000, 0, 0, 50000));
    });

    test('rien payé : rien à répartir', () {
      for (final politique in PolitiqueAnnulation.values) {
        final r = RepartitionAbandon.calculer(politique: politique, pourcentage: 15, sequestre: 0, horsApplication: 0);
        expect((r.retenue, r.rembourse, r.remboursementDu, r.avoir), (0, 0, 0, 0), reason: politique.id);
      }
    });
  });
}
