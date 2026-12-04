import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';

/// En-tête d'un assistant en plusieurs étapes : jauge segmentée, puis
/// « Étape 2 sur 4 », titre et phrase d'explication.
///
/// Chaque segment se remplit (couleur) quand l'étape est atteinte ; le titre
/// change en fondu. Rien ne glisse : l'en-tête reste un repère fixe pendant
/// que le contenu, lui, change.
///
/// Sur un petit écran, un en-tête fixe complet mange la place du
/// formulaire : on peut alors fixer seulement [StepProgress] et laisser
/// [StepTitle] défiler avec le contenu de l'étape.
class StepHeader extends StatelessWidget {
  const StepHeader({required this.etape, required this.total, required this.titre, this.sousTitre, super.key});

  /// Étape courante, à partir de 0.
  final int etape;
  final int total;
  final String titre;
  final String? sousTitre;

  @override
  Widget build(BuildContext context) {
    final duree = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.medium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepProgress(etape: etape, total: total),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: duree,
          switchInCurve: AppMotion.easeOut,
          switchOutCurve: AppMotion.easeOut,
          layoutBuilder: (courant, precedents) =>
              Stack(alignment: Alignment.topLeft, children: [...precedents, ?courant]),
          child: StepTitle(key: ValueKey(etape), etape: etape, total: total, titre: titre, sousTitre: sousTitre),
        ),
      ],
    );
  }
}

/// Jauge segmentée d'un assistant : un segment par étape, rempli une fois
/// l'étape atteinte. Annonce « Étape n sur N » aux lecteurs d'écran.
class StepProgress extends StatelessWidget {
  const StepProgress({required this.etape, required this.total, super.key});

  /// Étape courante, à partir de 0.
  final int etape;
  final int total;

  @override
  Widget build(BuildContext context) {
    final duree = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.medium;
    return Semantics(
      container: true,
      label: context.l10n.createStepOf(etape + 1, total),
      child: Row(
        children: List.generate(total, (index) {
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index < total - 1 ? AppSpacing.xxs : 0),
              child: AnimatedContainer(
                duration: duree,
                curve: AppMotion.easeOut,
                height: 4,
                decoration: BoxDecoration(
                  color: index <= etape ? AppColors.indigo : AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// « Étape 2 sur 4 », titre de l'étape et phrase d'explication.
class StepTitle extends StatelessWidget {
  const StepTitle({required this.etape, required this.total, required this.titre, this.sousTitre, super.key});

  final int etape;
  final int total;
  final String titre;
  final String? sousTitre;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Déjà annoncé par la jauge : inutile de le lire deux fois.
        ExcludeSemantics(child: Text(context.l10n.createStepOf(etape + 1, total), style: AppTypography.micro)),
        const SizedBox(height: AppSpacing.xxs),
        Semantics(header: true, child: Text(titre, style: AppTypography.screenTitle)),
        if (sousTitre != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(sousTitre!, style: AppTypography.secondary),
        ],
      ],
    );
  }
}
