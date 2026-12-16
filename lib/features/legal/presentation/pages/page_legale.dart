import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/aurora.dart';

enum DocumentLegal { confidentialite, conditions }

/// Politique de confidentialité et conditions d'utilisation : ouvertes à
/// tous, avec ou sans compte (lien du pied de la page d'accueil, de
/// l'inscription et des réglages). Une colonne de lecture, des sections
/// numérotées, la date de mise à jour.
class PageLegale extends StatelessWidget {
  const PageLegale({required this.document, super.key});

  final DocumentLegal document;

  /// À changer avec le texte.
  static final miseAJour = DateTime(2026, 12, 16);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (titre, intro, sections) = switch (document) {
      DocumentLegal.confidentialite => (
          l10n.legalPrivacyTitle,
          l10n.legalPrivacyIntro,
          [
            (l10n.legalPrivacy1Title, l10n.legalPrivacy1Body),
            (l10n.legalPrivacy2Title, l10n.legalPrivacy2Body),
            (l10n.legalPrivacy3Title, l10n.legalPrivacy3Body),
            (l10n.legalPrivacy4Title, l10n.legalPrivacy4Body),
            (l10n.legalPrivacy5Title, l10n.legalPrivacy5Body),
            (l10n.legalPrivacy6Title, l10n.legalPrivacy6Body),
          ],
        ),
      DocumentLegal.conditions => (
          l10n.legalTermsTitle,
          l10n.legalTermsIntro,
          [
            (l10n.legalTerms1Title, l10n.legalTerms1Body),
            (l10n.legalTerms2Title, l10n.legalTerms2Body),
            (l10n.legalTerms3Title, l10n.legalTerms3Body),
            (l10n.legalTerms4Title, l10n.legalTerms4Body),
            (l10n.legalTerms5Title, l10n.legalTerms5Body),
            (l10n.legalTerms6Title, l10n.legalTerms6Body),
            (l10n.legalTerms7Title, l10n.legalTerms7Body),
            (l10n.legalTerms8Title, l10n.legalTerms8Body),
            (l10n.legalTerms9Title, l10n.legalTerms9Body),
          ],
        ),
    };
    final autre = document == DocumentLegal.confidentialite ? DocumentLegal.conditions : DocumentLegal.confidentialite;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(titre, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          tooltip: l10n.commonBack,
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.rootPath),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppLayout.readingMax),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xxl),
              children: [
                Text(titre, style: AppTypography.pageTitle),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.legalUpdated(formatDate(miseAJour)), style: AppTypography.secondary),
                const SizedBox(height: AppSpacing.lg),
                Text(intro, style: AppTypography.body.copyWith(height: 1.55)),
                for (final (i, (titreSection, corps)) in sections.indexed) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('${i + 1}. $titreSection', style: AppTypography.sectionTitle),
                  const SizedBox(height: AppSpacing.xs),
                  Text(corps, style: AppTypography.body.copyWith(height: 1.55)),
                ],
                const SizedBox(height: AppSpacing.xl),
                const Divider(color: AppColors.line),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.pushReplacement(cheminLegal(autre)),
                    icon: const Icon(Icons.description_outlined, size: 18),
                    label: Text(autre == DocumentLegal.conditions ? l10n.legalTermsLink : l10n.legalPrivacyLink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String cheminLegal(DocumentLegal document) =>
    document == DocumentLegal.confidentialite ? AppRouter.confidentialitePath : AppRouter.conditionsPath;

/// Les deux liens légaux, côte à côte (pied de page, inscription, réglages).
class LiensLegaux extends StatelessWidget {
  const LiensLegaux({this.alignement = WrapAlignment.center, super.key});

  final WrapAlignment alignement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: alignement,
      spacing: AppSpacing.xs,
      children: [
        TextButton(onPressed: () => context.push(AppRouter.conditionsPath), child: Text(l10n.legalTermsLink)),
        TextButton(onPressed: () => context.push(AppRouter.confidentialitePath), child: Text(l10n.legalPrivacyLink)),
      ],
    );
  }
}

/// Adresse inconnue : une page de la marque plutôt que l'erreur brute du
/// routeur, et un chemin de retour.
class PageIntrouvable extends StatelessWidget {
  const PageIntrouvable({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(AppSpacing.lg)),
                    child: const Icon(Icons.explore_off_outlined, size: 34, color: AppColors.indigo),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.notFoundTitle, style: AppTypography.pageTitle, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.notFoundBody, style: AppTypography.secondary, textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.lg),
                  FilledButton.icon(
                    onPressed: () => context.go(AppRouter.rootPath),
                    icon: const Icon(Icons.home_outlined),
                    label: Text(l10n.notFoundHome),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
