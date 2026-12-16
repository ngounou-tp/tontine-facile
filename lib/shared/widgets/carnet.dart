import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import 'tableau.dart';
import '../layout/disposition.dart';

/// Les trois écritures de l'interface, une par plateforme visée :
///
/// * [ios] : grands titres, liens d'en-tête textuels (« ‹ Accueil »), listes
///   groupées en cartes blanches, contrôles segmentés (Apple HIG) ;
/// * [android] : Material 3 — barre d'application, bouton d'action étendu
///   safran, puces de filtre, titres de section colorés ;
/// * [bureau] : web et ordinateur, ≥ 1 024 px — barre latérale, en-tête de
///   page avec actions à droite, tableaux et panneaux côte à côte.
///
/// Sur le web au téléphone, la plateforme du navigateur décide (Safari
/// iPhone → iOS, Chrome Android → Android) : la page web paraît native.
enum StyleAppli { ios, android, bureau }

extension StyleAppliContexte on BuildContext {
  StyleAppli get styleAppli {
    if (disposition.aPlusieursColonnes) return StyleAppli.bureau;
    return switch (Theme.of(this).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => StyleAppli.ios,
      _ => StyleAppli.android,
    };
  }
}

// ------------------------------------------------------------- carte nuit

/// La carte héros : bleu nuit, quadrillage diagonal très fin (le tissage
/// d'un pagne, la trame d'un carnet). Elle porte le chiffre qui compte.
class CarteNuit extends StatelessWidget {
  const CarteNuit({required this.child, this.padding = const EdgeInsets.all(AppSpacing.lg), this.rayon = 28, super.key});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double rayon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(rayon),
        boxShadow: const [BoxShadow(color: Color(0x2407102E), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(rayon),
        child: CustomPaint(
          painter: const _Quadrillage(),
          child: Padding(padding: padding, child: DefaultTextStyle.merge(style: const TextStyle(color: AppColors.surface), child: child)),
        ),
      ),
    );
  }
}

class _Quadrillage extends CustomPainter {
  const _Quadrillage();

  static const _pas = 26.0;

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = const Color(0x0DFFFFFF)
      ..strokeWidth = 1;
    final diagonale = size.width + size.height;
    for (var d = -size.height; d < diagonale; d += _pas) {
      canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), trait);
      canvas.drawLine(Offset(d + size.height, 0), Offset(d, size.height), trait);
    }
  }

  @override
  bool shouldRepaint(_Quadrillage oldDelegate) => false;
}

/// Petite tuile translucide dans une [CarteNuit] : « Cotisé · 0 FCFA ».
class TuileNuit extends StatelessWidget {
  const TuileNuit({required this.libelle, required this.valeur, this.couleurValeur, super.key});

  final String libelle;
  final String valeur;
  final Color? couleurValeur;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(libelle, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted, height: 1.25)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valeur,
              maxLines: 1,
              style: AppTypography.amount.copyWith(color: couleurValeur ?? AppColors.surface, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------- grille bureau

/// Grille de cartes du bureau : deux colonnes égales, chaque carte garde sa
/// hauteur (pas d'étirement artificiel). Sous 900 px, une seule colonne.
class GrilleCarnet extends StatelessWidget {
  const GrilleCarnet({required this.enfants, super.key});

  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contraintes) {
        Widget espace(Widget w) => Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: w);
        if (contraintes.maxWidth < 900) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final e in enfants) espace(e)]);
        }
        final gauche = <Widget>[];
        final droite = <Widget>[];
        for (var i = 0; i < enfants.length; i++) {
          (i.isEven ? gauche : droite).add(espace(enfants[i]));
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gauche)),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: droite)),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------- listes groupées

/// Une section de liste. iOS : en-tête en petites capitales grises, carte
/// blanche, séparateurs en retrait (listes « groupées » de Réglages). Android :
/// titre de section indigo, éléments posés sur le fond. Bureau : carte
/// bordée avec son titre à l'intérieur.
class ListeGroupee extends StatelessWidget {
  const ListeGroupee({
    required this.enfants,
    this.titre,
    this.sousTitre,
    this.action,
    this.retrait = 72,
    this.marge = true,
    super.key,
  });

  final List<Widget> enfants;
  final String? titre;

  /// Ligne grise sous le titre (bureau seulement) : « S'applique à … ».
  final String? sousTitre;

  /// Lien à droite du titre (« Échéancier », « Tout voir »).
  final Widget? action;

