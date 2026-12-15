import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/tableau.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

enum _Vue { equipements, boutiques }

enum _Tri { prixCroissant, prixDecroissant, mensualite }

/// « Ou 6 × 30 000/mois » : le plan d'un produit en une ligne.
/// Catégorie d'un article : la sienne, à défaut celle de sa boutique (une
/// boutique vend dans plusieurs catégories).
CategorieBoutique categorieArticle(ArticleMarche a) => a.produit.categorie ?? a.boutique.categorie;

String texteCredit(AppLocalizations l10n, Produit p) => p.periodicite == PeriodiciteAchat.mensuelle
    ? l10n.marketCreditMonthly(p.echeances, formatNumber(p.montantEcheance))
    : l10n.marketCreditWeekly(p.echeances, formatNumber(p.montantEcheance));

/// Le marché : les équipements des boutiques qui vendent à crédit. Une
/// question : « où trouver ce qu'il me faut, en payant petit à petit ? ».
///
/// * iOS / Android : recherche, « Équipements / Boutiques », catégories en
///   puces, liste d'équipements (prix comptant et plan à crédit).
/// * Bureau : bannière de recherche, catégories et prix maximum à gauche,
///   tableau des équipements à droite.
class MarchePage extends ConsumerStatefulWidget {
  const MarchePage({super.key});

  @override
  ConsumerState<MarchePage> createState() => _MarchePageState();
}

class _MarchePageState extends ConsumerState<MarchePage> {
  final _recherche = TextEditingController();
  _Vue _vue = _Vue.equipements;
  _Tri _tri = _Tri.prixCroissant;
  CategorieBoutique? _categorie;
  int? _prixMax;

  /// Seulement ce qui peut être remis tout de suite.
  var _enStockSeul = false;

