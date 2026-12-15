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

/// Boutique d'un commerçant : son identité publique (nom, catégories, ville,
/// quartier, contact) et, si le bureau la consulte, son compte de versement.
class Boutique {
  /// Identifiant du groupe `commerce`.
  final String id;
  final String nom;

  /// Catégorie principale (la première de [categories]).
  final CategorieBoutique categorie;

  /// Autres catégories vendues, après la principale.
  final List<CategorieBoutique> autresCategories;
  final String ville;

  /// Quartier ou repère (« Akwa, face à la pharmacie »), facultatif.
  final String? quartier;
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
    this.autresCategories = const [],
    this.quartier,
    this.description,
    this.versement,
  });

  /// Toutes les catégories, la principale d'abord, sans doublon.
  List<CategorieBoutique> get categories => [categorie, ...autresCategories.where((c) => c != categorie).toSet()];
}
