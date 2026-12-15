import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/monogram.dart';
import 'categorie_grid.dart';

/// Carte d'identité d'une boutique, sur fond encre : monogramme, nom,
/// catégorie · ville et contact.
///
/// Sert d'aperçu en direct pendant l'ouverture (les champs vides montrent
/// des textes d'exemple estompés) puis d'en-tête de la boutique. Même
/// carte aux deux endroits : ce que le commerçant compose est exactement
/// ce qu'il retrouve ensuite.
class BoutiqueCarte extends StatelessWidget {
  const BoutiqueCarte({required this.nom, this.categorie, this.ville = '', this.telephone, this.etiquette, this.contour = false, super.key});

  /// Filet clair autour de la carte, quand elle est posée sur la nuit.
  final bool contour;

  final String nom;
  final CategorieBoutique? categorie;
  final String ville;
  final NumeroCameroun? telephone;

  /// Mention discrète en haut à droite (rôle du compte dans la boutique).
  final String? etiquette;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nomAffiche = nom.trim().isEmpty ? l10n.shopFieldNameHint : nom.trim();
    final details = [
      categorie?.label(l10n) ?? l10n.shopFieldCategory,
      if (ville.trim().isNotEmpty) ville.trim(),
    ].join(' · ');
    final duree = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.fast;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius + 4),
        border: contour ? Border.all(color: Colors.white.withValues(alpha: 0.16)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Monogram(nom: nom, size: 52),
              const SizedBox(width: AppSpacing.sm),
              const Spacer(),
              if (etiquette != null)
                // Flexible : en grand texte sur un petit écran, l'étiquette
                // se tronque au lieu de déborder de la carte.
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      etiquette!,
                      style: AppTypography.micro.copyWith(color: AppColors.surface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AnimatedDefaultTextStyle(
            duration: duree,
            curve: AppMotion.easeOut,
            style: AppTypography.screenTitle.copyWith(
              color: nom.trim().isEmpty ? AppColors.onInkMuted.withValues(alpha: 0.45) : AppColors.surface,
            ),
            child: Text(nomAffiche, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: [
              if (categorie != null) ...[
                Icon(categorie!.icone, size: 16, color: AppColors.accent),
                const SizedBox(width: AppSpacing.xxs),
              ],
              Expanded(
                child: Text(
                  details,
                  style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (telephone != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(height: 1, color: AppColors.surface.withValues(alpha: 0.12)),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.call_outlined, size: 16, color: AppColors.onInkMuted),
                const SizedBox(width: AppSpacing.xs),
                // Un numéro ne se tronque pas : il passe à la ligne s'il le faut.
                Flexible(
                  child: Text(
                    '+237 ${telephone!.affiche}',
                    style: AppTypography.secondary.copyWith(
                      color: AppColors.surface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
