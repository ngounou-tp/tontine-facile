import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../app/theme.dart';
import '../../../../data/supabase/supabase_config.dart';
import '../../../../domain/entities/adhesion.dart';
import '../../../../domain/enums/type_groupe.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/tontine_logo.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../marche/application/marche_providers.dart';
import '../../../marche/presentation/widgets/marche_widgets.dart' show lancerAction;

/// Tous les groupes du compte, avec ses rôles dans chacun : on passe de
/// l'un à l'autre d'un geste, on en crée ou on en rejoint un nouveau.
class MesGroupesPage extends ConsumerWidget {
  const MesGroupesPage({super.key});

  Future<void> _choisir(BuildContext context, WidgetRef ref, Adhesion adhesion) async {
    try {
      await ref.read(authControllerProvider.notifier).choisirGroupe(adhesion.groupeId);
      if (context.mounted) context.go(AppRouter.rootPath);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sessionAsync = ref.watch(sessionProvider);
    final session = sessionAsync.value;
    final courant = session?.profil?.tontineId;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        // Barre latérale ou rail : la section y est déjà, pas de retour.
        automaticallyImplyLeading: !context.disposition.aNavigationLaterale,
        leading: context.disposition.aNavigationLaterale
            ? null
            : IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.go(AppRouter.rootPath),
        ),
        title: Text(l10n.groupsTitle),
      ),
      body: SafeArea(
        child: sessionAsync.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: messageErreurAuth(error),
            onRetry: () => ref.invalidate(sessionProvider),
          ),
          data: (_) => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(l10n.groupsSubtitle, style: AppTypography.secondary),
              const SizedBox(height: AppSpacing.md),
              for (final adhesion in session?.adhesions ?? const <Adhesion>[]) ...[
                _CarteGroupe(
                  adhesion: adhesion,
                  courant: adhesion.groupeId == courant,
                  onTap: () => _choisir(context, ref, adhesion),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.groupsCreateSection),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _Action(
                      icon: Icons.savings_outlined,
                      teinte: AppColors.warning,
                      encre: AppColors.warningInk,
                      label: l10n.welcomeCreateTitle,
                      onTap: () => context.go(AppRouter.creerTontinePath),
                    ),
                    const Divider(indent: AppSpacing.md + 36 + AppSpacing.sm),
                    _Action(
                      icon: Icons.storefront_outlined,
                      teinte: AppColors.success,
                      encre: AppColors.success,
                      label: l10n.groupsOpenShop,
                      onTap: () => context.go(AppRouter.creerBoutiquePath),
                    ),
                    const Divider(indent: AppSpacing.md + 36 + AppSpacing.sm),
                    _Action(
                      icon: Icons.qr_code_2_outlined,
                      teinte: AppColors.indigo,
                      encre: AppColors.indigo,
                      label: l10n.groupsJoinWithCode,
                      onTap: () => context.go(AppRouter.rejoindrePath),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: l10n.groupsMarketSection),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _Action(
                      icon: Icons.shopping_bag_outlined,
                      teinte: AppColors.indigo,
                      encre: AppColors.indigo,
                      label: l10n.groupsExploreMarket,
                      onTap: () => context.push(AppRouter.marchePath),
                    ),
                    const Divider(indent: AppSpacing.md + 36 + AppSpacing.sm),
                    _Action(
                      icon: Icons.receipt_long_outlined,
                      teinte: AppColors.success,
                      encre: AppColors.success,
                      label: l10n.purchasesTitle,
                      onTap: () => context.push(AppRouter.achatsPath),
                    ),
                  ],
                ),
              ),
              if (!SupabaseConfig.estProduction) ...[
                const SizedBox(height: AppSpacing.lg),
                const _DonneesDemo(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteGroupe extends StatelessWidget {
  const _CarteGroupe({required this.adhesion, required this.courant, required this.onTap});

  final Adhesion adhesion;
  final bool courant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roles = adhesion.roles.toList()..sort((a, b) => a.index.compareTo(b.index));
    return Semantics(
      selected: courant,
      button: true,
      child: AppCard(
        onTap: onTap,
        borderColor: courant ? AppColors.indigo : null,
        child: Row(
          children: [
            if (adhesion.type == TypeGroupe.commerce)
              Monogram(nom: adhesion.nomGroupe, size: 40)
            else
              const TontineLogo(size: 40),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(adhesion.nomGroupe, style: AppTypography.bodyStrong, overflow: TextOverflow.ellipsis),
                  Text(
                    [adhesion.type.label(l10n), ...roles.map((role) => role.label(l10n))].join(' · '),
                    style: AppTypography.secondary,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (courant)
              AppPill(label: l10n.groupsCurrent, tone: AppTone.info)
            else
              const Icon(Icons.chevron_right, color: AppColors.slate),
          ],
        ),
      ),
    );
  }
}

/// Projet de développement seulement : recrée un monde de démonstration
/// complet (tontines, boutiques, produits, achats, paiements) autour du
/// compte connecté.
class _DonneesDemo extends ConsumerWidget {
  const _DonneesDemo();

  Future<void> _charger(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.demoLoad,
      message: l10n.demoLoadMessage,
      libelleConfirmation: l10n.demoLoadConfirm,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(context, ref, (depot) => depot.chargerDonneesDemo(), succes: l10n.demoLoaded);
    if (fait) ref.invalidate(sessionProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return AppCard(
      borderColor: AppColors.warning.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined, color: AppColors.warningInk),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(l10n.demoTitle, style: AppTypography.bodyStrong)),
            ],
          ),
          const SizedBox(height: 2),
          Text(l10n.demoDescription, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.demoLoad,
            icon: Icons.auto_awesome_outlined,
            variant: AppButtonVariant.secondary,
            busy: occupe,
            onPressed: occupe ? null : () => _charger(context, ref),
          ),
        ],
      ),
    );
  }
}

/// Ligne d'action compacte (Linear) : icône teintée, libellé, chevron.
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.teinte,
    required this.encre,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color teinte;
  final Color encre;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: teinte.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
              ),
              child: Icon(icon, color: encre, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(label, style: AppTypography.bodyStrong)),
            const Icon(Icons.chevron_right, color: AppColors.slate),
          ],
        ),
      ),
    );
  }
}
