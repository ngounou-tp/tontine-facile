/// Une notification de la boîte de réception (table `notifications`,
/// écrite par les déclencheurs et la tâche quotidienne du serveur).
class NotificationApp {
  final String id;

  /// Type d'évènement (`nouvelleDemande`, `echeanceProche`, `penalite`…).
  /// Un type inconnu de cette version de l'app s'affiche de façon générique.
  final String type;
  final String? groupeId;
  final String? commandeId;

  /// Nom du produit ou du groupe concerné.
  final String? libelle;
  final int? montant;
  final DateTime? echeance;
  final DateTime creeLe;
  final DateTime? lueLe;

  const NotificationApp({
    required this.id,
    required this.type,
    required this.creeLe,
    this.groupeId,
    this.commandeId,
    this.libelle,
    this.montant,
    this.echeance,
    this.lueLe,
  });

  bool get lue => lueLe != null;

  /// Ouvre l'achat (côté client) plutôt que la commande (côté boutique).
  bool get pourClient => _typesClient.contains(type);

  static const _typesClient = {
    'demandeAcceptee',
    'demandeRefusee',
    'commandeAnnulee',
    'achatSolde',
    'remiseSignalee',
    'reponseProbleme',
    'paiementEnregistre',
    'paiementConteste',
    'paiementConfirme',
    'penalite',
    'penaliteLevee',
    'penaliteMaintenue',
    'reechelonnementPropose',
    'echeanceProche',
    'echeanceAujourdhui',
    'retard',
  };

  /// Évènement de la tontine (cagnotte, versement).
  bool get tontine => type.startsWith('versementTontine');

  NotificationApp marqueeLue(DateTime quand) => NotificationApp(
        id: id,
        type: type,
        creeLe: creeLe,
        groupeId: groupeId,
        commandeId: commandeId,
        libelle: libelle,
        montant: montant,
        echeance: echeance,
        lueLe: quand,
      );
}
