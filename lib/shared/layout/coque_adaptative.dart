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
      AppRouter.nouveauProduitPath,
      AppRouter.commandesBoutiquePath,
      AppRouter.paiementsBoutiquePath,
      AppRouter.mesPaiementsPath,
      AppRouter.nouvelleVentePath,
    };
    if (larges.contains(emplacement)) return true;
    // Paiement d'une cotisation : centré sur la page (il porte sa propre
    // largeur de lecture), pas dans une feuille grise.
    if (emplacement.startsWith('/cotiser/')) return true;
    // Fiche d'une commande (suivi à gauche, actions à droite) et fiche
    // produit (formulaire et aperçu) ; la nouvelle vente reste un formulaire.
    final fiche = RegExp('^(${AppRouter.commandesBoutiquePath}|${AppRouter.produitsBoutiquePath})/([^/]+)\$').firstMatch(emplacement);
    if (fiche != null && fiche.group(2) != 'nouvelle' && fiche.group(2) != 'nouveau') return true;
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
        bottomNavigationBar: BarreOnglets(
          sections: navigation.mobiles,
          active: navigation.ongletMobile(emplacement),
          plus: navigation.horsOnglets,
          plusActif: navigation.dansPlus(emplacement),
        ),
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
          // À gauche, le groupe et les espaces ; en haut, la cloche et le compte.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BarreHaute(navigation: navigation, active: active),
                Expanded(child: contenu),
              ],
            ),
          ),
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
  const BarreOnglets({required this.sections, required this.active, this.plus = const [], this.plusActif = false, super.key});

  final List<SectionNavigation> sections;
  final SectionNavigation? active;

  /// Destinations sans onglet : un dernier onglet « Plus » les ouvre en
  /// feuille, avec le compte et la déconnexion.
  final List<SectionNavigation> plus;

  /// L'écran affiché est l'une des destinations de [plus].
  final bool plusActif;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final nonLues = ref.watch(notificationsNonLuesProvider);
    // L'accueil porte la pastille des notifications : elles en partent.
    int pastille(SectionNavigation s) =>
        s.chemin == AppRouter.notificationsPath || s.prefixes.contains(AppRouter.notificationsPath) ? nonLues : 0;
    final avecPlus = plus.isNotEmpty;
    final ongletPlus = SectionNavigation(
      chemin: '',
      icone: Icons.menu_rounded,
      iconeActive: Icons.menu_open_rounded,
      libelle: (l10n) => l10n.commonMore,
    );
    final pastillePlus = plus.fold(0, (total, s) => total + pastille(s));
    final onglets = [...sections, if (avecPlus) ongletPlus];
    final index = plusActif && avecPlus ? sections.length : sections.indexWhere((s) => s.chemin == active?.chemin);
    void aller(int i) {
      if (avecPlus && i == sections.length) {
        HapticFeedback.selectionClick();
        ouvrirFeuillePlus(context, plus);
        return;
      }
      if (i == index) return;
      HapticFeedback.selectionClick();
      context.go(onglets[i].chemin);
    }
    int pastilleOnglet(SectionNavigation s) => identical(s, ongletPlus) ? pastillePlus : pastille(s);

    Widget icone(SectionNavigation s, {required bool actif}) => Badge(
          isLabelVisible: pastilleOnglet(s) > 0,
          backgroundColor: AppColors.danger,
          textColor: AppColors.surface,
          label: Text(pastilleOnglet(s) > 99 ? '99+' : '${pastilleOnglet(s)}'),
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
                for (var i = 0; i < onglets.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      label: onglets[i].libelle(l10n),
                      child: InkResponse(
                        onTap: () => aller(i),
                        radius: 32,
                        child: ExcludeSemantics(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTheme(
                                data: IconThemeData(color: i == index ? AppColors.ink : AppColors.slate, size: 26),
                                child: icone(onglets[i], actif: i == index),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                onglets[i].libelleOnglet(l10n),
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
        for (final s in onglets)
          NavigationDestination(
            icon: icone(s, actif: false),
            selectedIcon: icone(s, actif: true),
            label: s.libelleOnglet(l10n),
            tooltip: s.libelle(l10n),
          ),
      ],
    );
  }
}

/// Feuille « Plus » du téléphone : les destinations sans onglet (marché,
/// achats, notifications, groupes — changer de groupe ou en rejoindre un),
/// puis le compte et la déconnexion.
Future<void> ouvrirFeuillePlus(BuildContext context, List<SectionNavigation> sections) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: AppColors.canvas,
    builder: (_) => _FeuillePlus(sections: sections),
  );
}