  /// Bureau : vitrine en grille (par défaut) ou tableau ; page affichée.
  var _grille = true;
  var _page = 0;
  static const _parPage = 12;

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  bool _correspond(String texte) {
    final q = _recherche.text.trim().toLowerCase();
    return q.isEmpty || texte.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final boutiquesAsync = ref.watch(boutiquesMarcheProvider);
    final catalogueAsync = ref.watch(catalogueMarcheProvider);

    Future<void> rafraichir() async {
      ref.invalidate(boutiquesMarcheProvider);
      await ref.read(catalogueMarcheProvider.future);
    }

    final actions = [
      if (style != StyleAppli.bureau)
        ActionCarnet(libelle: l10n.purchasesTitle, icone: Icons.receipt_long_outlined, onTap: () => context.go(AppRouter.achatsPath)),
    ];

    if (boutiquesAsync.hasError || catalogueAsync.hasError) {
      return PageCarnet(
        titre: l10n.marketTitle,
        actions: actions,
        enfants: [
          ErrorView(
            message: messageErreurAuth(boutiquesAsync.error ?? catalogueAsync.error!),
            onRetry: () => ref.invalidate(boutiquesMarcheProvider),
          ),
        ],
      );
    }
    final boutiques = boutiquesAsync.value;
    final catalogue = catalogueAsync.value;
    if (boutiques == null || catalogue == null) {
      return PageCarnet(titre: l10n.marketTitle, actions: actions, enfants: const [LoadingView()]);
    }
    if (boutiques.isEmpty) {
      return PageCarnet(
        titre: l10n.marketTitle,
        actions: actions,
        enfants: [
          const SizedBox(height: AppSpacing.xl),
          EmptyState(
            icon: Icons.storefront_outlined,
            message: l10n.marketEmpty,
          ),
        ],
      );
    }

    // Toutes les catégories en vente : celles des produits et des boutiques.
    final categories = {
      for (final a in catalogue) categorieArticle(a),
      for (final b in boutiques) ...b.categories,
    }.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final articles = catalogue
        .where((a) => _categorie == null || categorieArticle(a) == _categorie)
        .where((a) => _prixMax == null || a.produit.prix <= _prixMax!)
        .where((a) => !_enStockSeul || a.produit.disponibilite == DisponibiliteProduit.enStock)
        .where((a) => _correspond('${a.produit.nom} ${a.boutique.nom} ${a.boutique.ville}'))
        .toList();
    switch (_tri) {
      case _Tri.prixDecroissant:
        articles.sort((a, b) => b.produit.prix.compareTo(a.produit.prix));
      case _Tri.mensualite:
        articles.sort((a, b) => a.produit.montantEcheance.compareTo(b.produit.montantEcheance));
      case _Tri.prixCroissant:
        articles.sort((a, b) => a.produit.prix.compareTo(b.produit.prix));
    }
    final boutiquesVisibles = boutiques
        .where((b) => _categorie == null || b.categories.contains(_categorie))
        .where((b) => _correspond('${b.nom} ${b.lieu} ${b.description ?? ''}'))
        .toList();

    final segment = SegmentCarnet<_Vue>(
      valeurs: _Vue.values,
      choisie: _vue,
      libelle: (v) => switch (v) {
        _Vue.equipements => l10n.marketTabProducts(catalogue.length),
        _Vue.boutiques => l10n.marketTabShops(boutiques.length),
      },
      onChanged: (v) => setState(() => _vue = v),
    );

    final triBouton = TextButton.icon(
      onPressed: () => setState(() => _tri = _tri == _Tri.prixDecroissant ? _Tri.prixCroissant : _Tri.prixDecroissant),
      icon: const Icon(Icons.swap_vert_rounded, size: 18),
      label: Text(_tri == _Tri.prixDecroissant ? l10n.marketSortPriceDown : l10n.marketSortPriceUp, maxLines: 1, overflow: TextOverflow.ellipsis),
    );

    if (style == StyleAppli.bureau) {
      final prixPlafond = catalogue.isEmpty ? 0 : catalogue.map((a) => a.produit.prix).reduce((a, b) => a > b ? a : b);
      return RefreshIndicator(
        onRefresh: rafraichir,
        child: PageCarnet(
          titre: l10n.marketTitle,
          enfants: [
            _Banniere(
              recherche: _recherche,
              onChanged: () => setState(() {}),
              suggestions: [
                for (final a in catalogue.take(1)) a.produit.nom.split(' ').first.toLowerCase(),
                for (final b in boutiques.take(1)) b.ville,
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Grand écran : filtres à gauche. Écran moyen (fenêtre réduite,
            // portable avec barre latérale) : les filtres passent en une ligne
            // au-dessus, le tableau prend toute la largeur.
            LayoutBuilder(
              builder: (context, contraintes) {
                final etroit = contraintes.maxWidth < 960;
                Widget filtres({required bool enLigne}) => _FiltresLateraux(
                      catalogue: catalogue,
                      categories: categories,
                      categorie: _categorie,
                      onCategorie: (c) => setState(() {
                        _page = 0;
                        _categorie = c;
                      }),
                      prixPlafond: prixPlafond,
                      prixMax: _prixMax,
                      onPrixMax: (p) => setState(() {
                        _page = 0;
                        _prixMax = p;
                      }),
                      enStockSeul: _enStockSeul,
                      onEnStockSeul: (v) => setState(() {
                        _page = 0;
                        _enStockSeul = v;
                      }),
                      enLigne: enLigne,
                    );
                final pages = (articles.length / _parPage).ceil().clamp(1, 1 << 20);
                final page = _page.clamp(0, pages - 1);
                final vitrine = articles.skip(page * _parPage).take(_parPage).toList();
                final resultats = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: AppSpacing.sm,
                        children: [
                          segment,
                          if (_vue == _Vue.equipements)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _MenuTri(
                                  tri: _tri,
                                  onChanged: (t) => setState(() {
                                    _tri = t;
                                    _page = 0;
                                  }),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                _BasculeVue(grille: _grille, onChanged: (g) => setState(() => _grille = g)),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_vue == _Vue.equipements)
                        if (articles.isEmpty)
                          EmptyState(icon: Icons.search_off_rounded, message: l10n.marketNoProductResult, compact: true)
                        else if (_grille) ...[
                          GrilleAdaptative(
                            largeurMinCase: 220,
                            maxColonnes: 4,
                            espacement: AppSpacing.md,
                            children: [for (final a in vitrine) _CarteArticle(article: a)],
                          ),
                          if (articles.length > _parPage) ...[
                            const SizedBox(height: AppSpacing.md),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(AppSpacing.md),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: BarrePagination(
                                page: page,
                                taillePage: _parPage,
                                total: articles.length,
                                onPage: (p) => setState(() => _page = p),
                              ),
                            ),
                          ],
                        ] else
                          _TableauArticles(articles: articles)
                      else
                        boutiquesVisibles.isEmpty
                            ? EmptyState(icon: Icons.search_off_rounded, message: l10n.marketNoResult, compact: true)
                            : GrilleAdaptative(
                                largeurMinCase: 300,
                                maxColonnes: 3,
                                espacement: AppSpacing.sm,
                                children: [for (final b in boutiquesVisibles) _CarteBoutique(boutique: b)],
                              ),
                    ],
                  );
                if (etroit) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [filtres(enLigne: true), const SizedBox(height: AppSpacing.lg), resultats],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 240, child: filtres(enLigne: false)),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: resultats),
                  ],
                );
              },
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: rafraichir,
      child: PageCarnet(
        titre: l10n.marketTitle,
        actions: actions,
        enfants: [
          _ChampRecherche(
            controleur: _recherche,
            indication: _vue == _Vue.equipements ? l10n.marketSearchProductsHint : l10n.marketSearchHint,
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          segment,
          if (categories.length > 1) ...[
            const SizedBox(height: AppSpacing.sm),
            _PucesCategories(
              categories: categories,
              choisie: _categorie,
              onChanged: (c) => setState(() => _categorie = c),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          if (_vue == _Vue.equipements) ...[
            Row(
              children: [
                Expanded(child: Text(l10n.marketProductsCount(articles.length), style: AppTypography.secondary)),
                triBouton,
              ],
            ),
            if (articles.isEmpty)
              EmptyState(icon: Icons.search_off_rounded, message: l10n.marketNoProductResult, compact: true)
            else
              ListeGroupee(
                marge: false,
                retrait: style == StyleAppli.android ? 0 : 84,
                enfants: [for (final a in articles) _LigneArticle(article: a)],
              ),
          ] else if (boutiquesVisibles.isEmpty)
            EmptyState(icon: Icons.search_off_rounded, message: l10n.marketNoResult, compact: true)
          else
            ListeGroupee(
              retrait: style == StyleAppli.android ? 0 : 84,
              enfants: [for (final b in boutiquesVisibles) _LigneBoutique(boutique: b)],
            ),
        ],
      ),
    );
  }
}

class _ChampRecherche extends StatelessWidget {
  const _ChampRecherche({required this.controleur, required this.indication, required this.onChanged});

  final TextEditingController controleur;
  final String indication;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final ios = context.styleAppli == StyleAppli.ios;
    final bord = OutlineInputBorder(
      borderRadius: BorderRadius.circular(ios ? AppSpacing.sm : 28),
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: controleur,
      onChanged: (_) => onChanged(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: indication,
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        fillColor: ios ? AppColors.sand : AppColors.surface,
        border: bord,
        enabledBorder: bord,
        focusedBorder: bord.copyWith(borderSide: const BorderSide(color: AppColors.indigo, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        suffixIcon: controleur.text.isEmpty
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  controleur.clear();
                  onChanged();
                },
              ),
      ),
    );
  }
}

/// Catégories en puces (une rangée qui défile au doigt).
class _PucesCategories extends StatelessWidget {
  const _PucesCategories({required this.categories, required this.choisie, required this.onChanged});

  final List<CategorieBoutique> categories;
  final CategorieBoutique? choisie;
  final ValueChanged<CategorieBoutique?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget puce(String libelle, bool actif, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: ChoiceChip(
            label: Text(libelle),
            selected: actif,
            onSelected: (_) => onTap(),
            showCheckmark: false,
            selectedColor: AppColors.ink,
            backgroundColor: AppColors.surface,
            labelStyle: AppTypography.label.copyWith(color: actif ? AppColors.surface : AppColors.ink, fontWeight: FontWeight.w600),
            side: BorderSide(color: actif ? AppColors.ink : AppColors.line),
            shape: const StadiumBorder(),
          ),
        );
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          puce(l10n.marketAllCategories, choisie == null, () => onChanged(null)),
          for (final c in categories) puce(c.label(l10n), choisie == c, () => onChanged(choisie == c ? null : c)),
        ],
      ),
    );
  }
}