  /// Retrait du séparateur : il commence sous le texte, pas sous l'avatar.
  final double retrait;

  /// Espace au-dessus de la section.
  final bool marge;

  @override
  Widget build(BuildContext context) {
    final style = context.styleAppli;
    final titre = this.titre;
    final lignes = <Widget>[
      for (var i = 0; i < enfants.length; i++) ...[
        if (i > 0 && style != StyleAppli.android) Divider(height: 1, indent: retrait, color: AppColors.line),
        enfants[i],
      ],
    ];

    if (style == StyleAppli.bureau) {
      return Padding(
        padding: EdgeInsets.only(top: marge ? AppSpacing.md : 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: AppColors.line),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (titre != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(titre, style: AppTypography.sectionTitle),
                              if (sousTitre != null) Text(sousTitre!, style: AppTypography.secondary),
                            ],
                          ),
                        ),
                        ?action,
                      ],
                    ),
                  ),
                ...lignes,
              ],
            ),
          ),
        ),
      );
    }

    final entete = titre == null
        ? null
        : Padding(
            padding: EdgeInsets.fromLTRB(
              style == StyleAppli.ios ? AppSpacing.lg + AppSpacing.xxs : AppSpacing.xxs,
              marge ? AppSpacing.lg : 0,
              AppSpacing.xxs,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    style == StyleAppli.ios ? titre.toUpperCase() : titre,
                    style: style == StyleAppli.ios
                        ? AppTypography.overline.copyWith(fontSize: 13, letterSpacing: 0.4, fontWeight: FontWeight.w600)
                        : AppTypography.label.copyWith(color: AppColors.indigo, fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                ?action,
              ],
            ),
          );

    if (style == StyleAppli.android) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [?entete, ...lignes]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?entete,
        DecoratedBox(
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppSpacing.cardRadius)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: lignes),
          ),
        ),
      ],
    );
  }
}

/// Ligne d'une [ListeGroupee] : élément de tête (avatar, rang), titre,
/// sous-titre, élément de fin (montant, pastille) et chevron si touchable.
class LigneCarnet extends StatelessWidget {
  const LigneCarnet({
    required this.titre,
    this.sousTitre,
    this.tete,
    this.fin,
    this.onTap,
    this.chevron,
    this.fond,
    this.titreAttenue = false,
    this.couleurTitre,
    super.key,
  });

  final String titre;
  final String? sousTitre;
  final Widget? tete;
  final Widget? fin;
  final VoidCallback? onTap;

  /// Chevron « › » (iOS et bureau) ; par défaut quand la ligne est touchable.
  final bool? chevron;
  final Color? fond;

  /// Titre gris (donnée à compléter, élément passé).
  final bool titreAttenue;

  /// Couleur du titre (rouge d'une action destructive).
  final Color? couleurTitre;

  @override
  Widget build(BuildContext context) {
    final style = context.styleAppli;
    final avecChevron = (chevron ?? onTap != null) && style != StyleAppli.android;
    final contenu = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: style == StyleAppli.android ? AppSpacing.xxs : AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: LayoutBuilder(builder: (context, mesure) {
        final largeurLigne = mesure.maxWidth.isFinite ? mesure.maxWidth : MediaQuery.sizeOf(context).width;
        return Row(
        children: [
          if (tete != null) ...[tete!, const SizedBox(width: AppSpacing.md)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: couleurTitre ?? (titreAttenue ? AppColors.slate : AppColors.ink),
                  ),
                ),
                if (sousTitre != null)
                  Text(sousTitre!, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 15)),
              ],
            ),
          ),
          // La valeur de droite prend sa place, au plus 40 % de la ligne ; le
          // reste revient au titre. (Un Flexible lui réservait la moitié de la
          // ligne même quand elle n'en avait pas besoin : le titre passait à
          // la ligne à côté d'un vide.)
          if (fin != null) ...[
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(constraints: BoxConstraints(maxWidth: largeurLigne * 0.4), child: fin!),
          ],
          if (avecChevron) ...[
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFFB4B0A6), size: 22),
          ],
        ],
      );
      }),
    );
    final materiau = Material(color: fond ?? Colors.transparent, child: onTap == null ? contenu : InkWell(onTap: onTap, child: contenu));
    return Semantics(button: onTap != null, child: materiau);
  }
}

