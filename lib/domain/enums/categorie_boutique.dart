/// Ce que vend une boutique : sert à la présenter à ses clients et, plus
/// tard, à proposer des plans de cotisation adaptés.
///
/// [id] est la valeur stockée côté serveur (`shop_profiles.category`).
enum CategorieBoutique {
  electromenager('electromenager'),
  telephonie('telephonie'),
  modeBeaute('mode_beaute'),
  maison('maison'),
  alimentation('alimentation'),
  materiaux('materiaux'),
  services('services'),
  autre('autre');

  const CategorieBoutique(this.id);

  final String id;

  static CategorieBoutique fromId(String id) => values.firstWhere(
        (categorie) => categorie.id == id,
        orElse: () => CategorieBoutique.autre,
      );
}