class _LigneArticle extends StatelessWidget {
  const _LigneArticle({required this.article});

  final ArticleMarche article;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = article.produit;
    final b = article.boutique;
    return LigneCarnet(
      tete: VisuelProduit(graine: p.nom, categorie: categorieArticle(article), taille: 56, rayon: AppSpacing.sm),
      titre: p.nom,
      sousTitre: [
        p.disponibilite == DisponibiliteProduit.surCommande ? '${b.nom} · ${l10n.productAvailabilityOnOrder}' : b.nom,
        texteCredit(l10n, p),
      ].join('\n'),
      // Un très gros montant rétrécit au lieu de pousser le nom hors de l'écran.
      fin: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 112),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Text(formatNumber(p.prix), style: AppTypography.amountInline.copyWith(fontSize: 17, fontWeight: FontWeight.w800)),
        ),
      ),
      onTap: () => context.push(AppRouter.demandeAchatPath(b.id, p.id)),
    );
  }
}

class _LigneBoutique extends StatelessWidget {
  const _LigneBoutique({required this.boutique});

  final BoutiqueMarche boutique;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LigneCarnet(
      tete: VisuelProduit(graine: boutique.nom, categorie: boutique.categorie, taille: 56, rayon: AppSpacing.sm),
      titre: boutique.nom,
      sousTitre: '${boutique.categories.map((c) => c.label(l10n)).join(', ')} · ${boutique.lieu}\n${l10n.marketShopSummary(boutique.nombreProduits, formatAmount(boutique.prixMin))}',
      onTap: () => context.push(AppRouter.boutiqueMarchePath(boutique.id)),
    );
  }
}

