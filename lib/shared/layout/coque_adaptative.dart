import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/constants/app_constants.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/notifications/application/notifications_providers.dart';
import '../../l10n/domain_labels.dart';
import '../../l10n/l10n.dart';
import '../widgets/aurora.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/monogram.dart';
import '../widgets/tontine_logo.dart';
import 'disposition.dart';
import 'sections.dart';

/// Cadre de l'application connectée, choisi selon la largeur :
///
/// * téléphone : la barre d'onglets en bas, écrite pour la plateforme
///   (barre iOS translucide, barre Material 3 à pilule sur Android), sur tous
///   les écrans d'un onglet sauf les formulaires ;
/// * tablette : rail de navigation à gauche ;
/// * ordinateur et web : barre latérale complète (Linear, Stripe), le groupe
///   affiché en tête, les écrans de lecture posés au centre comme un document.
class CoqueAdaptative extends ConsumerWidget {
  const CoqueAdaptative({required this.emplacement, required this.child, super.key});

  final String emplacement;
  final Widget child;

  /// Écrans qui exploitent toute la largeur (tableaux de bord, listes,
  /// grilles) ; les autres (détail, formulaire) gardent une colonne de lecture.
  ///
  /// Liste fermée : un écran n'y entre qu'une fois sa mise en page pensée
  /// pour plusieurs colonnes (tableau de bord, grille, caisse). Une liste
  /// simple étirée sur 1 400 px se lit mal ; elle reste dans la feuille.
  static bool estLarge(String emplacement, NavigationEspace navigation) {
    const larges = {
      AppRouter.accueilPath,
      AppRouter.echeancierPath,
      AppRouter.cagnottePath,
      AppRouter.reglagesPath,
      '${AppRouter.reglagesPath}/tontine',
      AppRouter.membresPath,
      AppRouter.declarationsPath,
      AppRouter.notificationsPath,
      AppRouter.groupesPath,
      AppRouter.espaceMembrePath,
      AppRouter.boutiquePath,
      AppRouter.marchePath,
      AppRouter.achatsPath,
      AppRouter.statistiquesBoutiquePath,
      AppRouter.produitsBoutiquePath,
    };
    if (larges.contains(emplacement)) return true;
    // Détail d'un achat : plan et action côte à côte (pas l'écran de paiement).
    if (RegExp('^${AppRouter.achatsPath}/[^/]+\$').hasMatch(emplacement)) return true;
    // Vitrine d'une boutique et fiche produit (détail à gauche, demande à droite).
    return emplacement.startsWith('${AppRouter.marchePath}/boutiques/');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigation = ref.watch(navigationEspaceProvider);
    final disposition = context.disposition;
    final active = navigation.active(emplacement);

    if (disposition.estCompacte) {
      if (!navigation.afficheBarreMobile(emplacement)) return child;
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: child,
        bottomNavigationBar: BarreOnglets(sections: navigation.mobiles, active: navigation.ongletMobile(emplacement)),
      );
    }

    final contenu = estLarge(emplacement, navigation) ? child : _Document(child: child);
    return Material(
      color: AppColors.canvas,
      child: Row(
        children: [
          if (disposition == Disposition.moyenne)
            _Rail(navigation: navigation, active: active)
          else
            _BarreLaterale(navigation: navigation, active: active),
          Expanded(child: contenu),
        ],
      ),
    );
  }
}

