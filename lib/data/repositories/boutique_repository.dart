import '../../domain/entities/boutique.dart';

/// Boutique d'un groupe `commerce`. La création passe par
/// `GroupesRepository.creerBoutique`.
///
/// Les droits sont appliqués par le serveur : le compte de versement n'est
/// lu que par le bureau et n'est modifié que par le propriétaire.
abstract interface class BoutiqueRepository {
  /// `null` si le groupe n'est pas (ou plus) une boutique visible.
  Future<Boutique?> getBoutique(String groupeId);

  /// Même chose, mise à jour en direct (profil ou versement modifié).
  Stream<Boutique?> watchBoutique(String groupeId);

  /// Définit ou remplace le compte de versement (propriétaire seulement).
  Future<void> definirVersement(String groupeId, CompteVersement compte);
}
