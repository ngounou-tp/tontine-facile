import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../data/supabase/supabase_config.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';
import '../../../notifications/presentation/widgets/bouton_notifications.dart';

/// Le marché : toutes les boutiques qui vendent à crédit. Une question :
/// « où puis-je acheter ce qu'il me faut, en payant petit à petit ? » —
/// recherche et catégories en tête, puis les boutiques.
class MarchePage extends ConsumerStatefulWidget {
  const MarchePage({super.key});

  @override
  ConsumerState<MarchePage> createState() => _MarchePageState();
}

class _MarchePageState extends ConsumerState<MarchePage> {
  var _recherche = '';
  CategorieBoutique? _categorie;

  Future<void> _chargerDemo() async {
    final l10n = context.l10n;
    final ok = await lancerAction(context, ref, (depot) => depot.chargerDonneesDemo(), succes: l10n.demoLoaded);
    if (ok) ref.invalidate(boutiquesMarcheProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final boutiquesAsync = ref.watch(boutiquesMarcheProvider);
    final achatsOuverts = ref.watch(mesAchatsProvider).value?.where((c) => c.statut.ouverte).length ?? 0;
    final chargementDemo = ref.watch(actionMarcheProvider).isLoading;
    // Barre latérale : le marché y est une section, achats et notifications
    // aussi ; l'en-tête ne garde que ce qui est propre à l'écran.
    final lateral = context.disposition.aNavigationLaterale;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        automaticallyImplyLeading: false,
        leading: lateral
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: l10n.commonBack,
                onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.rootPath),
              ),
        title: Text(l10n.marketTitle),
        actions: [
          if (!lateral) ...[
          const BoutonNotifications(),
          IconButton(
            tooltip: l10n.purchasesTitle,
            onPressed: () => context.push(AppRouter.achatsPath),
            icon: Badge(
              isLabelVisible: achatsOuverts > 0,
              label: Text('$achatsOuverts'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
          ),
          ],
          if (!SupabaseConfig.estProduction)
            PopupMenuButton<void>(
              tooltip: l10n.demoMenu,
              itemBuilder: (_) => [
                PopupMenuItem(
                  enabled: !chargementDemo,
                  onTap: _chargerDemo,
                  child: Text(l10n.demoLoad),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(boutiquesMarcheProvider.future),
          child: boutiquesAsync.when(
            loading: () => const LoadingView(),
            error: (erreur, _) => ErrorView(
              message: messageErreurAuth(erreur),
              onRetry: () => ref.invalidate(boutiquesMarcheProvider),
            ),
            data: (boutiques) => _liste(context, boutiques, chargementDemo),
          ),
        ),
      ),
    );
  }

  Widget _liste(BuildContext context, List<BoutiqueMarche> boutiques, bool chargementDemo) {
    final l10n = context.l10n;
    final recherche = _recherche.trim().toLowerCase();
    final categories = {for (final b in boutiques) b.categorie}.toList()..sort((a, b) => a.index.compareTo(b.index));
    final visibles = boutiques.where((b) {
      if (_categorie != null && b.categorie != _categorie) return false;
      if (recherche.isEmpty) return true;
      return b.nom.toLowerCase().contains(recherche) ||
          b.ville.toLowerCase().contains(recherche) ||
          (b.description?.toLowerCase().contains(recherche) ?? false);
    }).toList();

    final etroit = context.disposition.estCompacte;
    final filtres = [
      _Filtre(label: l10n.marketAllCategories, actif: _categorie == null, onTap: () => setState(() => _categorie = null)),
      for (final categorie in categories)
        _Filtre(
          label: categorie.label(l10n),
          actif: _categorie == categorie,
          onTap: () => setState(() => _categorie = _categorie == categorie ? null : categorie),
        ),
    ];

    return ListeAdaptative(
      children: [
        FadeSlideIn(
          index: 0,
          child: Text(l10n.marketHeadline, style: AppTypography.screenTitle),
        ),
        const SizedBox(height: AppSpacing.xxs),
        FadeSlideIn(index: 1, child: Text(l10n.marketSubtitle, style: AppTypography.secondary)),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          index: 2,
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: etroit ? double.infinity : 560),
              child: TextField(
            onChanged: (valeur) => setState(() => _recherche = valeur),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.marketSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              fillColor: AppColors.surface,
            ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Au doigt, une rangée qui défile ; à la souris, toutes les
        // catégories visibles (un défilement horizontal s'y devine mal).
        if (categories.length > 1)
          etroit
              ? SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: filtres))
              : Wrap(runSpacing: AppSpacing.xs, children: filtres),
        const SizedBox(height: AppSpacing.md),
        const BandeauSequestre(compact: true),
        const SizedBox(height: AppSpacing.md),
        if (boutiques.isEmpty)
          EmptyState(
            icon: Icons.storefront_outlined,
            message: l10n.marketEmpty,
            actionLabel: SupabaseConfig.estProduction || chargementDemo ? null : l10n.demoLoad,
            onAction: SupabaseConfig.estProduction || chargementDemo ? null : _chargerDemo,
          )
        else if (visibles.isEmpty)
          EmptyState(icon: Icons.search_off_rounded, message: l10n.marketNoResult, compact: true)
        else
          GrilleAdaptative(
            largeurMinCase: 320,
            maxColonnes: 3,
            espacement: AppSpacing.sm,
            children: [
              for (final (index, boutique) in visibles.indexed)
                FadeSlideIn(index: 3 + index, child: _CarteBoutique(boutique: boutique)),
            ],
          ),
      ],
    );
  }
}

class _Filtre extends StatelessWidget {
  const _Filtre({required this.label, required this.actif, required this.onTap});

  final String label;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.xs),
      child: ChoiceChip(
        label: Text(label),
        selected: actif,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.ink,
        backgroundColor: AppColors.surface,
        labelStyle: AppTypography.label.copyWith(color: actif ? AppColors.surface : AppColors.ink),
        side: BorderSide(color: actif ? AppColors.ink : AppColors.line),
        shape: const StadiumBorder(),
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
    return AppCard(
      onTap: () => context.push(AppRouter.boutiqueMarchePath(boutique.id)),
      child: Row(
        children: [
          VisuelProduit(graine: boutique.nom, categorie: boutique.categorie, taille: 56),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(boutique.nom, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  '${boutique.categorie.label(l10n)} · ${boutique.ville}',
                  style: AppTypography.secondary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
    );
  }
}
