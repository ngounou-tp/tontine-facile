import '../enums/categorie_boutique.dart';
import '../enums/operateur_mobile_money.dart';
import '../value_objects/numero_cameroun.dart';

/// Compte Mobile Money sur lequel la boutique reçoit l'argent de ses
/// clients. Visible du bureau seulement ; modifiable par le propriétaire.
class CompteVersement {
  final OperateurMobileMoney operateur;
  final NumeroCameroun numero;
  final String titulaire;

  const CompteVersement({
    required this.operateur,
    required this.numero,
    required this.titulaire,
  });
}

/// Boutique d'un commerçant : son identité publique (nom, catégorie, ville,
/// contact) et, si le bureau la consulte, son compte de versement.
class Boutique {
  /// Identifiant du groupe `commerce`.
  final String id;
  final String nom;
  final CategorieBoutique categorie;
  final String ville;
  final NumeroCameroun telephoneContact;
  final String? description;

  /// `null` tant que le propriétaire ne l'a pas renseigné, ou pour un
  /// membre qui n'a pas le droit de le voir.
  final CompteVersement? versement;

  const Boutique({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.ville,
    required this.telephoneContact,
    this.description,
    this.versement,
  });
}
