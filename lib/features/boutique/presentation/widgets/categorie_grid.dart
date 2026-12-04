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
class CategorieGrid extends StatelessWidget {
  const CategorieGrid({required this.valeur, required this.onChanged, super.key});

  final CategorieBoutique? valeur;
  final ValueChanged<CategorieBoutique> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, contraintes) {
        const colonnes = 2;
        final largeur = (contraintes.maxWidth - AppSpacing.xs * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final categorie in CategorieBoutique.values)
              SizedBox(
                width: largeur,
                child: SelectableTile(
                  selected: valeur == categorie,
                  showCheck: false,
                  onTap: () => onChanged(categorie),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      // Choisie : l'icône devient la coche, à la même place.
                      Icon(
                        valeur == categorie ? Icons.check_circle : categorie.icone,
                        size: 22,
                        color: valeur == categorie ? AppColors.indigo : AppColors.slate,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          categorie.label(l10n),
                          style: AppTypography.secondary.copyWith(
                            color: AppColors.ink,
                            fontWeight: valeur == categorie ? FontWeight.w600 : FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
