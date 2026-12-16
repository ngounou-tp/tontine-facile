import '../enums/operateur_mobile_money.dart';

/// Argent de la tontine passé par l'application (migration
/// `20261207120100_tontine_mobile_money.sql`) : cotisations payées par
/// Mobile Money, cagnotte de chaque tour, versements au bénéficiaire.

/// Où en est un paiement Mobile Money lancé depuis l'application.
enum StatutSuiviPaiement {
  /// Le payeur n'a pas encore validé sur son téléphone.
  enCours,

  /// Confirmé : la cotisation est inscrite.
  reussi,

  /// Refusé ou annulé : rien n'est inscrit.
  echoue;

  static StatutSuiviPaiement fromId(String? id) => switch (id) {
        'reussi' => reussi,
        'echoue' => echoue,
        _ => enCours,
      };
}

enum StatutVersementTontine {
  /// Préparé par le bureau, attend une seconde validation.
  enAttente('enAttente'),
  verse('verse'),
  annule('annule');

  const StatutVersementTontine(this.id);

  final String id;

  static StatutVersementTontine fromId(String id) => values.firstWhere((s) => s.id == id, orElse: () => annule);
}

/// Versement de la cagnotte d'un tour à un détenteur du nom.
class VersementTontine {
  final String id;
  final String tourId;
  final String beneficiaireMembreId;
  final int montant;
  final OperateurMobileMoney operateur;
  final String telephone;
  final StatutVersementTontine statut;

  /// Compte du membre du bureau qui l'a préparé (ne peut pas l'approuver).
  final String demandePar;
  final String? approuvePar;
  final String? reference;
  final DateTime creeLe;
  final DateTime? decideLe;

  const VersementTontine({
    required this.id,
    required this.tourId,
    required this.beneficiaireMembreId,
    required this.montant,
    required this.operateur,
    required this.telephone,
    required this.statut,
    required this.demandePar,
    required this.creeLe,
    this.approuvePar,
    this.reference,
    this.decideLe,
  });

  /// Peut-il être approuvé par [uid] ? Un SECOND membre du bureau (pas celui
  /// qui l'a préparé), ou le bénéficiaire lui-même. Le serveur le vérifie.
  bool approuvablePar({required String uid, required bool gestionnaire, required String? uidBeneficiaire}) =>
      statut == StatutVersementTontine.enAttente &&
      ((gestionnaire && uid != demandePar) || uid == uidBeneficiaire);
}

/// Cagnotte d'un tour : encaissé dans l'application, versé, en attente.
class CagnotteTour {
  final String tourId;
  final int collecte;
  final int verse;
  final int enAttente;

  const CagnotteTour({required this.tourId, required this.collecte, required this.verse, required this.enAttente});

  /// Encore disponible pour un versement.
  int get disponible => collecte - verse - enAttente;
}

/// Numéro sur lequel un membre reçoit sa cagnotte.
class NumeroVersement {
  final OperateurMobileMoney operateur;
  final String telephone;

  const NumeroVersement({required this.operateur, required this.telephone});
}
