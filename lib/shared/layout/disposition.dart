import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Classe de largeur de la fenêtre (Material 3) : une seule source de vérité
/// pour choisir la navigation (barre en bas, rail, barre latérale) et le
/// nombre de colonnes.
enum Disposition {
  /// Téléphone : une colonne, navigation flottante en bas.
  compacte,

  /// Tablette, petite fenêtre : rail de navigation, grilles à deux colonnes.
  moyenne,

  /// Ordinateur, web : barre latérale, tableaux de bord sur plusieurs colonnes.
  etendue,

  /// Grand écran : trois colonnes, panneaux de détail à côté des listes.
  large;

  static Disposition pour(double largeur) => largeur >= AppBreakpoints.large
      ? Disposition.large
      : largeur >= AppBreakpoints.expanded
          ? Disposition.etendue
          : largeur >= AppBreakpoints.medium
              ? Disposition.moyenne
              : Disposition.compacte;

  bool get estCompacte => this == Disposition.compacte;

  /// Barre latérale ou rail visibles : plus de barre de navigation en bas.
  bool get aNavigationLaterale => !estCompacte;

  /// Assez de place pour poser un panneau à côté du contenu principal.
  bool get aPlusieursColonnes => index >= Disposition.etendue.index;

  /// Marge latérale du contenu.
  double get marge => switch (this) {
        Disposition.compacte => AppSpacing.md,
        Disposition.moyenne => AppSpacing.lg,
        Disposition.etendue || Disposition.large => AppSpacing.xl,
      };
}

extension DispositionContexte on BuildContext {
  /// Disposition de la fenêtre entière (et non de la zone de contenu : voir
  /// [ContenuAdaptatif] et `LayoutBuilder` pour la place réellement offerte).
  Disposition get disposition => Disposition.pour(MediaQuery.sizeOf(this).width);
}

/// Souris ou pavé tactile probables (web, ordinateur) : survol, curseur
/// main, infobulles, raccourcis. Sur téléphone : appui, retour haptique.
bool get pointeurPrecis =>
    kIsWeb ||
    switch (defaultTargetPlatform) {
      TargetPlatform.windows || TargetPlatform.macOS || TargetPlatform.linux => true,
      _ => false,
    };

/// Contenu centré à une largeur maximale, avec la marge de sa disposition.
/// Sur téléphone : simple marge ; sur ordinateur : colonne posée au centre.
class ContenuAdaptatif extends StatelessWidget {
  const ContenuAdaptatif({
    required this.child,
    this.largeurMax = AppLayout.contentMax,
    this.haut = AppSpacing.md,
    this.bas = AppSpacing.xl,
    super.key,
  });

  final Widget child;
  final double largeurMax;
  final double haut;
  final double bas;

  @override
  Widget build(BuildContext context) {
    final marge = context.disposition.marge;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: largeurMax + 2 * marge),
        child: Padding(padding: EdgeInsets.fromLTRB(marge, haut, marge, bas), child: child),
      ),
    );
  }
}

/// Liste défilante dont le contenu est centré à [largeurMax] : remplace un
/// `ListView` de page. Les barres de défilement restent au bord de la
/// fenêtre (et non au bord de la colonne), comme sur une page web.
class ListeAdaptative extends StatelessWidget {
  const ListeAdaptative({
    required this.children,
    this.largeurMax = AppLayout.contentMax,
    this.haut = AppSpacing.md,
    this.bas = AppSpacing.xl,
    this.controller,
    super.key,
  });

  final List<Widget> children;
  final double largeurMax;
  final double haut;
  final double bas;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final marge = context.disposition.marge;
    return LayoutBuilder(
      builder: (context, contraintes) {
        final horizontal = ((contraintes.maxWidth - largeurMax) / 2).clamp(marge, double.infinity);
        return ListView(
          controller: controller,
          padding: EdgeInsets.fromLTRB(horizontal, haut, horizontal, bas),
          children: children,
        );
      },
    );
  }
}

/// Grille dont le nombre de colonnes suit la place disponible : une colonne
/// au téléphone, deux à quatre sur grand écran. Les cartes d'une même ligne
/// gardent leur hauteur naturelle (pas d'étirement forcé).
class GrilleAdaptative extends StatelessWidget {
  const GrilleAdaptative({
    required this.children,
    this.largeurMinCase = 300,
    this.maxColonnes = 4,
    this.espacement = AppSpacing.md,
    super.key,
  });

  final List<Widget> children;
  final double largeurMinCase;
  final int maxColonnes;
  final double espacement;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contraintes) {
        final largeur = contraintes.maxWidth;
        final colonnes = ((largeur + espacement) / (largeurMinCase + espacement)).floor().clamp(1, maxColonnes);
        if (colonnes == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: espacement),
                children[i],
              ],
            ],
          );
        }
        final largeurCase = (largeur - espacement * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: espacement,
          runSpacing: espacement,
          children: [for (final enfant in children) SizedBox(width: largeurCase, child: enfant)],
        );
      },
    );
  }
}

/// Contenu principal et panneau secondaire : côte à côte quand la place le
/// permet (le panneau à droite, à largeur fixe), l'un sous l'autre sinon.
class DeuxColonnes extends StatelessWidget {
  const DeuxColonnes({
    required this.principal,
    required this.lateral,
    this.largeurLaterale = AppLayout.panelWidth,
    this.seuil = 900,
    this.lateralEnPremier = false,
    super.key,
  });

  final Widget principal;
  final Widget lateral;
  final double largeurLaterale;
  final double seuil;

  /// En une colonne, le panneau passe avant le contenu principal.
  final bool lateralEnPremier;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contraintes) {
        if (contraintes.maxWidth < seuil) {
          final ordre = lateralEnPremier ? [lateral, principal] : [principal, lateral];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [ordre[0], const SizedBox(height: AppSpacing.lg), ordre[1]],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: principal),
            const SizedBox(width: AppSpacing.lg),
            SizedBox(width: largeurLaterale, child: lateral),
          ],
        );
      },
    );
  }
}