class _FeuillePlus extends ConsumerWidget {
  const _FeuillePlus({required this.sections});

  final List<SectionNavigation> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final nonLues = ref.watch(notificationsNonLuesProvider);
    final email = ref.watch(sessionProvider).value?.utilisateur.email;
    void aller(String chemin) {
      Navigator.of(context).pop();
      context.go(chemin);
    }

    Widget tuile({required IconData icone, required String titre, String? sousTitre, Widget? fin, Color? couleur, VoidCallback? onTap}) => ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: (couleur ?? AppColors.indigo).withValues(alpha: 0.10), borderRadius: BorderRadius.circular(AppSpacing.sm)),
            child: Icon(icone, size: 20, color: couleur ?? AppColors.indigo),
          ),
          title: Text(titre, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: couleur == AppColors.danger ? AppColors.danger : AppColors.ink)),
          subtitle: sousTitre == null ? null : Text(sousTitre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
          trailing: fin,
          onTap: onTap,
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, 0, AppSpacing.xs, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final s in sections)
            tuile(
              icone: s.icone,
              titre: s.libelle(l10n),
              sousTitre: s.chemin == AppRouter.groupesPath ? l10n.navSwitchGroup : null,
              fin: s.chemin == AppRouter.notificationsPath && nonLues > 0
                  ? Badge(label: Text(nonLues > 99 ? '99+' : '$nonLues'), backgroundColor: AppColors.danger, textColor: AppColors.surface)
                  : const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
              onTap: () => aller(s.chemin),
            ),
          const Divider(height: AppSpacing.lg, indent: AppSpacing.md, endIndent: AppSpacing.md, color: AppColors.line),
          tuile(icone: Icons.account_circle_outlined, titre: l10n.navAccount, sousTitre: email, couleur: AppColors.slate),
          tuile(
            icone: Icons.logout_rounded,
            titre: l10n.commonSignOut,
            couleur: AppColors.danger,
            onTap: () async {
              final ok = await confirmer(
                context,
                titre: l10n.settingsSignOutTitle,
                message: l10n.settingsSignOutMessage,
                libelleConfirmation: l10n.commonSignOut,
              );
              if (!ok || !context.mounted) return;
              Navigator.of(context).pop();
              await ref.read(authControllerProvider.notifier).deconnecter();
            },
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------- barre du haut

/// Barre du haut (tablette, ordinateur, web), sur un orangé pâle : la
/// section ouverte à gauche ; à droite, la cloche des notifications et le
/// menu du compte (groupes, réglages, déconnexion). Les espaces où l'on se
/// rend — marché, achats, cagnotte — sont dans la barre latérale.
class _BarreHaute extends ConsumerWidget {
  const _BarreHaute({required this.navigation, required this.active});

  final NavigationEspace navigation;
  final SectionNavigation? active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final nonLues = ref.watch(notificationsNonLuesProvider);
    final email = ref.watch(sessionProvider).value?.utilisateur.email ?? '';
    final section = active;
    final cloche = navigation.clocheEnHaut
        ? navigation.generales.where((s) => s.chemin == AppRouter.notificationsPath).firstOrNull
        : null;
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        border: Border(bottom: BorderSide(color: AppColors.accent.withValues(alpha: 0.35))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: LayoutBuilder(
        builder: (context, contraintes) => Row(
          children: [
            if (section != null) ...[
              Icon(section.iconeActive, size: 19, color: AppColors.ink),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  section.libelle(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
                ),
              ),
            ] else
              const Spacer(),
            if (cloche != null) ...[
              _Cloche(section: cloche, nonLues: nonLues, active: cloche.chemin == section?.chemin),
              const SizedBox(width: AppSpacing.xs),
            ],
            _MenuCompte(
              email: email,
              large: contraintes.maxWidth >= 900,
              sections: [for (final s in navigation.compte) if (s != cloche) s],
              active: section,
            ),
          ],
        ),
      ),
    );
  }
}

