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
    this.libelleCourt,
    this.prefixes = const [],
  });

  final String chemin;
  final IconData icone;
  final IconData iconeActive;
  final String Function(AppLocalizations l10n) libelle;

  /// Libellé d'onglet au téléphone, quand [libelle] ne tient pas sur une
  /// ligne à cinq onglets (« Alertes » pour « Notifications »). Le lecteur
  /// d'écran et l'infobulle gardent le libellé complet.
  final String Function(AppLocalizations l10n)? libelleCourt;

  String libelleOnglet(AppLocalizations l10n) => (libelleCourt ?? libelle)(l10n);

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
  const NavigationEspace({required this.principales, required this.generales, this.nomGroupe, this.ongletsMobiles, this.plusMobile});

  /// Contenu de l'onglet « Plus » au téléphone ; à défaut, les sections
  /// générales quand les onglets sont les sections principales. Avec
  /// [ongletsMobiles], tout écran du bureau doit se retrouver dans l'un ou
  /// l'autre : rien ne doit dépendre d'un lien caché dans une page.
  final List<SectionNavigation>? plusMobile;

  /// Onglets propres au téléphone ; à défaut, les sections principales.
  final List<SectionNavigation>? ongletsMobiles;

  /// Onglets du téléphone (5 au plus, « Plus » compris) : les écrans qu'on
  /// ouvre chaque semaine ; le reste est sous « Plus ».
  List<SectionNavigation> get mobiles => ongletsMobiles ?? principales;

  /// Onglet allumé au téléphone pour [emplacement] (préfixes compris).
  SectionNavigation? ongletMobile(String emplacement) {
    SectionNavigation? retenue;
    var meilleur = 0;
    for (final s in mobiles) {
      final score = s.correspondance(emplacement);
      if (score > meilleur) {
        meilleur = score;
        retenue = s;
      }
    }
    return retenue;
  }

  /// Barre d'onglets visible au téléphone : sur tout écran d'un onglet, sauf
  /// les formulaires, qui prennent tout l'écran (on les quitte par
  /// « Annuler » ou « Enregistrer », pas en changeant d'onglet).
  bool afficheBarreMobile(String emplacement) =>
      (ongletMobile(emplacement) != null || dansPlus(emplacement)) && !estFormulaire(emplacement);

  /// Destinations que les onglets du téléphone ne portent pas : réunies sous
  /// l'onglet « Plus ».
  List<SectionNavigation> get horsOnglets => plusMobile ?? (ongletsMobiles == null ? generales : const []);

  /// [emplacement] relève d'une destination de « Plus » : la correspondance
  /// la plus précise l'emporte (/boutique/paiements est sous « Plus », pas
  /// dans l'onglet /boutique).
  bool dansPlus(String emplacement) {
    final plus = horsOnglets.fold(0, (meilleur, s) => s.correspondance(emplacement) > meilleur ? s.correspondance(emplacement) : meilleur);
    if (plus == 0) return false;
    return plus > (ongletMobile(emplacement)?.correspondance(emplacement) ?? 0);
  }

  static bool estFormulaire(String emplacement) {
    const formulaires = {'nouveau', 'nouvelle', 'ajouter', 'payer', 'declarer', 'versement'};
    final segments = Uri.parse(emplacement).pathSegments;
    if (segments.any(formulaires.contains)) return true;
    return emplacement.startsWith('/cotiser/') || emplacement == '${AppRouter.reglagesPath}/tontine';
  }

  /// Sections du groupe affiché : barre du bas au téléphone (5 au plus).
  final List<SectionNavigation> principales;

  /// Sections accessibles partout : barre du haut sur tablette et ordinateur,
  /// « Plus » au téléphone quand les onglets ne les portent pas.
  final List<SectionNavigation> generales;

  /// Nom du groupe affiché, pour l'en-tête de la barre latérale.
  final String? nomGroupe;

  List<SectionNavigation> get toutes => [...principales, ...generales];

  static const _cheminsCompte = {AppRouter.notificationsPath, AppRouter.groupesPath, AppRouter.reglagesPath};

  /// Sur grand écran, sous le groupe dans la barre latérale : les espaces où
  /// l'on se rend (marché, achats, cagnotte…).
  List<SectionNavigation> get explorer => [for (final s in generales) if (!_cheminsCompte.contains(s.chemin)) s];

  /// Sur grand écran, dans le menu du compte : groupes, réglages,
  /// notifications — ce qu'on ouvre de temps en temps.
  List<SectionNavigation> get compte => [for (final s in generales) if (_cheminsCompte.contains(s.chemin)) s];

  /// Les notifications ont leur cloche dans la barre du haut, sauf si la
  /// barre latérale les porte déjà.
  bool get clocheEnHaut => !principales.any((s) => s.chemin == AppRouter.notificationsPath);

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
    final mesPaiements = SectionNavigation(
      chemin: AppRouter.mesPaiementsPath,
      icone: Icons.receipt_outlined,
      iconeActive: Icons.receipt_rounded,
      libelle: (l10n) => l10n.paymentsMineTitle,
      libelleCourt: (l10n) => l10n.paymentsTitle,
    );
    final notifications = SectionNavigation(
      chemin: AppRouter.notificationsPath,
      icone: Icons.notifications_none_rounded,
      iconeActive: Icons.notifications_rounded,
      libelle: (l10n) => l10n.notificationsTitle,
      libelleCourt: (l10n) => l10n.navAlerts,
    );
    final groupes = SectionNavigation(
      chemin: AppRouter.groupesPath,
      icone: Icons.workspaces_outline,
      iconeActive: Icons.workspaces_rounded,
      libelle: (l10n) => l10n.groupsTitle,
    );

    final reglages = SectionNavigation(
      chemin: AppRouter.reglagesPath,
      icone: Icons.tune_outlined,
      iconeActive: Icons.tune_rounded,
      libelle: (l10n) => l10n.navSettings,
    );

    // Compte sans groupe : un client du marché.
    if (profil == null) {
      return NavigationEspace(principales: [marche, achats, mesPaiements, notifications], generales: [groupes, reglages]);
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
          generales: [mesPaiements, notifications, groupes, reglages],
        );
      }
      final commandes = SectionNavigation(
        chemin: AppRouter.commandesBoutiquePath,
        icone: Icons.receipt_long_outlined,
        iconeActive: Icons.receipt_long_rounded,
        libelle: (l10n) => l10n.shopOrdersTitle,
      );
      final produits = SectionNavigation(
        chemin: AppRouter.produitsBoutiquePath,
        icone: Icons.inventory_2_outlined,
        iconeActive: Icons.inventory_2_rounded,
        libelle: (l10n) => l10n.shopProductsTitle,
      );
      final paiementsBoutique = SectionNavigation(
        chemin: AppRouter.paiementsBoutiquePath,
        icone: Icons.price_check_outlined,
        iconeActive: Icons.price_check_rounded,
        libelle: (l10n) => l10n.paymentsTitle,
      );
      final statistiques = SectionNavigation(
        chemin: AppRouter.statistiquesBoutiquePath,
        icone: Icons.insights_outlined,
        iconeActive: Icons.insights_rounded,
        libelle: (l10n) => l10n.shopStatsTitle,
      );
      return NavigationEspace(
        nomGroupe: nomGroupe,
        // Au téléphone, quatre onglets et « Plus » : les paiements de la
        // boutique en tête de « Plus », puis tout ce que le bureau montre.
        ongletsMobiles: [accueil, commandes, produits, statistiques],
        plusMobile: [paiementsBoutique, marche, achats, mesPaiements, notifications, groupes, reglages],
        principales: [
          accueil,
          SectionNavigation(
            chemin: AppRouter.commandesBoutiquePath,
            icone: Icons.receipt_long_outlined,
            iconeActive: Icons.receipt_long_rounded,
            libelle: (l10n) => l10n.shopOrdersTitle,
          ),
          paiementsBoutique,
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
        generales: [marche, achats, mesPaiements, notifications, groupes, reglages],
      );
    }

    // Tontine : le bureau administre, un membre suit son espace. Les deux
    // consultent membres, échéancier et déclarations.
    final echeancier = SectionNavigation(
      chemin: AppRouter.echeancierPath,
      icone: Icons.calendar_month_outlined,
      iconeActive: Icons.calendar_month_rounded,
      libelle: (l10n) => l10n.navSchedule,
    );
    final cagnotte = SectionNavigation(
      chemin: AppRouter.cagnottePath,
      icone: Icons.account_balance_wallet_outlined,
      iconeActive: Icons.account_balance_wallet_rounded,
      libelle: (l10n) => l10n.potTitle,
    );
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
    final membres = SectionNavigation(
      chemin: AppRouter.membresPath,
      icone: Icons.groups_outlined,
      iconeActive: Icons.groups_rounded,
      libelle: (l10n) => l10n.navMembers,
    );
    final declarations = SectionNavigation(
      chemin: AppRouter.declarationsPath,
      icone: Icons.fact_check_outlined,
      iconeActive: Icons.fact_check_rounded,
      libelle: (l10n) => l10n.navDeclarations,
    );
    return NavigationEspace(
      nomGroupe: nomGroupe,
      // Au téléphone, quatre onglets pour la semaine et « Plus » pour tout
      // le reste : membres, déclarations, notifications, achats, paiements,
      // groupes, réglages.
      ongletsMobiles: [
        SectionNavigation(
          chemin: accueil.chemin,
          icone: Icons.home_outlined,
          iconeActive: Icons.home_rounded,
          libelle: accueil.libelle,
          prefixes: [...accueil.prefixes, AppRouter.espaceMembrePath, AppRouter.accueilPath],
        ),
        echeancier,
        cagnotte,
        marche,
      ],
      plusMobile: [membres, declarations, notifications, achats, mesPaiements, groupes, reglages],
      principales: [accueil, membres, echeancier, declarations, reglages],
      generales: [
        cagnotte,
        marche,
        achats,
        mesPaiements,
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