/// Bannière nuit du bureau : accroche, recherche, suggestions.
class _Banniere extends StatelessWidget {
  const _Banniere({required this.recherche, required this.onChanged, required this.suggestions});

  final TextEditingController recherche;
  final VoidCallback onChanged;
  final List<String> suggestions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pilules = [
      for (final s in suggestions)
        Material(
          color: Colors.white.withValues(alpha: 0.1),
          shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: 0.18))),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () {
              recherche.text = s;
              onChanged();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs + 2),
              child: Text(s, style: AppTypography.label.copyWith(color: AppColors.surface, fontSize: 13)),
            ),
          ),
        ),
    ];
    return CarteNuit(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(AppSpacing.xs)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 14, color: AppColors.accent),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(l10n.marketProtected, style: AppTypography.micro.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.marketHeadline,
                  style: AppTypography.pageTitle.copyWith(color: AppColors.surface, fontSize: 28, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -0.8),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(l10n.marketBannerText, style: AppTypography.onBrand.copyWith(color: AppColors.onInkMuted, fontSize: 14.5)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: recherche,
                  onChanged: (_) => onChanged(),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.marketSearchProductsHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.sm), borderSide: BorderSide.none),
                  ),
                ),
                if (pilules.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [Text(l10n.marketTry, style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted, fontSize: 13)), ...pilules],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Colonne de gauche du bureau : catégories (avec leur nombre) et prix maximum.
