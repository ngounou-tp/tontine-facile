import '../enums/role_membre.dart';
import '../enums/type_groupe.dart';

/// Groupe courant du compte connecté : le groupe affiché par l'app et la
/// fiche membre qui le représente dans ce groupe.
///
/// [tontineId] est l'identifiant du groupe, quelle que soit sa nature (nom
/// conservé pour les écrans de tontine, qui l'utilisent partout).
class Profil {
  final String uid;
  final String tontineId;
  final String membreId;
  final Set<RoleMembre> roles;
  final TypeGroupe type;

  const Profil({
    required this.uid,
    required this.tontineId,
    required this.membreId,
    this.roles = const {RoleMembre.membre},
    this.type = TypeGroupe.tontine,
  });

  /// Identifiant du groupe affiché, quelle que soit sa nature.
  String get groupeId => tontineId;

  bool get estGestionnaire => roles.any(RoleMembre.bureau.contains);

  bool get estProprietaire => roles.contains(RoleMembre.proprietaire);

  bool get estBoutique => type == TypeGroupe.commerce;
}