/// Pastille ronde à initiales ou à numéro (avatar de membre, rang du tour).
class Rond extends StatelessWidget {
  const Rond({required this.texte, this.couleur = AppColors.indigo, this.plein = false, this.taille = 44, this.contour = false, super.key});

  final String texte;
  final Color couleur;

  /// Fond plein (tour en cours, avatar du bénéficiaire) plutôt que teinté.
  final bool plein;
  final double taille;

  /// Cercle vide bordé (tour à venir).
  final bool contour;

  @override
  Widget build(BuildContext context) {
    final fond = contour ? AppColors.surface : (plein ? couleur : couleur.withValues(alpha: 0.12));
    final encre = plein ? (couleur == AppColors.accent ? AppColors.ink : AppColors.surface) : (contour ? AppColors.ink : couleur);
    return Container(
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fond,
        shape: BoxShape.circle,
        border: contour ? Border.all(color: AppColors.line, width: 2) : null,
      ),
      child: Text(
        texte,
        style: AppTypography.label.copyWith(color: encre, fontSize: taille * 0.36, fontWeight: FontWeight.w800),
      ),
    );
  }
}

// ---------------------------------------------------------- contrôle segmenté

/// Choix exclusif entre 2 à 4 vues. iOS et bureau : contrôle segmenté sable,
/// pouce blanc. Android : puces de filtre Material 3 (choisie = safran pâle
/// cochée).
class SegmentCarnet<T> extends StatelessWidget {
  const SegmentCarnet({required this.valeurs, required this.libelle, required this.choisie, required this.onChanged, super.key});

  final List<T> valeurs;
  final String Function(T) libelle;
  final T choisie;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (context.styleAppli == StyleAppli.android) {
      // Wrap plutôt qu'un défilement horizontal : avec une grande taille de
      // texte, une puce passe à la ligne au lieu d'être coupée au bord.
      return Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
            for (final v in valeurs)
              FilterChip(
                  label: Text(libelle(v)),
                  selected: v == choisie,
                  showCheckmark: true,
                  onSelected: (_) => onChanged(v),
                  selectedColor: AppColors.accentPale,
                  backgroundColor: Colors.transparent,
                  checkmarkColor: AppColors.warningInk,
                  side: BorderSide(color: v == choisie ? Colors.transparent : const Color(0xFFC9C3B6)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.xs)),
                  labelStyle: AppTypography.label.copyWith(color: v == choisie ? AppColors.warningInk : AppColors.ink),
                ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(AppSpacing.sm)),
      child: Row(
        mainAxisSize: context.styleAppli == StyleAppli.bureau ? MainAxisSize.min : MainAxisSize.max,
        children: [
          for (final v in valeurs)
            _Segment(
              libelle: libelle(v),
              choisi: v == choisie,
              etire: context.styleAppli != StyleAppli.bureau,
              onTap: () {
                if (v == choisie) return;
                HapticFeedback.selectionClick();
                onChanged(v);
              },
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.libelle, required this.choisi, required this.etire, required this.onTap});

  final String libelle;
  final bool choisi;
  final bool etire;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final segment = Semantics(
      selected: choisi,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: choisi ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppSpacing.xs + 1),
            boxShadow: choisi ? const [BoxShadow(color: Color(0x1A101B45), blurRadius: 6, offset: Offset(0, 2))] : null,
          ),
          child: Text(
            libelle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.label.copyWith(fontWeight: choisi ? FontWeight.w700 : FontWeight.w500),
          ),
        ),
      ),
    );
    return etire ? Expanded(child: segment) : segment;
  }
}

// ---------------------------------------------------------------- la page

/// Une action d'en-tête : texte indigo à droite (iOS), icône (Android),
/// bouton (bureau). La [principale] devient le bouton d'action étendu
/// safran sur Android et le bouton nuit sur bureau.
class ActionCarnet {
  const ActionCarnet({required this.libelle, required this.icone, required this.onTap, this.principale = false});

  final String libelle;
  final IconData icone;
  final VoidCallback? onTap;
  final bool principale;
}

/// Cadre d'un écran de l'app connectée, écrit pour chaque plateforme (voir
/// [StyleAppli]) : le contenu, lui, est commun.
class PageCarnet extends StatelessWidget {
  const PageCarnet({
    required this.titre,
    required this.enfants,
    this.surtitre,
    this.compteur,
    this.retour,
    this.retourVers,
    this.actions = const [],
    this.basDePage,
    this.largeurMax = AppLayout.contentMax,
    this.entete,
    this.finEntete,
    this.titreBureau,
    this.titreInfo,
    this.finBureau,
    super.key,
  });