class _FiltresLateraux extends StatelessWidget {
  const _FiltresLateraux({
    required this.catalogue,
    required this.categories,
    required this.categorie,
    required this.onCategorie,
    required this.prixPlafond,
    required this.prixMax,
    required this.onPrixMax,
    required this.enStockSeul,
    required this.onEnStockSeul,
    this.enLigne = false,
  });

  final bool enStockSeul;
  final ValueChanged<bool> onEnStockSeul;

  /// Écran moyen : catégories en puces sur une ligne, prix à côté.
  final bool enLigne;

  final List<ArticleMarche> catalogue;
  final List<CategorieBoutique> categories;
  final CategorieBoutique? categorie;
  final ValueChanged<CategorieBoutique?> onCategorie;
  final int prixPlafond;
  final int? prixMax;
  final ValueChanged<int?> onPrixMax;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final titre = AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700);
    Widget ligne(String libelle, int nombre, bool actif, VoidCallback onTap) => Material(
          color: actif ? AppColors.sand : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(child: Text(libelle, style: AppTypography.body.copyWith(fontWeight: actif ? FontWeight.w700 : FontWeight.w500))),
                  Text('$nombre', style: AppTypography.secondary),
                ],
              ),
            ),
          ),
        );
    final valeur = (prixMax ?? prixPlafond).toDouble();
    if (enLigne) {
      Widget puce(String libelle, int nombre, bool actif, VoidCallback onTap) => ChoiceChip(
            label: Text('$libelle  $nombre'),
            selected: actif,
            showCheckmark: false,
            onSelected: (_) => onTap(),
          );
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.line),
        ),
        child: Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                puce(l10n.marketAllCategories, catalogue.length, categorie == null, () => onCategorie(null)),
                for (final c in categories)
                  puce(c.label(l10n), catalogue.where((a) => categorieArticle(a) == c).length, categorie == c,
                      () => onCategorie(categorie == c ? null : c)),
              ],
            ),
            FilterChip(
              label: Text(l10n.marketInStockOnly),
              selected: enStockSeul,
              onSelected: onEnStockSeul,
            ),
            if (prixPlafond > 0)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.marketMaxPrice.toUpperCase(), style: titre),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Slider(
                        value: valeur,
                        min: 0,
                        max: prixPlafond.toDouble(),
                        divisions: 20,
                        activeColor: AppColors.ink,
                        inactiveColor: AppColors.sand,
                        label: formatAmount(valeur.round()),
                        onChanged: (v) => onPrixMax(v >= prixPlafond ? null : v.round()),
                      ),
                    ),
                    Text(formatNumber(valeur.round()), style: AppTypography.amountInline.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.marketCategories.toUpperCase(), style: titre),
        const SizedBox(height: AppSpacing.xs),
        ligne(l10n.marketAllCategories, catalogue.length, categorie == null, () => onCategorie(null)),
        for (final c in categories)
          ligne(c.label(l10n), catalogue.where((a) => categorieArticle(a) == c).length, categorie == c, () => onCategorie(categorie == c ? null : c)),
        if (prixPlafond > 0) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.marketMaxPrice.toUpperCase(), style: titre),
          const SizedBox(height: AppSpacing.xs),
          Text(formatAmount(valeur.round()), style: AppTypography.amountInline.copyWith(fontSize: 20, fontWeight: FontWeight.w800)),
          Slider(
            value: valeur,
            min: 0,
            max: prixPlafond.toDouble(),
            divisions: 20,
            activeColor: AppColors.ink,
            inactiveColor: AppColors.sand,
            label: formatAmount(valeur.round()),
            onChanged: (v) => onPrixMax(v >= prixPlafond ? null : v.round()),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          dense: true,
          value: enStockSeul,
          onChanged: onEnStockSeul,
          title: Text(l10n.marketInStockOnly, style: AppTypography.body),
        ),
      ],
    );
  }
}