/// Écran de lecture sur grand écran : une feuille centrée, posée sur le fond,
/// à la largeur d'une colonne de texte. Les mesures suivent la feuille.
class _Document extends StatelessWidget {
  const _Document({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (context, contraintes) {
        final largeur = contraintes.maxWidth.clamp(0.0, AppLayout.readingMax);
        return Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: Container(
              width: largeur,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.lg)),
                boxShadow: AppShadows.soft,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.lg)),
                child: MediaQuery(
                  data: media.copyWith(size: Size(largeur, contraintes.maxHeight - AppSpacing.lg)),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// --------------------------------------------------------------- téléphone

/// Barre d'onglets du téléphone. iOS : barre posée sur le crème, filet en
/// haut, onglet actif en nuit gras (Apple HIG). Android : `NavigationBar`
/// Material 3, pilule safran pâle sous l'onglet actif. Libellés toujours
/// visibles (lisibles par tous, comme Wave).
class BarreOnglets extends ConsumerWidget {
  const BarreOnglets({required this.sections, required this.active, super.key});

  final List<SectionNavigation> sections;
  final SectionNavigation? active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final nonLues = ref.watch(notificationsNonLuesProvider);
    final index = sections.indexWhere((s) => s.chemin == active?.chemin);
    // L'accueil porte la pastille des notifications : elles en partent.
    int pastille(SectionNavigation s) =>
        s.chemin == AppRouter.notificationsPath || s.prefixes.contains(AppRouter.notificationsPath) ? nonLues : 0;
    void aller(int i) {
      if (i == index) return;
      HapticFeedback.selectionClick();
      context.go(sections[i].chemin);
    }

    Widget icone(SectionNavigation s, {required bool actif}) => Badge(
          isLabelVisible: pastille(s) > 0,
          backgroundColor: AppColors.danger,
          textColor: AppColors.surface,
          label: Text(pastille(s) > 99 ? '99+' : '${pastille(s)}'),
          child: Icon(actif ? s.iconeActive : s.icone),
        );

    if (Theme.of(context).platform case TargetPlatform.iOS || TargetPlatform.macOS) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.canvas,
          border: Border(top: BorderSide(color: AppColors.line, width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                for (var i = 0; i < sections.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      label: sections[i].libelle(l10n),
                      child: InkResponse(
                        onTap: () => aller(i),
                        radius: 32,
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTheme(
                                data: IconThemeData(color: i == index ? AppColors.ink : AppColors.slate, size: 26),
                                child: icone(sections[i], actif: i == index),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                sections[i].libelle(l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.micro.copyWith(
                                  fontSize: 11,
                                  color: i == index ? AppColors.ink : AppColors.slate,
                                  fontWeight: i == index ? FontWeight.w800 : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return NavigationBar(
      selectedIndex: index < 0 ? 0 : index,
      indicatorColor: index < 0 ? Colors.transparent : null,
      onDestinationSelected: aller,
      destinations: [
        for (final s in sections)
          NavigationDestination(
            icon: icone(s, actif: false),
            selectedIcon: icone(s, actif: true),
            label: s.libelle(l10n),
          ),
      ],
    );
  }
}

// ----------------------------------------------------------------- tablette

class _Rail extends ConsumerWidget {
  const _Rail({required this.navigation, required this.active});

  final NavigationEspace navigation;
  final SectionNavigation? active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final sections = navigation.toutes;
    final index = active == null ? null : sections.indexWhere((s) => s.chemin == active!.chemin);
    return SizedBox(
      width: AppLayout.railWidth,
      child: AuroraFond(
        palette: AppAurora.entete,
        child: SafeArea(
          right: false,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height),
              child: IntrinsicHeight(
                child: NavigationRail(
                  backgroundColor: Colors.transparent,
                  selectedIndex: index == null || index < 0 ? null : index,
                  labelType: NavigationRailLabelType.all,
                  indicatorColor: Colors.white.withValues(alpha: 0.14),
                  selectedIconTheme: const IconThemeData(color: AppColors.accent),
                  unselectedIconTheme: const IconThemeData(color: AppColors.onInkMuted),
                  selectedLabelTextStyle: AppTypography.micro.copyWith(color: AppColors.surface),
                  unselectedLabelTextStyle: AppTypography.micro.copyWith(color: AppColors.onInkMuted),
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Tooltip(
                      message: l10n.groupsSwitch,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppSpacing.sm),
                        onTap: () => context.go(AppRouter.groupesPath),
                        child: const TontineLogo(size: 40, backgroundColor: Colors.transparent),
                      ),
                    ),
                  ),
                  onDestinationSelected: (i) => context.go(sections[i].chemin),
                  destinations: [
                    for (final s in sections)
                      NavigationRailDestination(
                        icon: Icon(s.icone),
                        selectedIcon: Icon(s.iconeActive),
                        label: Text(s.libelle(l10n), textAlign: TextAlign.center),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- ordinateur

class _BarreLaterale extends ConsumerWidget {
  const _BarreLaterale({required this.navigation, required this.active});

  final NavigationEspace navigation;
  final SectionNavigation? active;

  Future<void> _deconnecter(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.settingsSignOutTitle,
      message: l10n.settingsSignOutMessage,
      libelleConfirmation: l10n.commonSignOut,
    );
    if (ok) await ref.read(authControllerProvider.notifier).deconnecter();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final profil = session?.profil;
    final nonLues = ref.watch(notificationsNonLuesProvider);

    Widget element(SectionNavigation s) => _ElementLateral(
          section: s,
          libelle: s.libelle(l10n),
          actif: s.chemin == active?.chemin,
          pastille: s.chemin == AppRouter.notificationsPath ? nonLues : 0,
        );

    return SizedBox(
      width: AppLayout.sidebarWidth,
      child: AuroraFond(
        palette: AppAurora.entete,
        child: SafeArea(
          right: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.md),
                child: Row(
                  children: [
                    const TontineLogo(size: 34, backgroundColor: Colors.transparent),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        AppConstants.appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.sectionTitle.copyWith(color: AppColors.surface, letterSpacing: -0.4),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: _CarteGroupe(
                  nom: navigation.nomGroupe ?? l10n.navNoGroup,
                  detail: profil == null
                      ? l10n.marketTitle
                      : [
                          profil.type.label(l10n),
                          if (profil.roles.isNotEmpty) (profil.roles.toList()..sort((a, b) => a.index - b.index)).first.label(l10n),
                        ].join(' · '),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  children: [
                    if (profil != null) _TitreGroupe(l10n.navSectionGroup),
                    for (final s in navigation.principales) element(s),
                    const SizedBox(height: AppSpacing.md),
                    _TitreGroupe(l10n.navSectionGeneral),
                    for (final s in navigation.generales) element(s),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.all(AppSpacing.sm),
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.xxs, AppSpacing.xs),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_circle_outlined, color: AppColors.onInkMuted, size: 22),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.navAccount, style: AppTypography.micro.copyWith(color: AppColors.onInkMuted)),
                          Text(
                            session?.utilisateur.email ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(color: AppColors.surface),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonSignOut,
                      onPressed: () => _deconnecter(context, ref),
                      icon: const Icon(Icons.logout_rounded, color: AppColors.onInkMuted, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteGroupe extends StatefulWidget {
  const _CarteGroupe({required this.nom, required this.detail});

  final String nom;
  final String detail;

  @override
  State<_CarteGroupe> createState() => _CarteGroupeState();
}

class _CarteGroupeState extends State<_CarteGroupe> {
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.navSwitchGroup,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _survol = true),
        onExit: (_) => setState(() => _survol = false),
        child: GestureDetector(
          onTap: () => context.go(AppRouter.groupesPath),
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.easeOut,
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: _survol ? 0.12 : 0.07),
              borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Monogram(nom: widget.nom, size: 36),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(color: AppColors.surface),
                      ),
                      Text(
                        widget.detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.micro.copyWith(color: AppColors.onInkMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.unfold_more_rounded, color: AppColors.onInkMuted, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TitreGroupe extends StatelessWidget {
  const _TitreGroupe(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.xxs),
        child: Text(texte.toUpperCase(), style: AppTypography.overline.copyWith(color: AppColors.onInkMuted)),
      );
}

class _ElementLateral extends StatefulWidget {
  const _ElementLateral({required this.section, required this.libelle, required this.actif, this.pastille = 0});

  final SectionNavigation section;
  final String libelle;
  final bool actif;
  final int pastille;

  @override
  State<_ElementLateral> createState() => _ElementLateralState();
}

class _ElementLateralState extends State<_ElementLateral> {
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    final actif = widget.actif;
    final fond = actif
        ? Colors.white.withValues(alpha: 0.13)
        : _survol
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.transparent;
    return Semantics(
      selected: actif,
      button: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _survol = true),
        onExit: (_) => setState(() => _survol = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!actif) context.go(widget.section.chemin);
          },
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.easeOut,
            height: 42,
            margin: const EdgeInsets.symmetric(vertical: 1),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            decoration: BoxDecoration(color: fond, borderRadius: BorderRadius.circular(AppSpacing.sm)),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: AppMotion.fast,
                  width: 3,
                  height: actif ? 18 : 0,
                  margin: const EdgeInsets.only(right: AppSpacing.xs),
                  decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(2)),
                ),
                Icon(
                  actif ? widget.section.iconeActive : widget.section.icone,
                  size: 20,
                  color: actif ? AppColors.accent : AppColors.onInkMuted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.libelle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.label.copyWith(
                      color: actif ? AppColors.surface : AppColors.onInkMuted,
                      fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (widget.pastille > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      widget.pastille > 99 ? '99+' : '${widget.pastille}',
                      style: AppTypography.micro.copyWith(color: AppColors.ink),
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