/// Les notifications, d'un clic : la cloche et le nombre de non-lues.
class _Cloche extends StatelessWidget {
  const _Cloche({required this.section, required this.nonLues, required this.active});

  final SectionNavigation section;
  final int nonLues;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: section.libelle(context.l10n),
      onPressed: active ? null : () => context.go(section.chemin),
      style: IconButton.styleFrom(
        backgroundColor: active ? AppColors.surface : Colors.transparent,
        disabledBackgroundColor: AppColors.surface,
        hoverColor: AppColors.accent.withValues(alpha: 0.18),
      ),
      icon: Badge(
        isLabelVisible: nonLues > 0,
        backgroundColor: AppColors.danger,
        textColor: AppColors.surface,
        label: Text(nonLues > 99 ? '99+' : '$nonLues'),
        child: Icon(active ? section.iconeActive : section.icone, size: 22, color: AppColors.ink),
      ),
    );
  }
}

/// Le compte, à droite de la barre du haut : e-mail, groupes, réglages,
/// déconnexion.
class _MenuCompte extends ConsumerWidget {
  const _MenuCompte({required this.email, required this.large, required this.sections, required this.active});

  final String email;
  final bool large;
  final List<SectionNavigation> sections;
  final SectionNavigation? active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final initiale = email.isEmpty ? '?' : email.characters.first.toUpperCase();
    return PopupMenuButton<String>(
      tooltip: l10n.navAccount,
      position: PopupMenuPosition.under,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.controlRadius)),
      onSelected: (choix) async {
        if (choix == 'deconnexion') {
          final ok = await confirmer(
            context,
            titre: l10n.settingsSignOutTitle,
            message: l10n.settingsSignOutMessage,
            libelleConfirmation: l10n.commonSignOut,
          );
          if (ok) await ref.read(authControllerProvider.notifier).deconnecter();
        } else if (choix != active?.chemin) {
          context.go(choix);
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.navAccount, style: AppTypography.micro),
              Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.label.copyWith(color: AppColors.ink)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        for (final s in sections)
          PopupMenuItem<String>(
            value: s.chemin,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(s.chemin == active?.chemin ? s.iconeActive : s.icone,
                  color: s.chemin == active?.chemin ? AppColors.indigo : AppColors.slate),
              title: Text(
                s.libelle(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: s.chemin == active?.chemin ? FontWeight.w700 : FontWeight.w500),
              ),
            ),
          ),
        if (sections.isNotEmpty) const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'deconnexion',
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
            title: Text(l10n.commonSignOut, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.danger)),
          ),
        ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxs, AppSpacing.xxs, AppSpacing.xs, AppSpacing.xxs),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.indigoSoft,
              child: Text(initiale, style: AppTypography.label.copyWith(color: AppColors.indigo, fontWeight: FontWeight.w700)),
            ),
            if (large) ...[
              const SizedBox(width: AppSpacing.xs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(email, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.label.copyWith(color: AppColors.ink)),
              ),
            ],
            const SizedBox(width: AppSpacing.xxs),
            const Icon(Icons.menu_rounded, size: 18, color: AppColors.slate),
          ],
        ),
      ),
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
    // Le groupe, puis les espaces où l'on se rend ; le compte est en haut.
    final sections = [...navigation.principales, ...navigation.explorer];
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
                        // Un libellé tient sur une ligne (« Commandes » ne se
                        // coupe pas en « Commande / s ») : il réduit plutôt.
                        label: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 76),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(s.libelle(l10n), maxLines: 1, textAlign: TextAlign.center),
                          ),
                        ),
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
                    if (navigation.explorer.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _TitreGroupe(l10n.navSectionExplore),
                      for (final s in navigation.explorer) element(s),
                    ],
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