  /// Explication de l'écran, lisible dans l'ⓘ à côté du titre (bureau).
  final String? titreInfo;

  final String titre;

  /// Ligne au-dessus du titre (bureau) : « Tontine des amies (démo) ».
  final String? surtitre;

  /// Nombre gris après le titre (bureau) : « Membres 6 ».
  final int? compteur;

  /// Libellé du lien de retour (« Accueil ») : la page est un sous-écran.
  final String? retour;

  /// Où revient le lien de retour quand il n'y a rien à dépiler (page
  /// ouverte par `context.go`, lien direct, rechargement web).
  final String? retourVers;
  final List<ActionCarnet> actions;
  final List<Widget> enfants;

  /// Barre collée en bas (« Payer 30 000 FCFA »), au-dessus des onglets.
  final Widget? basDePage;
  final double largeurMax;

  /// En-tête d'un écran racine (sélecteur de groupe de l'accueil) : à gauche
  /// de la ligne de navigation iOS, à la place du titre sur Android.
  final Widget? entete;

  /// Élément à droite de l'en-tête au téléphone (cloche des notifications).
  final Widget? finEntete;

  /// Au bureau, à droite du titre (bascule « Équipements / Boutiques » du
  /// marché) : libère la ligne des filtres.
  final Widget? finBureau;

  /// Titre propre au bureau (l'accueil y porte le nom du groupe).
  final String? titreBureau;

  /// Fil d'Ariane ou court libellé (« Réglages », « Marché / Électroménager ») :
  /// affiché tel quel. Une phrase d'explication : rangée dans l'ⓘ du titre.
  bool get _filAriane => surtitre!.contains(' / ') || surtitre!.length <= 32;

  void _retour(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else if (retourVers != null) {
      context.go(retourVers!);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (context.styleAppli) {
      StyleAppli.ios => _ios(context),
      StyleAppli.android => _android(context),
      StyleAppli.bureau => _bureau(context),
    };
  }

  Widget _liste(EdgeInsets marges) => ListView(
        padding: marges,
        children: enfants,
      );

  Widget _ios(BuildContext context) {
    final navigation = Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.xs, 0),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            if (retour != null)
              TextButton.icon(
                onPressed: () => _retour(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                label: Text(retour!, style: AppTypography.body.copyWith(fontSize: 17, color: AppColors.indigo), maxLines: 1, overflow: TextOverflow.ellipsis),
              )
            else if (entete != null)
              Expanded(child: Padding(padding: const EdgeInsets.only(left: AppSpacing.xs), child: entete!)),
            if (entete == null || retour != null) const Spacer(),
            for (final a in actions)
              TextButton(
                onPressed: a.onTap,
                child: Text(
                  a.libelle,
                  style: AppTypography.body.copyWith(fontSize: 17, color: AppColors.indigo, fontWeight: a.principale ? FontWeight.w600 : FontWeight.w400),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ?finEntete,
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: basDePage == null ? null : _BasDePage(child: basDePage!),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            navigation,
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs, bottom: AppSpacing.md),
                    child: Text(
                      titre,
                      style: AppTypography.pageTitle.copyWith(fontSize: 34, height: 41 / 34, fontWeight: FontWeight.w800, letterSpacing: -1.0),
                    ),
                  ),
                  ...enfants,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _android(BuildContext context) {
    final principale = actions.where((a) => a.principale).firstOrNull;
    final secondaires = actions.where((a) => !a.principale);
    final boutons = [
      for (final a in secondaires) IconButton(tooltip: a.libelle, onPressed: a.onTap, icon: Icon(a.icone)),
    ];
    final fab = principale == null
        ? null
        : FloatingActionButton.extended(
            onPressed: principale.onTap,
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.ink,
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.md)),
            icon: Icon(principale.icone),
            label: Text(principale.libelle, style: AppTypography.bodyStrong.copyWith(fontSize: 17)),
          );
    final marges = EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, fab == null ? AppSpacing.xl : 96);