/// Tableau des équipements (bureau, vue liste) : tableau partagé, trié,
/// paginé.
class _TableauArticles extends StatelessWidget {
  const _TableauArticles({required this.articles});

  final List<ArticleMarche> articles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TableauDonnees<ArticleMarche>(
      lignes: articles,
      taillePage: 12,
      onTap: (a) => context.push(AppRouter.demandeAchatPath(a.boutique.id, a.produit.id)),
      colonnes: [
        ColonneTableau(
          libelle: l10n.marketColProduct,
          flex: 5,
          tri: (a, b) => a.produit.nom.toLowerCase().compareTo(b.produit.nom.toLowerCase()),
          cellule: (a) => Row(
            children: [
              VisuelProduit(graine: a.produit.nom, categorie: categorieArticle(a), taille: 40, rayon: AppSpacing.xs),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: CelluleTitre(
                  titre: a.produit.nom,
                  sousTitre: a.produit.disponibilite == DisponibiliteProduit.surCommande ? l10n.productAvailabilityOnOrder : categorieArticle(a).label(l10n),
                ),
              ),
            ],
          ),
        ),
        ColonneTableau(
          libelle: l10n.marketColShop,
          flex: 3,
          tri: (a, b) => a.boutique.nom.compareTo(b.boutique.nom),
          cellule: (a) => CelluleTitre(titre: a.boutique.nom, sousTitre: a.boutique.lieu),
        ),
        ColonneTableau(
          libelle: l10n.marketColCash,
          flex: 2,
          alignement: Alignment.centerRight,
          marge: const EdgeInsets.only(right: AppSpacing.lg),
          tri: (a, b) => a.produit.prix.compareTo(b.produit.prix),
          cellule: (a) => Text(formatAmount(a.produit.prix), style: AppTypography.amountInline.copyWith(fontSize: 14.5, fontWeight: FontWeight.w700)),
        ),
        ColonneTableau(
          libelle: l10n.marketColCredit,
          flex: 3,
          tri: (a, b) => a.produit.montantEcheance.compareTo(b.produit.montantEcheance),
          cellule: (a) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${a.produit.echeances} × ${formatNumber(a.produit.montantEcheance)}', style: AppTypography.amountInline.copyWith(fontSize: 14.5, color: AppColors.indigo)),
              Text(a.produit.periodicite == PeriodiciteAchat.mensuelle ? l10n.marketPerMonth : l10n.marketPerWeek, style: AppTypography.micro),
            ],
          ),
        ),
      ],
    );
  }
}

/// Carte d'un équipement dans la vitrine : visuel, badges, nom, boutique,
/// prix comptant et mensualité. Se soulève au survol.
class _CarteArticle extends StatefulWidget {
  const _CarteArticle({required this.article});

  final ArticleMarche article;

  @override
  State<_CarteArticle> createState() => _CarteArticleState();
}

