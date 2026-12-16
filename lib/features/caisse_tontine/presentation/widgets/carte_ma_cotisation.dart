import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../espace_membre/application/espace_membre_providers.dart';

/// « Ma cotisation » en tête de l'accueil : ce qui reste à payer pour le tour
/// en cours, et le bouton pour payer tout de suite par Mobile Money. Absente
/// quand tout est payé (ou une déclaration attend sa validation) : elle
/// revient au tour suivant.
class CarteMaCotisation extends ConsumerWidget {
  const CarteMaCotisation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tour = ref.watch(tourActuelProvider);
    final aPayer = ref.watch(mesSituationsTourActuelProvider).where((s) => s.peutDeclarer).toList();
    if (tour == null || aPayer.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in aPayer.indexed) ...[
            if (i > 0) const Divider(height: AppSpacing.lg),
            LayoutBuilder(
              builder: (context, contraintes) {
                final reste = s.montantDu - s.montantVerse;
                final texte = Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.accentSoft,
                      child: Icon(Icons.account_balance_wallet_outlined, color: AppColors.warningInk),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            aPayer.length > 1 ? '${l10n.homeMyContribution} · ${s.nom.libelle}' : l10n.homeMyContribution,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(color: AppColors.slate),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(formatAmount(reste), style: AppTypography.amountInline.copyWith(fontSize: 22, fontWeight: FontWeight.w800)),
                          ),
                          Text(
                            l10n.homeMyShareLeft(formatAmount(reste), tour.position),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.secondary.copyWith(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
                final payer = AppButton(
                  label: l10n.homePayMine,
                  icon: Icons.phone_iphone_rounded,
                  onPressed: () => context.push(AppRouter.cotiserPath(s.nom.id)),
                );
                final declarer = TextButton(
                  onPressed: () => context.push('${AppRouter.espaceMembrePath}/declarer/${s.nom.id}'),
                  child: Text(l10n.homeDeclareOther, maxLines: 1, overflow: TextOverflow.ellipsis),
                );
                // Large : le texte à gauche, les actions à droite.
                if (contraintes.maxWidth >= 640) {
                  return Row(
                    children: [
                      Expanded(child: texte),
                      const SizedBox(width: AppSpacing.md),
                      declarer,
                      const SizedBox(width: AppSpacing.xs),
                      SizedBox(width: 240, child: payer),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [texte, const SizedBox(height: AppSpacing.sm), payer, declarer],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
