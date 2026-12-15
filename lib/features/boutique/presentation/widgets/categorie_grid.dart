import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/selectable_tile.dart';

extension CategorieBoutiqueIcone on CategorieBoutique {
  IconData get icone => switch (this) {
    CategorieBoutique.electromenager => Icons.kitchen_outlined,
    CategorieBoutique.telephonie => Icons.smartphone_outlined,
    CategorieBoutique.modeBeaute => Icons.checkroom_outlined,
    CategorieBoutique.maison => Icons.chair_outlined,
    CategorieBoutique.alimentation => Icons.shopping_basket_outlined,
    CategorieBoutique.materiaux => Icons.construction_outlined,
    CategorieBoutique.services => Icons.handyman_outlined,
    CategorieBoutique.autre => Icons.category_outlined,
  };
}

/// Grille des catégories de boutique : deux colonnes de tuiles icône +
/// libellé, lisibles d'un coup d'œil (Wave : un choix = une image + un mot).
///
/// [CategorieGrid.multiple] : une boutique vend dans plusieurs catégories ;
/// chaque tuile s'ajoute ou se retire, la première choisie est marquée
/// « Principale ».
class CategorieGrid extends StatelessWidget {
  const CategorieGrid({required this.valeur, required this.onChanged, super.key}) : choisies = null;

  const CategorieGrid.multiple({required this.choisies, required this.onChanged, super.key}) : valeur = null;

  final CategorieBoutique? valeur;

  /// Choix multiple : les catégories choisies, la principale d'abord.
  final List<CategorieBoutique>? choisies;

  /// Choix simple : la catégorie touchée ; multiple : celle à ajouter ou
  /// retirer.
  final ValueChanged<CategorieBoutique> onChanged;

  bool _choisie(CategorieBoutique c) => choisies?.contains(c) ?? valeur == c;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, contraintes) {
        // Carte large : 3 colonnes (la grille tient en trois rangées, les mots
        // ne se coupent pas) ; étroite : 2.
        final colonnes = contraintes.maxWidth >= 480 ? 3 : 2;
        final largeur = (contraintes.maxWidth - AppSpacing.xs * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final categorie in CategorieBoutique.values)
              SizedBox(
                width: largeur,
                child: SelectableTile(
                  selected: _choisie(categorie),
                  showCheck: false,
                  onTap: () => onChanged(categorie),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      // Choisie : l'icône devient la coche, à la même place.
                      Icon(
                        _choisie(categorie) ? Icons.check_circle : categorie.icone,
                        size: 22,
                        color: _choisie(categorie) ? AppColors.ink : AppColors.slate,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          categorie.label(l10n),
                          style: AppTypography.secondary.copyWith(
                            color: AppColors.ink,
                            fontWeight: _choisie(categorie) ? FontWeight.w600 : FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // La principale : une étoile safran (le texte d'aide dit
                      // laquelle compte) — tient dans une tuile étroite.
                      if (choisies != null && choisies!.isNotEmpty && choisies!.first == categorie)
                        Tooltip(
                          message: l10n.shopCategoryMain,
                          child: Semantics(
                            label: l10n.shopCategoryMain,
                            child: const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