    if (retour != null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          titleSpacing: 0,
          title: Text(titre, style: AppTypography.screenTitle.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.2)),
          actions: [...boutons, ?finEntete, const SizedBox(width: AppSpacing.xxs)],
        ),
        floatingActionButton: fab,
        bottomNavigationBar: basDePage == null ? null : _BasDePage(child: basDePage!),
        body: _liste(marges),
      );
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: fab,
      bottomNavigationBar: basDePage == null ? null : _BasDePage(child: basDePage!),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: marges,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.md, 0, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: entete ??
                        Text(
                          titre,
                          style: AppTypography.pageTitle.copyWith(fontSize: 34, height: 40 / 34, fontWeight: FontWeight.w400, letterSpacing: -0.5),
                        ),
                  ),
                  ...boutons,
                  ?finEntete,
                ],
              ),
            ),
            ...enfants,
          ],
        ),
      ),
    );
  }

  Widget _bureau(BuildContext context) {
    final boutons = [
      for (final a in actions)
        Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: a.principale
              ? FilledButton.icon(
                  onPressed: a.onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                    textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
                  ),
                  icon: Icon(a.icone, size: 18),
                  label: Text(a.libelle, maxLines: 1, overflow: TextOverflow.ellipsis),
                )
              : OutlinedButton.icon(
                  onPressed: a.onTap,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    side: const BorderSide(color: AppColors.line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                    textStyle: AppTypography.label.copyWith(fontWeight: FontWeight.w700),
                  ),
                  icon: Icon(a.icone, size: 18),
                  label: Text(a.libelle, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
        ),
    ];
    final titreStyle = AppTypography.pageTitle.copyWith(fontSize: 36, height: 44 / 36, fontWeight: FontWeight.w800, letterSpacing: -1.2);
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: basDePage == null ? null : _BasDePage(child: basDePage!),
      body: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: largeurMax + 2 * AppSpacing.xxl),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.xl, AppSpacing.xxl, AppSpacing.xxl),
            children: [
              if (retour != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _retour(context),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28)),
                    icon: const Icon(Icons.chevron_left_rounded, size: 18),
                    label: Text(retour!, style: AppTypography.label.copyWith(color: AppColors.indigo), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
              // Fil d'Ariane (« Marché / Électroménager ») : affiché. Phrase
              // d'explication : rangée dans l'ⓘ à côté du titre.
              if (surtitre != null && _filAriane) Text(surtitre!, style: AppTypography.secondary.copyWith(fontSize: 13)),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: AppSpacing.sm,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text.rich(
                            TextSpan(
                              text: titreBureau ?? titre,
                              children: [
                                if (compteur != null)
                                  TextSpan(text: ' $compteur', style: titreStyle.copyWith(color: AppColors.slate.withValues(alpha: 0.6))),
                              ],
                            ),
                            style: titreStyle,
                          ),
                        ),
                        if (titreInfo != null || (surtitre != null && !_filAriane)) ...[
                          const SizedBox(width: AppSpacing.sm),
                          InfoBulle(titreInfo ?? surtitre!, taille: 20),
                        ],
                      ],
                    ),
                    if (boutons.isNotEmpty || finBureau != null)
                      Row(mainAxisSize: MainAxisSize.min, children: [?finBureau, ...boutons]),
                  ],
                ),
              ),
              ...enfants,
            ],
          ),
        ),
      ),
    );
  }
}

class _BasDePage extends StatelessWidget {
  const _BasDePage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm), child: child),
      ),
    );
  }
}

/// Bouton plein de l'écran (« Payer 30 000 FCFA ») : safran sur le crème,
/// nuit pour une validation, vert pour accepter.
class BoutonCarnet extends StatelessWidget {
  const BoutonCarnet({required this.libelle, required this.onPressed, this.couleur = AppColors.accent, this.icone, super.key});

  final String libelle;
  final VoidCallback? onPressed;
  final Color couleur;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final encre = couleur == AppColors.accent ? AppColors.ink : AppColors.surface;
    final rayon = context.styleAppli == StyleAppli.android ? 999.0 : AppSpacing.md;
    final style = FilledButton.styleFrom(
      backgroundColor: couleur,
      foregroundColor: encre,
      minimumSize: const Size.fromHeight(54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(rayon)),
      textStyle: AppTypography.bodyStrong.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
    );
    return icone == null
        ? FilledButton(onPressed: onPressed, style: style, child: Text(libelle, maxLines: 1, overflow: TextOverflow.ellipsis))
        : FilledButton.icon(onPressed: onPressed, style: style, icon: Icon(icone), label: Text(libelle, maxLines: 1, overflow: TextOverflow.ellipsis));
  }
}
