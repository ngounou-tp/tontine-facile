import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../widgets/auth_scaffold.dart';
import '../../application/auth_controller.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';

/// Écran d'accueil du compte fraîchement créé (sans groupe) : trois portes,
/// une phrase chacune — créer une tontine, ouvrir une boutique, ou rejoindre
/// un groupe avec un code. En pied, la voie de l'acheteur : le marché.
///
/// Landing par défaut de `AppRouter.redirect` tant qu'aucune de ces actions
/// n'a abouti (voir `AppRouter._isNoProfileDestination`). Vu une seule fois
/// par compte : il peut prendre le temps d'une entrée en cascade.
class ChoixParcoursPage extends ConsumerWidget {
  const ChoixParcoursPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AuthScaffold(
      titre: l10n.welcomeTitle(AppConstants.appName),
      sousTitre: l10n.welcomeSubtitle,
      // Acheter n'engage à rien : une porte discrète, à côté de la sortie,
      // plutôt qu'une quatrième grande carte qui ferait défiler l'écran.
      pied: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Tooltip(
            message: l10n.welcomeBuyDescription,
            child: TextButton.icon(
              onPressed: () => context.go(AppRouter.marchePath),
              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
              label: Text(l10n.welcomeBuyTitle),
            ),
          ),
          TextButton(
            onPressed: () => ref.read(authControllerProvider.notifier).deconnecter(),
            style: TextButton.styleFrom(foregroundColor: AppColors.slate),
            child: Text(l10n.commonSignOut),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideIn(
            index: 4,
            child: _OptionCard(
              icon: Icons.savings_rounded,
              degrade: const [Color(0xFFF8C866), AppColors.warning],
              title: l10n.welcomeCreateTitle,
              description: l10n.welcomeCreateDescription,
              onTap: () => context.go(AppRouter.creerTontinePath),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FadeSlideIn(
            index: 5,
            child: _OptionCard(
              icon: Icons.storefront_rounded,
              degrade: const [Color(0xFF3DBB85), AppColors.success],
              title: l10n.welcomeShopTitle,
              description: l10n.welcomeShopDescription,
              onTap: () => context.go(AppRouter.creerBoutiquePath),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FadeSlideIn(
            index: 6,
            child: _OptionCard(
              icon: Icons.qr_code_2_rounded,
              degrade: const [AppColors.indigoBright, AppColors.indigo],
              title: l10n.welcomeJoinTitle,
              description: l10n.welcomeJoinDescription,
              onTap: () => context.go(AppRouter.rejoindrePath),
            ),
          ),
        ],
      ),
    );
  }
}

/// Porte d'entrée : pastille d'icône en dégradé (la seule couleur forte de
/// la carte), titre, une phrase, flèche.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.degrade,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;

  /// Dégradé de la pastille, du clair au foncé.
  final List<Color> degrade;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: degrade),
                borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                boxShadow: [BoxShadow(color: degrade.last.withValues(alpha: 0.28), blurRadius: 12, offset: const Offset(0, 6))],
              ),
              child: Icon(icon, color: AppColors.surface, size: 24),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyStrong),
                  const SizedBox(height: 2),
                  Text(description, style: AppTypography.secondary),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.chevron_right_rounded, color: AppColors.slate, size: 22),
          ],
        ),
      ),
    );
  }
}
