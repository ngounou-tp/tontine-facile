import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../l10n/l10n.dart';
import '../../../marche/application/marche_providers.dart';

/// Hors production, au-dessus de chaque formulaire Mobile Money : l'argent
/// est-il simulé ou réel ? Le testeur le sait avant d'appuyer sur « Payer ».
/// Rien en production, rien tant que le serveur n'a pas répondu.
class BandeauModePaiement extends ConsumerWidget {
  const BandeauModePaiement({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etat = ref.watch(etatPaiementsProvider).value;
    return AnimatedSwitcher(
      duration: AppMotion.fast,
      switchInCurve: AppMotion.easeOut,
      child: etat == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              key: ValueKey(etat.fournisseur),
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _Encart(etat: etat),
            ),
    );
  }
}

class _Encart extends StatelessWidget {
  const _Encart({required this.etat});

  final EtatPaiements etat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (couleur, icone, titre, texte) = switch (etat) {
      EtatPaiements(fournisseur: FournisseurPaiements.simule) => (
          AppColors.indigo,
          Icons.science_outlined,
          l10n.paymentModeSimulatedTitle,
          l10n.paymentModeSimulatedBody,
        ),
      EtatPaiements(fournisseur: FournisseurPaiements.mesomb, joignable: true, enDirect: true) => (
          AppColors.warningInk,
          Icons.payments_outlined,
          l10n.paymentModeLiveTitle,
          l10n.paymentModeLiveBody,
        ),
      EtatPaiements(fournisseur: FournisseurPaiements.mesomb, joignable: true) => (
          AppColors.indigo,
          Icons.payments_outlined,
          l10n.paymentModeTestAppTitle,
          l10n.paymentModeTestAppBody,
        ),
      EtatPaiements(fournisseur: FournisseurPaiements.mesomb, code: 'provider_misconfigured') => (
          AppColors.danger,
          Icons.key_off_outlined,
          l10n.paymentModeMisconfiguredTitle,
          l10n.paymentModeMisconfiguredBody,
        ),
      EtatPaiements(fournisseur: FournisseurPaiements.mesomb) => (
          AppColors.danger,
          Icons.cloud_off_outlined,
          l10n.paymentModeUnreachableTitle,
          l10n.paymentModeUnreachableBody,
        ),
      _ => (
          AppColors.danger,
          Icons.block_outlined,
          l10n.paymentModeNoneTitle,
          l10n.paymentModeNoneBody,
        ),
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: couleur.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          border: Border.all(color: couleur.withValues(alpha: 0.22)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, color: couleur, size: 22),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titre, style: AppTypography.bodyStrong.copyWith(color: couleur)),
                  const SizedBox(height: AppSpacing.xxs / 2),
                  Text(texte, style: AppTypography.secondary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
