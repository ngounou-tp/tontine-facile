import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';

/// Explication rangée derrière une icône ⓘ : visible au survol sur
/// ordinateur, au toucher sur téléphone. Remplace les phrases d'instruction
/// posées sous les titres : l'écran reste net, l'aide reste à portée.
class InfoBulle extends StatelessWidget {
  const InfoBulle(this.message, {this.taille = 18, this.couleur = AppColors.slate, super.key});

  final String message;
  final double taille;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: message,
      triggerMode: kIsWeb ? TooltipTriggerMode.longPress : TooltipTriggerMode.tap,
      waitDuration: const Duration(milliseconds: 250),
      showDuration: const Duration(seconds: 6),
      preferBelow: true,
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      textStyle: AppTypography.secondary.copyWith(color: AppColors.surface, fontSize: 13, height: 1.4),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppSpacing.xs)),
      child: MouseRegion(
        cursor: SystemMouseCursors.help,
        child: Semantics(
          label: message,
          child: Icon(Icons.info_outline_rounded, size: taille, color: couleur.withValues(alpha: 0.8)),
        ),
      ),
    );
  }
}

/// Un chiffre clé : libellé, valeur, et sa couleur de sens.
class ChiffreCle {
  const ChiffreCle({required this.libelle, required this.valeur, this.icone, this.couleur = AppColors.ink, this.detail});

  final String libelle;
  final String valeur;
  final IconData? icone;
  final Color couleur;
  final String? detail;
}

/// Bande de chiffres clés en tête d'écran (bureau) : une carte, des
/// colonnes séparées par un filet.
class BandeChiffres extends StatelessWidget {
  const BandeChiffres({required this.chiffres, super.key});

  final List<ChiffreCle> chiffres;

