import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../domain/entities/session.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../l10n/l10n.dart';

/// Une destination de navigation : la même liste nourrit la barre flottante
/// du téléphone, le rail de la tablette et la barre latérale de l'ordinateur.
class SectionNavigation {
  const SectionNavigation({
    required this.chemin,
    required this.icone,
    required this.iconeActive,
    required this.libelle,
    this.prefixes = const [],
  });

  final String chemin;
  final IconData icone;
  final IconData iconeActive;
  final String Function(AppLocalizations l10n) libelle;

  /// Autres chemins qui appartiennent à cette section (détail d'une
  /// commande, fiche d'un membre…) : la section reste allumée.
  final List<String> prefixes;

  /// Longueur du préfixe le plus précis qui correspond à [emplacement] ; 0 si
  /// aucun.
  int correspondance(String emplacement) {
    var meilleur = 0;
    for (final p in [chemin, ...prefixes]) {
      final ok = emplacement == p || emplacement.startsWith(p.endsWith('/') ? p : '$p/');
      if (ok && p.length > meilleur) meilleur = p.length;
    }
    return meilleur;
  }
}

/// Destinations de l'espace affiché : le groupe (tontine ou boutique) d'abord,
/// puis ce qui vaut partout (marché, achats, cagnotte…).
class NavigationEspace {
  const NavigationEspace({required this.principales, required this.generales, this.nomGroupe});

  /// Sections du groupe affiché : barre du bas au téléphone (5 au plus).
  final List<SectionNavigation> principales;

  /// Sections accessibles partout (barre latérale seulement).
  final List<SectionNavigation> generales;

  /// Nom du groupe affiché, pour l'en-tête de la barre latérale.
  final String? nomGroupe;

  List<SectionNavigation> get toutes => [...principales, ...generales];

  /// Section allumée pour [emplacement] (la correspondance la plus précise).
  SectionNavigation? active(String emplacement) {
    SectionNavigation? retenue;
    var meilleur = 0;
    for (final s in toutes) {
      final score = s.correspondance(emplacement);
      if (score > meilleur) {
        meilleur = score;
        retenue = s;
      }
    }
    return retenue;
  }

  /// Écran de premier niveau (une des sections principales) : la barre du
  /// bas y est visible au téléphone ; ailleurs, la flèche de retour suffit.
  bool estRacine(String emplacement) => principales.any((s) => s.chemin == emplacement);

  static NavigationEspace pour(Session? session) {
    final profil = session?.profil;
    final nomGroupe = profil == null
        ? null
        : session!.adhesions.where((a) => a.groupeId == profil.tontineId).firstOrNull?.nomGroupe;

    final marche = SectionNavigation(
      chemin: AppRouter.marchePath,
      icone: Icons.storefront_outlined,
      iconeActive: Icons.storefront_rounded,
      libelle: (l10n) => l10n.marketTitle,
    );
    final achats = SectionNavigation(
      chemin: AppRouter.achatsPath,
      icone: Icons.shopping_bag_outlined,
      iconeActive: Icons.shopping_bag_rounded,
      libelle: (l10n) => l10n.purchasesTitle,
    );
    final notifications = SectionNavigation(
      chemin: AppRouter.notificationsPath,
      icone: Icons.notifications_none_rounded,
      iconeActive: Icons.notifications_rounded,
      libelle: (l10n) => l10n.notificationsTitle,
    );
    final groupes = SectionNavigation(
      chemin: AppRouter.groupesPath,
      icone: Icons.workspaces_outline,
      iconeActive: Icons.workspaces_rounded,
      libelle: (l10n) => l10n.groupsTitle,
    );

    // Compte sans groupe : un client du marché.
    if (profil == null) {
      return NavigationEspace(principales: [marche, achats, notifications], generales: [groupes]);
    }

    if (profil.estBoutique) {
      final accueil = SectionNavigation(
        chemin: AppRouter.boutiquePath,
        icone: Icons.space_dashboard_outlined,
        iconeActive: Icons.space_dashboard_rounded,
        libelle: (l10n) => l10n.navHome,
        prefixes: const [AppRouter.versementPath],
      );
      if (!profil.estGestionnaire) {
        return NavigationEspace(
          nomGroupe: nomGroupe,
          principales: [accueil, marche, achats],
          generales: [notifications, groupes],
        );
      }
      return NavigationEspace(
        nomGroupe: nomGroupe,
        principales: [
          accueil,
          SectionNavigation(
            chemin: AppRouter.commandesBoutiquePath,
            icone: Icons.receipt_long_outlined,
            iconeActive: Icons.receipt_long_rounded,
            libelle: (l10n) => l10n.shopOrdersTitle,
          ),
          SectionNavigation(
            chemin: AppRouter.produitsBoutiquePath,
            icone: Icons.inventory_2_outlined,
            iconeActive: Icons.inventory_2_rounded,
            libelle: (l10n) => l10n.shopProductsTitle,
          ),
          SectionNavigation(
            chemin: AppRouter.statistiquesBoutiquePath,
            icone: Icons.insights_outlined,
            iconeActive: Icons.insights_rounded,
            libelle: (l10n) => l10n.shopStatsTitle,
          ),
        ],
        generales: [marche, achats, notifications, groupes],
      );
    }

    // Tontine : le bureau administre, un membre suit son espace. Les deux
    // consultent membres, échéancier et déclarations.
    final accueil = profil.estGestionnaire
        ? SectionNavigation(
            chemin: AppRouter.accueilPath,
            icone: Icons.space_dashboard_outlined,
            iconeActive: Icons.space_dashboard_rounded,
            libelle: (l10n) => l10n.navHome,
            prefixes: const [AppRouter.cotisationsPath],
          )
        : SectionNavigation(
            chemin: AppRouter.espaceMembrePath,
            icone: Icons.home_outlined,
            iconeActive: Icons.home_rounded,
            libelle: (l10n) => l10n.navHome,
            prefixes: const ['/cotiser'],
          );
    return NavigationEspace(
      nomGroupe: nomGroupe,
      principales: [
        accueil,
        SectionNavigation(
          chemin: AppRouter.membresPath,
          icone: Icons.groups_outlined,
          iconeActive: Icons.groups_rounded,
          libelle: (l10n) => l10n.navMembers,
        ),
        SectionNavigation(
          chemin: AppRouter.echeancierPath,
          icone: Icons.calendar_month_outlined,
          iconeActive: Icons.calendar_month_rounded,
          libelle: (l10n) => l10n.navSchedule,
        ),
        SectionNavigation(
          chemin: AppRouter.declarationsPath,
          icone: Icons.fact_check_outlined,
          iconeActive: Icons.fact_check_rounded,
          libelle: (l10n) => l10n.navDeclarations,
        ),
        SectionNavigation(
          chemin: AppRouter.reglagesPath,
          icone: Icons.tune_outlined,
          iconeActive: Icons.tune_rounded,
          libelle: (l10n) => l10n.navSettings,
        ),
      ],
      generales: [
        SectionNavigation(
          chemin: AppRouter.cagnottePath,
          icone: Icons.savings_outlined,
          iconeActive: Icons.savings_rounded,
          libelle: (l10n) => l10n.potTitle,
        ),
        marche,
        achats,
        notifications,
        groupes,
      ],
    );
  }
}

/// Navigation de l'espace affiché, recalculée quand la session change.
final navigationEspaceProvider = Provider<NavigationEspace>((ref) {
  return NavigationEspace.pour(ref.watch(sessionProvider).value);
});
