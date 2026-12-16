import '../../domain/entities/caisse_tontine.dart';
import '../../domain/entities/marche.dart' show ResultatPaiement;
import '../../domain/enums/operateur_mobile_money.dart';
import '../../domain/value_objects/numero_cameroun.dart';

/// Argent de la tontine qui passe par l'application : cotiser par Mobile
/// Money, cagnotte de chaque tour, versement au bénéficiaire avec deux
/// validations. Les règles sont appliquées par le serveur (fonctions SQL et
/// Edge Function `tontine-payments`).
abstract interface class CaisseTontineRepository {
  /// Paie la part d'un nom pour un tour : cotisation validée d'office.
  Future<ResultatPaiement> cotiser({
    required String tourId,
    required String nomId,
    required int montant,
    required OperateurMobileMoney operateur,
    required NumeroCameroun telephone,
    required String cleIdempotence,
  });

  /// Où en est le paiement de clé [cleIdempotence] (lancé par ce compte) :
  /// le serveur interroge le fournisseur et inscrit la cotisation dès la
  /// confirmation, sans attendre la réconciliation planifiée.
  Future<StatutSuiviPaiement> suivrePaiement(String cleIdempotence);

  /// Cagnotte de chaque tour du groupe.
  Future<List<CagnotteTour>> cagnottes(String groupeId);

  /// Versements du groupe, en direct.
  Stream<List<VersementTontine>> watchVersements(String groupeId);

  /// Numéro de versement du compte connecté dans ce groupe.
  Future<NumeroVersement?> monNumero(String groupeId, String uid);

  /// Enregistre (ou retire, si [numero] est `null`) son propre numéro.
  Future<void> definirMonNumero(String groupeId, NumeroVersement? numero);

  /// Bureau : prépare le versement de la cagnotte du tour (une ligne par
  /// détenteur du nom). Renvoie le nombre de versements créés.
  Future<int> preparerVersement(String tourId);

  Future<void> annulerVersement(String versementId);

  /// Seconde validation : envoie l'argent.
  Future<void> approuverVersement(String versementId);
}