class _CarteArticleState extends State<_CarteArticle> {
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = widget.article;
    final p = a.produit;
    void ouvrir() => context.push(AppRouter.demandeAchatPath(a.boutique.id, p.id));
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _survol = true),
      onExit: (_) => setState(() => _survol = false),
      child: GestureDetector(
        onTap: ouvrir,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          transform: Matrix4.translationValues(0, _survol ? -3 : 0, 0),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.md),
            border: Border.all(color: _survol ? AppColors.indigo.withValues(alpha: 0.35) : AppColors.line),
            boxShadow: _survol ? AppShadows.hover : const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  PhotoProduit(chemin: p.cheminPhoto, graine: p.nom, categorie: categorieArticle(a), taille: double.infinity, hauteur: 160, rayon: 0),
                  Positioned(
                    left: AppSpacing.sm,
                    top: AppSpacing.sm,
                    child: Wrap(
                      spacing: AppSpacing.xxs,
                      children: [
                        if (p.disponibilite == DisponibiliteProduit.surCommande) AppPill(label: l10n.productAvailabilityOnOrder, tone: AppTone.info),
                        if (p.garantieMois != null && p.garantieMois! > 0) AppPill(label: l10n.productWarrantyBadge(p.garantieMois!)),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${a.boutique.nom} · ${a.boutique.quartier ?? a.boutique.ville}'.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.overline.copyWith(fontSize: 10.5, letterSpacing: 0.6),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    SizedBox(
                      height: 42,
                      child: Text(p.nom, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong.copyWith(fontSize: 15, height: 1.35)),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(formatAmount(p.prix), maxLines: 1, style: AppTypography.amount.copyWith(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4)),
                    Text(
                      texteCredit(l10n, p),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.secondary.copyWith(color: AppColors.indigo, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: ouvrir,
                        style: FilledButton.styleFrom(
                          backgroundColor: _survol ? AppColors.ink : AppColors.indigoSoft,
                          foregroundColor: _survol ? AppColors.surface : AppColors.ink,
                          minimumSize: const Size(0, 40),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                          textStyle: AppTypography.label,
                        ),
                        child: Text(l10n.marketView, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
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

/// Tri de la vitrine : menu déroulant compact.
class _MenuTri extends StatelessWidget {
  const _MenuTri({required this.tri, required this.onChanged});

  final _Tri tri;
  final ValueChanged<_Tri> onChanged;

  String _libelle(AppLocalizations l10n, _Tri t) => switch (t) {
        _Tri.prixCroissant => l10n.marketSortPriceUp,
        _Tri.prixDecroissant => l10n.marketSortPriceDown,
        _Tri.mensualite => l10n.marketSortMonthly,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<_Tri>(
      initialValue: tri,
      onSelected: onChanged,
      tooltip: l10n.marketSortBy,
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [for (final t in _Tri.values) PopupMenuItem(value: t, child: Text(_libelle(l10n, t)))],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.sm),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.swap_vert_rounded, size: 18, color: AppColors.slate),
            const SizedBox(width: AppSpacing.xxs),
            Text('${l10n.marketSortBy} : ', style: AppTypography.secondary.copyWith(fontSize: 13.5)),
            Text(_libelle(l10n, tri), style: AppTypography.label.copyWith(fontSize: 13.5)),
            const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.slate),
          ],
        ),
      ),
    );
  }
}

/// Grille ou liste.
class _BasculeVue extends StatelessWidget {
  const _BasculeVue({required this.grille, required this.onChanged});

  final bool grille;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget bouton(bool valeur, IconData icone, String libelle) => Tooltip(
          message: libelle,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            onTap: () => onChanged(valeur),
            child: Container(
              width: 36,
              height: 32,
              decoration: BoxDecoration(
                color: grille == valeur ? AppColors.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.xs),
              ),
              child: Icon(icone, size: 18, color: grille == valeur ? AppColors.surface : AppColors.slate),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          bouton(true, Icons.grid_view_rounded, l10n.marketViewGrid),
          const SizedBox(width: 2),
          bouton(false, Icons.view_list_rounded, l10n.marketViewList),
        ],
      ),
    );
  }
}

class _CarteBoutique extends StatelessWidget {
  const _CarteBoutique({required this.boutique});

  final BoutiqueMarche boutique;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        onTap: () => context.push(AppRouter.boutiqueMarchePath(boutique.id)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppSpacing.cardRadius), border: Border.all(color: AppColors.line)),
          child: Row(
            children: [
              VisuelProduit(graine: boutique.nom, categorie: boutique.categorie, taille: 56, rayon: AppSpacing.sm),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(boutique.nom, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('${boutique.categories.map((c) => c.label(l10n)).join(', ')} · ${boutique.lieu}', style: AppTypography.secondary, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      l10n.marketShopSummary(boutique.nombreProduits, formatAmount(boutique.prixMin)),
                      style: AppTypography.micro.copyWith(color: AppColors.indigo),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
            ],
          ),
        ),
      ),
    );
  }
}
