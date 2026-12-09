import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../domain/enums/statut_cotisation.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_scaffold.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/member_avatar.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../application/tontine_providers.dart';
import '../widgets/current_tour_card.dart';
import '../widgets/dashboard_stats_grid.dart';
import '../widgets/pending_declarations_banner.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../notifications/presentation/widgets/bouton_notifications.dart';
import '../../../caisse_tontine/presentation/pages/cagnotte_page.dart' show EntreeCagnotte;

/// Tableau de bord de l'administratrice : vue d'ensemble de sa tontine
/// (montant distribué par tour, tour en cours, progression de la collecte,
/// déclarations en attente, membres actifs) et accès rapide à la collecte
/// et à l'ajout d'un membre. Aucune donnée n'est figée en dur : tout vient
/// des providers de la tontine, des noms, des tours et des cotisations
/// courants.
///
/// Téléphone : une colonne, « Ajouter un membre » en bouton flottant au
/// pouce. Ordinateur : le tour en cours et les chiffres à gauche, la
/// cagnotte et les membres à droite ; l'ajout passe dans l'en-tête, comme
/// une action de barre d'outils (un bouton flottant n'a pas de sens à la
/// souris). Changer de groupe et les réglages sont dans la barre latérale.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    FlashMessageListener.attach(ref, context);
    final tontineAsync = ref.watch(tontineProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final lateral = context.disposition.aNavigationLaterale;

    return AppScaffold(
      selectedNavIndex: 0,
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(tontineAsync.value?.nom ?? AppConstants.appName),
        actions: [
          if (lateral) ...[
            if (isAdmin)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: FilledButton.icon(
                  onPressed: () => context.go('${AppRouter.membresPath}/ajouter'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.ink,
                    shape: const StadiumBorder(),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_outlined, size: 20),
                  label: Text(context.l10n.homeAddMember),
                ),
              ),
          ] else ...[
            const BoutonNotifications(),
            IconButton(
              onPressed: () => context.go(AppRouter.groupesPath),
              tooltip: context.l10n.groupsSwitch,
              icon: const Icon(Icons.swap_horiz),
            ),
            IconButton(
              onPressed: () => context.go(AppRouter.reglagesPath),
              tooltip: context.l10n.navSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      floatingActionButton: !isAdmin || lateral
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.go('${AppRouter.membresPath}/ajouter'),
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.ink,
              elevation: 2,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              // « Ajouter » seul ne dit pas quoi : sur l'accueil, l'action
              // n'a pas de contexte implicite.
              label: Text(context.l10n.homeAddMember),
            ),
      body: tontineAsync.when(
        loading: () => LoadingView(message: context.l10n.homeLoading),
        error: (_, _) => ErrorView(
          message: context.l10n.homeLoadError,
          onRetry: () => ref.invalidate(tontineProvider),
        ),
        data: (tontine) => tontine == null
            ? ErrorView(message: context.l10n.errorNoTontine)
            : _Contenu(tontine: tontine),
      ),
    );
  }
}

class _Contenu extends ConsumerWidget {
  const _Contenu({required this.tontine});

  final Tontine tontine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final isAdmin = ref.watch(isAdminProvider);
    final membres = ref.watch(membresProvider).value ?? const <Membre>[];
    final noms = ref.watch(nomsProvider).value ?? const [];
    final tours = ref.watch(toursProvider).value ?? const [];
    final tourActuel = ref.watch(tourActuelProvider);
    final totalAttendu = ref.watch(totalAttenduTourActuelProvider);
    final totalCollecte = ref.watch(totalCollecteTourActuelProvider);
    final declarationsEnAttente = ref.watch(declarationsEnAttenteProvider);
    final cotisations = ref.watch(cotisationsProvider).value ?? const [];

    Membre? moi;
    final membreId = session?.profil?.membreId;
    if (membreId != null) {
      for (final candidat in membres) {
        if (candidat.id == membreId) {
          moi = candidat;
          break;
        }
      }
    }
    final prenom = moi != null ? moi.nomComplet.split(' ').first : '';
    final membresActifs = membres.where((m) => m.actif).toList(growable: false);
    final actifs = membresActifs.length;

