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
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

enum _Vue { equipements, boutiques }

enum _Tri { prixCroissant, prixDecroissant }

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
    if (_tri == _Tri.prixDecroissant) {
      articles.sort((a, b) => b.produit.prix.compareTo(a.produit.prix));
    } else {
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
      onPressed: () => setState(() => _tri = _tri == _Tri.prixCroissant ? _Tri.prixDecroissant : _Tri.prixCroissant),
      icon: const Icon(Icons.swap_vert_rounded, size: 18),
      label: Text(_tri == _Tri.prixCroissant ? l10n.marketSortPriceUp : l10n.marketSortPriceDown),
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
                      onCategorie: (c) => setState(() => _categorie = c),
                      prixPlafond: prixPlafond,
                      prixMax: _prixMax,
                      onPrixMax: (p) => setState(() => _prixMax = p),
                      enStockSeul: _enStockSeul,
                      onEnStockSeul: (v) => setState(() => _enStockSeul = v),
                      enLigne: enLigne,
                    );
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
                              children: [Text(l10n.marketSortBy, style: AppTypography.secondary), const SizedBox(width: AppSpacing.xxs), triBouton],
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_vue == _Vue.equipements)
                        articles.isEmpty
                            ? EmptyState(icon: Icons.search_off_rounded, message: l10n.marketNoProductResult, compact: true)
                            : _TableauArticles(articles: articles)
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
    return CarteNuit(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.marketHeadline,
                  style: AppTypography.pageTitle.copyWith(color: AppColors.surface, fontSize: 34, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -1),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.marketBannerText, style: AppTypography.onBrand.copyWith(color: AppColors.onInkMuted)),
                const SizedBox(height: AppSpacing.lg),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: TextField(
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
                ),
                if (suggestions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l10n.marketTry, style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted)),
                      for (final s in suggestions)
                        ActionChip(
                          label: Text(s),
                          onPressed: () {
                            recherche.text = s;
                            onChanged();
                          },
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          side: BorderSide.none,
                          labelStyle: AppTypography.label.copyWith(color: AppColors.surface),
                          shape: const StadiumBorder(),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(AppSpacing.xs)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_user_outlined, size: 16, color: AppColors.accent),
                const SizedBox(width: AppSpacing.xxs),
                Text(l10n.marketProtected, style: AppTypography.micro.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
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

/// Tableau des équipements (bureau).
class _TableauArticles extends StatelessWidget {
  const _TableauArticles({required this.articles});

  final List<ArticleMarche> articles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entete = AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700);
    Widget col(String t, int flex, {TextAlign align = TextAlign.start}) =>
        Expanded(flex: flex, child: Text(t.toUpperCase(), textAlign: align, maxLines: 1, overflow: TextOverflow.ellipsis, style: entete));
    const separateur = Divider(height: 1, color: AppColors.line);
    return LayoutBuilder(builder: (context, contraintes) {
    // Étroit : la boutique passe sous le nom du produit, sa colonne disparaît.
    final etroit = contraintes.maxWidth < 680;
    return DecoratedBox(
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
            Container(
              color: AppColors.field,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  col(l10n.marketColProduct, 4),
                  if (!etroit) col(l10n.marketColShop, 3),
                  col(l10n.marketColCash, 2, align: TextAlign.end),
                  col(l10n.marketColCredit, 3, align: TextAlign.end),
                  const SizedBox(width: 88),
                ],
              ),
            ),
            for (final (i, a) in articles.indexed) ...[
              if (i > 0) separateur,
              InkWell(
                onTap: () => context.push(AppRouter.demandeAchatPath(a.boutique.id, a.produit.id)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Row(
                          children: [
                            VisuelProduit(graine: a.produit.nom, categorie: categorieArticle(a), taille: 44, rayon: AppSpacing.xs),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(a.produit.nom, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong),
                                  if (etroit)
                                    Text('${a.boutique.nom} · ${a.boutique.ville}', maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
                                  if (a.produit.disponibilite == DisponibiliteProduit.surCommande)
                                    Text(l10n.productAvailabilityOnOrder, style: AppTypography.micro.copyWith(color: AppColors.warningInk, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!etroit)
                        Expanded(
                          flex: 3,
                          child: Text('${a.boutique.nom} · ${a.boutique.ville}', maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
                        ),
                      Expanded(
                        flex: 2,
                        child: Text(formatNumber(a.produit.prix), textAlign: TextAlign.end, style: AppTypography.amountInline.copyWith(fontWeight: FontWeight.w800)),
                      ),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${a.produit.echeances} × ${formatNumber(a.produit.montantEcheance)}', style: AppTypography.amountInline),
                            Text(
                              a.produit.periodicite == PeriodiciteAchat.mensuelle ? l10n.marketPerMonth : l10n.marketPerWeek,
                              style: AppTypography.micro,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 88,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton(
                            onPressed: () => context.push(AppRouter.demandeAchatPath(a.boutique.id, a.produit.id)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.ink,
                              minimumSize: const Size(0, 36),
                              side: const BorderSide(color: AppColors.line),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.xs)),
                            ),
                            child: Text(l10n.marketView),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    });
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
