import '../entities/boutique.dart';

/// Ce qui peut manquer à une boutique avant son ouverture : chaque écran
/// traduit ces codes dans la langue de l'app.
enum ErreurBoutique {
  nomTropCourt,
  villeManquante,
  descriptionTropLongue,
  titulaireManquant,
}

/// Règles d'une boutique, identiques aux contraintes du serveur
/// (`shop_profiles`, `shop_payout_accounts`). Les numéros sont déjà
/// garantis valides par [NumeroCameroun].
class ValidationBoutique {
  const ValidationBoutique();

  static const longueurMaxDescription = 280;

  List<ErreurBoutique> erreurs(Boutique boutique) => [
        if (boutique.nom.trim().length < 2) ErreurBoutique.nomTropCourt,
        if (boutique.ville.trim().length < 2) ErreurBoutique.villeManquante,
        if ((boutique.description?.length ?? 0) > longueurMaxDescription)
          ErreurBoutique.descriptionTropLongue,
        if (boutique.versement != null && boutique.versement!.titulaire.trim().length < 2)
          ErreurBoutique.titulaireManquant,
      ];

  /// Lève [ArgumentError] à la première règle non respectée.
  void valider(Boutique boutique) {
    final liste = erreurs(boutique);
    if (liste.isNotEmpty) throw ArgumentError.value(boutique.nom, 'boutique', liste.first.name);
  }
}