  /// En dessous, un chiffre passe à la ligne : deux par rangée, puis un.
  static const _largeurChiffreMin = 190.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(color: AppColors.line),
      ),
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final parRangee = (contraintes.maxWidth / _largeurChiffreMin).floor().clamp(1, chiffres.length);
          // 3 sur 4 laisserait un orphelin : on équilibre (2 + 2).
          final colonnes = parRangee >= chiffres.length ? chiffres.length : (parRangee >= 2 ? 2 : 1);
          Widget rangee(List<ChiffreCle> lot) => IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < colonnes; i++) ...[
                      if (i > 0) const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                      Expanded(child: i < lot.length ? _Chiffre(lot[i]) : const SizedBox.shrink()),
                    ],
                  ],
                ),
              );
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var debut = 0; debut < chiffres.length; debut += colonnes) ...[
                if (debut > 0) const Divider(height: 1, thickness: 1, color: AppColors.line),
                rangee(chiffres.sublist(debut, (debut + colonnes).clamp(0, chiffres.length))),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Chiffre extends StatelessWidget {
  const _Chiffre(this.chiffre);

  final ChiffreCle chiffre;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (chiffre.icone != null) ...[
                Icon(chiffre.icone, size: 16, color: chiffre.couleur == AppColors.ink ? AppColors.slate : chiffre.couleur),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: Text(chiffre.libelle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(chiffre.valeur, maxLines: 1, style: AppTypography.amount.copyWith(fontSize: 22, color: chiffre.couleur, fontWeight: FontWeight.w700)),
          ),
          if (chiffre.detail != null)
            Text(chiffre.detail!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.micro.copyWith(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

/// Colonne d'un [TableauDonnees].
class ColonneTableau<T> {
  const ColonneTableau({
    required this.libelle,
    required this.cellule,
    this.flex = 2,
    this.largeur,
    this.alignement = Alignment.centerLeft,
    this.tri,
    this.marge = EdgeInsets.zero,
    this.masquerSous,
  });

  /// Largeur du tableau sous laquelle la colonne disparaît (fenêtre étroite) :
  /// les colonnes secondaires cèdent la place, l'essentiel reste lisible.
  final double? masquerSous;

  final String libelle;
  final Widget Function(T ligne) cellule;
  final int flex;

  /// Largeur fixe (actions, statut) ; sinon la colonne prend [flex] parts.
  final double? largeur;
  final Alignment alignement;

  /// Ordre de la colonne : l'en-tête devient cliquable.
  final Comparator<T>? tri;

  /// Marge intérieure, en-tête et cellules (sépare deux colonnes voisines).
  final EdgeInsets marge;
}

/// Tableau de bureau : en-tête discret, lignes aérées qui s'éclairent au
/// survol, tri par colonne, pagination en pied (« 1–10 sur 42 »).
class TableauDonnees<T> extends StatefulWidget {
  const TableauDonnees({
    required this.colonnes,
    required this.lignes,
    this.onTap,
    this.taillePage = 10,
    this.vide,
    this.hauteurLigne = 64,
    this.estChoisie,
    super.key,
  });

  /// Ligne affichée dans un panneau voisin : elle reste éclairée.
  final bool Function(T ligne)? estChoisie;

  final List<ColonneTableau<T>> colonnes;
  final List<T> lignes;
  final ValueChanged<T>? onTap;
  final int taillePage;
  final Widget? vide;
  final double hauteurLigne;

  @override
  State<TableauDonnees<T>> createState() => _TableauDonneesState<T>();
}

class _TableauDonneesState<T> extends State<TableauDonnees<T>> {
  var _page = 0;
  int? _colonneTri;
  var _croissant = true;

  @override
  void didUpdateWidget(TableauDonnees<T> ancien) {
    super.didUpdateWidget(ancien);
    // Filtre ou onglet changé : retour en première page si celle-ci n'existe plus.
    if (_page * widget.taillePage >= widget.lignes.length) _page = 0;
  }

  List<T> get _triees {
    final lignes = List.of(widget.lignes);
    final tri = _colonneTri == null ? null : widget.colonnes[_colonneTri!].tri;
    if (tri != null) lignes.sort((a, b) => _croissant ? tri(a, b) : tri(b, a));
    return lignes;
  }

  Widget _cellule(ColonneTableau<T> c, Widget enfant) {
    // Le contenu d'une cellule réduit plutôt que de passer à la ligne au
    // milieu d'un montant (« 25 000 FC / FA »).
    final cadre = Padding(
      padding: c.marge,
      child: Align(
        alignment: c.alignement,
        child: enfant is Text && enfant.overflow == null ? FittedBox(fit: BoxFit.scaleDown, alignment: c.alignement, child: enfant) : enfant,
      ),
    );
    return c.largeur != null ? SizedBox(width: c.largeur, child: cadre) : Expanded(flex: c.flex, child: cadre);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, contraintes) => _tableau(context, contraintes.maxWidth));
  }

  Widget _tableau(BuildContext context, double largeur) {
    final colonnes = [
      for (var i = 0; i < widget.colonnes.length; i++)
        if (widget.colonnes[i].masquerSous == null || largeur >= widget.colonnes[i].masquerSous!) i,
    ];
    final total = widget.lignes.length;
    final debut = _page * widget.taillePage;
    final visibles = _triees.skip(debut).take(widget.taillePage).toList();

    final entete = Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        // En-tête teinté, distinct de la page comme des lignes.
        // En-tête bleu nuit de la marque, libellés clairs.
        color: AppColors.ink,
        border: const Border(bottom: BorderSide(color: AppColors.ink)),
      ),
      child: Row(
        children: [
          for (final i in colonnes)
            _cellule(
              widget.colonnes[i],
              _EnTeteColonne(
                libelle: widget.colonnes[i].libelle,
                actif: _colonneTri == i,
                croissant: _croissant,
                onTap: widget.colonnes[i].tri == null
                    ? null
                    : () => setState(() {
                          if (_colonneTri == i) {
                            _croissant = !_croissant;
                          } else {
                            _colonneTri = i;
                            _croissant = true;
                          }
                        }),
              ),
            ),
          if (widget.onTap != null) const SizedBox(width: 28),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(color: AppColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            entete,
            if (total == 0)
              Padding(padding: const EdgeInsets.all(AppSpacing.xl), child: widget.vide ?? const SizedBox.shrink())
            else
              for (var i = 0; i < visibles.length; i++)
                _LigneTableau(
                  hauteur: widget.hauteurLigne,
                  derniere: i == visibles.length - 1,
                  choisie: widget.estChoisie?.call(visibles[i]) ?? false,
                  onTap: widget.onTap == null ? null : () => widget.onTap!(visibles[i]),
                  children: [for (final c in colonnes) _cellule(widget.colonnes[c], widget.colonnes[c].cellule(visibles[i]))],
                ),
            if (total > widget.taillePage)
              DecoratedBox(
                decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line))),
                child: BarrePagination(
                  page: _page,
                  taillePage: widget.taillePage,
                  total: total,
                  onPage: (p) => setState(() => _page = p),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EnTeteColonne extends StatelessWidget {
  const _EnTeteColonne({required this.libelle, required this.actif, required this.croissant, required this.onTap});

  final String libelle;
  final bool actif;
  final bool croissant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.overline.copyWith(fontSize: 11.5, color: actif ? AppColors.surface : AppColors.onInkMuted);
    final texte = Text(libelle.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
    if (onTap == null) return texte;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.xxs),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: texte),
            const SizedBox(width: 2),
            Icon(
              actif ? (croissant ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded) : Icons.unfold_more_rounded,
              size: 14,
              color: actif ? AppColors.accent : AppColors.onInkMuted.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _LigneTableau extends StatefulWidget {
  const _LigneTableau({required this.children, required this.hauteur, required this.derniere, this.choisie = false, this.onTap});

  final bool choisie;
  final List<Widget> children;
  final double hauteur;
  final bool derniere;
  final VoidCallback? onTap;

  @override
  State<_LigneTableau> createState() => _LigneTableauState();
}

class _LigneTableauState extends State<_LigneTableau> {
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    final cliquable = widget.onTap != null;
    return MouseRegion(
      cursor: cliquable ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _survol = true),
      onExit: (_) => setState(() => _survol = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          constraints: BoxConstraints(minHeight: widget.hauteur),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: widget.choisie
                ? AppColors.indigoSoft
                : _survol && cliquable
                    ? AppColors.indigoSoft.withValues(alpha: 0.55)
                    : AppColors.surface,
            border: Border(
              left: BorderSide(color: widget.choisie ? AppColors.indigo : Colors.transparent, width: 3),
              bottom: widget.derniere ? BorderSide.none : const BorderSide(color: AppColors.line),
            ),
          ),
          child: Row(
            children: [
              ...widget.children,
              if (cliquable)
                SizedBox(
                  width: 28,
                  child: Icon(Icons.chevron_right_rounded, size: 20, color: _survol ? AppColors.indigo : AppColors.slate.withValues(alpha: 0.5)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoutonPage extends StatelessWidget {
  const _BoutonPage({required this.numero, required this.actif, required this.onTap});

  final int numero;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Material(
        color: actif ? AppColors.ink : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.xs),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          onTap: actif ? null : onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Center(
              child: Text(
                '$numero',
                style: AppTypography.label.copyWith(color: actif ? AppColors.surface : AppColors.ink, fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cellule principale d'une ligne : pastille d'initiales (ou icône), titre
/// et sous-titre sur une ligne chacun.
class CelluleTitre extends StatelessWidget {
  const CelluleTitre({required this.titre, this.sousTitre, this.initiales, this.icone, this.couleur = AppColors.indigo, super.key});

  final String titre;
  final String? sousTitre;
  final String? initiales;
  final IconData? icone;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    final pastille = initiales != null || icone != null;
    return Row(
      children: [
        if (pastille) ...[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: couleur.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppSpacing.sm)),
            child: icone != null
                ? Icon(icone, size: 18, color: couleur)
                : Text(initiales!, style: AppTypography.label.copyWith(color: couleur, fontSize: 13)),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.label.copyWith(fontSize: 14.5)),
              if (sousTitre != null)
                Text(sousTitre!, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }
}

/// Initiales d'un nom (« Jean Fouda » → « JF »).
String initialesDe(String nom) {
  final mots = nom.trim().split(RegExp(r'\s+')).where((m) => m.isNotEmpty).toList();
  if (mots.isEmpty) return '?';
  return (mots.first[0] + (mots.length > 1 ? mots.last[0] : '')).toUpperCase();
}

/// Avancement compact pour un tableau : barre fine et « 80 000 / 240 000 ».
class CelluleProgression extends StatelessWidget {
  const CelluleProgression({required this.valeur, required this.total, required this.texte, this.couleur = AppColors.success, super.key});

  final int valeur;
  final int total;
  final String texte;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    final part = total <= 0 ? 0.0 : (valeur / total).clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(texte, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 12.5, fontFeatures: const [FontFeature.tabularFigures()])),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: part, minHeight: 5, color: couleur, backgroundColor: AppColors.line),
        ),
      ],
    );
  }
}

/// Champ de recherche compact des barres d'outils de bureau.
class ChampRecherche extends StatelessWidget {
  const ChampRecherche({required this.indice, required this.onChanged, this.largeur = 300, super.key});

  final String indice;
  final ValueChanged<String> onChanged;
  final double largeur;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: largeur,
      height: 42,
      child: TextField(
        onChanged: onChanged,
        style: AppTypography.body.copyWith(fontSize: 14.5),
        decoration: InputDecoration(
          hintText: indice,
          isDense: true,
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm), borderSide: const BorderSide(color: AppColors.line)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm), borderSide: const BorderSide(color: AppColors.line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm), borderSide: const BorderSide(color: AppColors.indigo, width: 1.5)),
        ),
      ),
    );
  }
}


/// Pied de pagination : « 13–24 sur 42 », précédent, numéros, suivant.
class BarrePagination extends StatelessWidget {
  const BarrePagination({required this.page, required this.taillePage, required this.total, required this.onPage, super.key});

  final int page;
  final int taillePage;
  final int total;
  final ValueChanged<int> onPage;

  /// Au plus sept repères : 1 … 4 5 6 … 12 (`null` : ellipse).
  static List<int?> _pagesVisibles(int page, int pages) {
    if (pages <= 7) return [for (var i = 0; i < pages; i++) i];
    final autour = {0, pages - 1, page - 1, page, page + 1}.where((p) => p >= 0 && p < pages).toList()..sort();
    final resultat = <int?>[];
    for (var i = 0; i < autour.length; i++) {
      if (i > 0 && autour[i] - autour[i - 1] > 1) resultat.add(null);
      resultat.add(autour[i]);
    }
    return resultat;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = (total / taillePage).ceil().clamp(1, 1 << 20);
    final debut = page * taillePage;
    return SizedBox(
      height: 52,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            Text(l10n.tablePageRange(debut + 1, (debut + taillePage).clamp(0, total), total), style: AppTypography.secondary.copyWith(fontSize: 13)),
            const Spacer(),
            IconButton(
              tooltip: l10n.tablePrevious,
              onPressed: page > 0 ? () => onPage(page - 1) : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            for (final p in _pagesVisibles(page, pages))
              p == null
                  ? const Padding(padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxs), child: Text('…'))
                  : _BoutonPage(numero: p + 1, actif: p == page, onTap: () => onPage(p)),
            IconButton(
              tooltip: l10n.tableNext,
              onPressed: page < pages - 1 ? () => onPage(page + 1) : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filtre déroulant à choix multiple (bureau) : « Statut : Tous ▾ ». Le menu
/// reste ouvert pendant qu'on coche ; « Tous » vide le choix. Ensemble vide :
/// aucun filtre. Tout cocher revient à « Tous ».
class FiltreDeroulant<T> extends StatelessWidget {
  const FiltreDeroulant({
    required this.libelle,
    required this.options,
    required this.choisies,
    required this.etiquette,
    required this.onChanged,
    this.compte,
    super.key,
  });

  final String libelle;
  final List<T> options;
  final Set<T> choisies;
  final String Function(T option) etiquette;
  final ValueChanged<Set<T>> onChanged;

  /// Nombre d'éléments par option, affiché à droite (facultatif).
  final int Function(T option)? compte;

  void _basculer(T option) {
    final suivantes = {...choisies};
    if (!suivantes.remove(option)) suivantes.add(option);
    onChanged(suivantes.length == options.length ? <T>{} : suivantes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final valeur = choisies.isEmpty
        ? l10n.filterAll
        : choisies.length == 1
            ? etiquette(choisies.first)
            : l10n.filterSelectedCount(choisies.length);
    Widget ligne(String texte, int? nombre) => ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 180),
          child: Row(
            children: [
              Expanded(child: Text(texte, style: AppTypography.body.copyWith(fontSize: 14))),
              if (nombre != null) ...[
                const SizedBox(width: AppSpacing.md),
                Text('$nombre', style: AppTypography.secondary.copyWith(fontSize: 13, fontFeatures: const [FontFeature.tabularFigures()])),
              ],
            ],
          ),
        );
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        CheckboxMenuButton(
          value: choisies.isEmpty,
          closeOnActivate: false,
          onChanged: (_) => onChanged(<T>{}),
          child: ligne(l10n.filterAll, null),
        ),
        const Divider(height: 1),
        for (final o in options)
          CheckboxMenuButton(
            value: choisies.contains(o),
            closeOnActivate: false,
            onChanged: (_) => _basculer(o),
            child: ligne(etiquette(o), compte?.call(o)),
          ),
      ],
      builder: (context, controleur, _) {
        final filtre = choisies.isNotEmpty;
        return Material(
          color: filtre ? AppColors.indigoSoft : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.sm),
            side: BorderSide(color: filtre ? AppColors.indigo.withValues(alpha: 0.5) : AppColors.slate.withValues(alpha: 0.35)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.sm),
            onTap: () => controleur.isOpen ? controleur.close() : controleur.open(),
            child: SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$libelle : ', maxLines: 1, style: AppTypography.secondary.copyWith(fontSize: 13.5)),
                    Flexible(
                      child: Text(
                        valeur,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(fontSize: 13.5, color: filtre ? AppColors.indigo : AppColors.ink),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.expand_more_rounded, size: 18, color: filtre ? AppColors.indigo : AppColors.slate),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Quitte le panneau latéral pour la fiche complète : le panneau se ferme
/// d'abord, puis la page s'ouvre. [context] peut être celui de la page sous
/// le panneau : le panneau vit sur le navigateur racine, pas sur celui de la
/// coque, d'où la recherche explicite.
void ouvrirDepuisPanneau(BuildContext context, String chemin) {
  final routeur = GoRouter.of(context);
  Navigator.of(context, rootNavigator: true).popUntil((route) => route is! PopupRoute);
  routeur.push(chemin);
}

/// Panneau de détail qui glisse depuis la droite, par-dessus un tableau
/// (bureau) : titre, bouton de fermeture, contenu défilant.
Future<void> ouvrirPanneauLateral(BuildContext context, {required String titre, required Widget contenu, double largeur = 480}) {
  final l10n = context.l10n;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.panelClose,
    barrierColor: AppColors.ink.withValues(alpha: 0.28),
    transitionDuration: AppMotion.medium,
    transitionBuilder: (_, animation, _, enfant) => SlideTransition(
      position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: animation, curve: AppMotion.drawer)),
      child: enfant,
    ),
    pageBuilder: (contexte, _, _) => Align(
      alignment: Alignment.centerRight,
      child: DecoratedBox(
        // Ombre douce plutôt qu'une élévation : un bord net, sans barre sombre.
        decoration: const BoxDecoration(
          color: AppColors.canvas,
          border: Border(left: BorderSide(color: AppColors.line)),
          boxShadow: AppShadows.floating,
        ),
        child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: largeur.clamp(0, MediaQuery.sizeOf(contexte).width * 0.92),
          height: double.infinity,
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, 0),
                  child: Row(
                    children: [
                      Expanded(child: Text(titre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.sectionTitle)),
                      IconButton(
                        tooltip: l10n.panelClose,
                        onPressed: () => Navigator.of(contexte).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
                    child: contenu,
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