    final cotisationsValidees =
        cotisations.where((c) => c.statut == StatutCotisation.validee);
    final paiementsATemps = cotisationsValidees.where((c) => c.penalite == 0).length;
    final paiementsEnRetard = cotisationsValidees.where((c) => c.penalite > 0).length;
    final toursRemis = tours.where((t) => t.statut == StatutTour.remis).length;

    final tour = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CurrentTourCard(
          tour: tourActuel,
          noms: noms,
          membres: membres,
          tourGenere: tours.isNotEmpty,
          totalCollecte: totalCollecte,
          totalAttendu: totalAttendu,
          onCollecter: !isAdmin || tourActuel == null
              ? null
              : () => context.go('${AppRouter.cotisationsPath}/${tourActuel.id}'),
          onPreparer: isAdmin ? () => context.go(AppRouter.membresPath) : null,
        ),
        PendingDeclarationsBanner(
          nombre: declarationsEnAttente.length,
          onTap: () => context.go(AppRouter.declarationsPath),
        ),
      ],
    );
    final chiffres = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: context.l10n.homeAtAGlance),
        DashboardStatsGrid(
          membresActifs: actifs,
          nomsAttribues: noms.length,
          nomsAttendus: tontine.nombreDeNoms,
          toursRemis: toursRemis,
          toursTotal: tours.length,
          paiementsATemps: paiementsATemps,
          paiementsEnRetard: paiementsEnRetard,
        ),
      ],
    );
    final groupe = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: context.l10n.navMembers,
          actionLabel: context.l10n.commonSeeAll,
          onAction: () => context.go(AppRouter.membresPath),
        ),
        AppCard(
          onTap: () => context.go(AppRouter.membresPath),
          child: Row(
            children: [
              if (membresActifs.isEmpty)
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.canvas, shape: BoxShape.circle),
                  child: const Icon(Icons.groups_rounded, color: AppColors.indigo, size: 20),
                )
              else
                _PileAvatars(membres: membresActifs),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  actifs == 0
                      ? context.l10n.homeNoActiveMembers
                      : context.l10n.homeActiveMembers(actifs),
                  style: AppTypography.body,
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.slate),
            ],
          ),
        ),
      ],
    );

    return ListeAdaptative(
      haut: AppSpacing.sm,
      // Marge basse élargie quand le bouton flottant « Ajouter un membre »
      // est là : il ne doit pas masquer la dernière carte.
      bas: isAdmin && context.disposition.estCompacte ? 96 : AppSpacing.xl,
      children: [
        Text(
          prenom.isEmpty ? context.l10n.homeHello : context.l10n.homeHelloName(prenom),
          style: AppTypography.screenTitle,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          isAdmin
              ? context.l10n.homeSubtitlePending(declarationsEnAttente.length)
              : context.l10n.homeSubtitleMember,
          style: AppTypography.secondary,
        ),
        const SizedBox(height: AppSpacing.lg),
        DeuxColonnes(
          principal: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [tour, const SizedBox(height: AppSpacing.xl), chiffres],
          ),
          lateral: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [const EntreeCagnotte(), const SizedBox(height: AppSpacing.xl), groupe],
          ),
        ),
      ],
    );
  }
}

/// Jusqu'à quatre avatars qui se chevauchent, puis « +N » : on voit qui
/// compose le groupe sans ouvrir la liste.
class _PileAvatars extends StatelessWidget {
  const _PileAvatars({required this.membres});

  final List<Membre> membres;

  static const _taille = 36.0;
  static const _decalage = 24.0;
  static const _maximum = 4;

  @override
  Widget build(BuildContext context) {
    final visibles = membres.take(_maximum).toList(growable: false);
    final reste = membres.length - visibles.length;
    final pastilles = [
      for (final membre in visibles) MemberAvatar(nomComplet: membre.nomComplet, size: _taille),
      if (reste > 0)
        Container(
          width: _taille,
          height: _taille,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.canvas, shape: BoxShape.circle),
          child: Text('+$reste', style: AppTypography.micro),
        ),
    ];
    return SizedBox(
      width: _taille + _decalage * (pastilles.length - 1),
      height: _taille,
      child: Stack(
        children: [
          for (var i = 0; i < pastilles.length; i++)
            Positioned(
              left: i * _decalage,
              // Liseré blanc : sépare les avatars qui se chevauchent.
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 2),
                ),
                child: pastilles[i],
              ),
            ),
        ],
      ),
    );
  }
}
