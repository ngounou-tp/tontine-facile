import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../core/utils/amount_formatter.dart';
import '../../../../domain/entities/boutique.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/entities/profil.dart';
import '../../../../domain/enums/role_membre.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../marche/application/marche_providers.dart';
import '../../../marche/presentation/widgets/marche_widgets.dart' show lancerAction;
import '../../application/boutique_providers.dart';
import '../widgets/boutique_carte.dart';
import '../widgets/operateur_selector.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../notifications/presentation/widgets/bouton_notifications.dart';

/// Accueil d'une boutique. Une question principale : « que me reste-t-il à
/// faire pour encaisser mes clients ? » — d'où la liste « Premiers pas »
/// juste sous la carte d'identité, puis l'état de l'encaissement.
///
/// Un client de la boutique (membre sans rôle de bureau) n'y voit que la
/// carte et la description : le compte de versement lui reste invisible
/// (RLS).
class BoutiqueHomePage extends ConsumerWidget {
  const BoutiqueHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boutiqueAsync = ref.watch(currentBoutiqueProvider);
    final profil = ref.watch(sessionProvider).value?.profil;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(boutiqueAsync.value?.nom ?? l10n.groupTypeShop, overflow: TextOverflow.ellipsis),
        // Barre latérale : notifications et changement de groupe y sont.
        actions: context.disposition.aNavigationLaterale
            ? null
            : [
                const BoutonNotifications(),
                IconButton(
                  icon: const Icon(Icons.swap_horiz),
                  tooltip: l10n.groupsSwitch,
                  onPressed: () => context.go(AppRouter.groupesPath),
                ),
              ],
      ),
      body: SafeArea(
        child: boutiqueAsync.when(
          loading: () => const LoadingView(),
          error: (error, _) =>
              ErrorView(message: messageErreurAuth(error), onRetry: () => ref.invalidate(currentBoutiqueProvider)),
          data: (boutique) => boutique == null || profil == null
              ? EmptyState(
                  icon: Icons.storefront_outlined,
                  message: l10n.shopHomeNotFound,
                  actionLabel: l10n.groupsSwitch,
                  onAction: () => context.go(AppRouter.groupesPath),
                )
              : _Contenu(boutique: boutique, profil: profil),
        ),
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu({required this.boutique, required this.profil});

  final Boutique boutique;
  final Profil profil;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roles = profil.roles.toList()..sort((a, b) => a.index.compareTo(b.index));
    final description = boutique.description;
    var rang = 0;

    final carte = FadeSlideIn(
      index: rang++,
      child: BoutiqueCarte(
        nom: boutique.nom,
        categorie: boutique.categorie,
        ville: boutique.ville,
        telephone: boutique.telephoneContact,
        etiquette: roles.isEmpty ? null : roles.first.label(l10n),
      ),
    );
    // Ordinateur : l'action (raccourcis, premiers pas) à gauche, l'identité
    // de la boutique et son versement à droite, comme une fiche.
    final principal = <Widget>[
      if (profil.estGestionnaire) ...[
        FadeSlideIn(index: rang++, child: const _Raccourcis()),
        const SizedBox(height: AppSpacing.sm),
        FadeSlideIn(index: rang++, child: _VisibiliteMarche(boutique: boutique)),
        const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(index: rang++, child: _PremiersPas(boutique: boutique, profil: profil)),
      ],
    ];
    final lateral = <Widget>[
      if (profil.estGestionnaire) ...[
        FadeSlideIn(index: rang++, child: SectionHeader(title: l10n.shopHomePayoutSection)),
        FadeSlideIn(index: rang++, child: _CarteVersement(boutique: boutique, profil: profil)),
      ],
      if (description != null) ...[
        if (profil.estGestionnaire) const SizedBox(height: AppSpacing.lg),
        FadeSlideIn(index: rang++, child: SectionHeader(title: l10n.shopHomeAboutSection)),
        FadeSlideIn(index: rang++, child: AppCard(child: Text(description, style: AppTypography.body))),
      ],
    ];

    return ListeAdaptative(
      children: [
        carte,
        const SizedBox(height: AppSpacing.lg),
        if (principal.isEmpty)
          ...lateral
        else if (lateral.isEmpty)
          ...principal
        else
          DeuxColonnes(
            principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: principal),
            lateral: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: lateral),
          ),
      ],
    );
  }
}

/// Liste de démarrage façon Things 3 : ce qui est fait est coché, la
/// prochaine action est mise en avant, ce qui n'existe pas encore est
/// honnêtement marqué « Bientôt » plutôt que caché.
class _PremiersPas extends ConsumerWidget {
  const _PremiersPas({required this.boutique, required this.profil});

  final Boutique boutique;
  final Profil profil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final versementFait = boutique.versement != null;
    final produitsFait = ref.watch(produitsBoutiqueProvider).value?.any((p) => p.actif) ?? false;
    final clientsFait = ref.watch(commandesBoutiqueProvider).value?.any(
              (c) => c.statut != StatutCommande.enAttente && c.statut != StatutCommande.refusee,
            ) ??
        false;
    final taches = [
      _Tache(titre: l10n.shopTaskOpened, description: l10n.shopTaskOpenedDescription, faite: true),
      _Tache(
        titre: l10n.shopTaskPayout,
        description: l10n.shopTaskPayoutDescription,
        faite: versementFait,
        onTap: profil.estProprietaire && !versementFait ? () => context.go(AppRouter.versementPath) : null,
      ),
      _Tache(
        titre: l10n.shopTaskProducts,
        description: l10n.shopTaskProductsDescription,
        faite: produitsFait,
        onTap: produitsFait ? null : () => context.push(AppRouter.produitsBoutiquePath),
      ),
      _Tache(
        titre: l10n.shopTaskCustomers,
        description: l10n.shopTaskCustomersDescription,
        faite: clientsFait,
        onTap: clientsFait ? null : () => context.push(AppRouter.commandesBoutiquePath),
      ),
    ];
    final faites = taches.where((tache) => tache.faite).length;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(l10n.shopHomeFirstSteps, style: AppTypography.sectionTitle)),
                    Text(
                      l10n.shopHomeProgress(faites, taches.length),
                      style: AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppProgressBar(value: faites / taches.length, color: AppColors.success, height: 6),
              ],
            ),
          ),
          for (final (index, tache) in taches.indexed) ...[
            if (index > 0) const Divider(indent: AppSpacing.md + 28 + AppSpacing.sm),
            _LigneTache(tache: tache),
          ],
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

/// Les trois portes de la vente à crédit : catalogue, commandes (avec ce
/// qui attend la boutique) et chiffres.
class _Raccourcis extends ConsumerWidget {
  const _Raccourcis();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final produits = ref.watch(produitsBoutiqueProvider).value?.where((p) => p.actif).length;
    final aTraiter = ref.watch(commandesBoutiqueProvider).value?.where((c) => c.demandeActionBoutique).length ?? 0;
    final encaisse = ref.watch(statistiquesBoutiqueProvider).value?.encaisseCeMois;
    return Row(
      children: [
        Expanded(
          child: _Raccourci(
            icone: Icons.inventory_2_outlined,
            titre: l10n.shopProductsTitle,
            valeur: produits == null ? '…' : '$produits',
            onTap: () => context.push(AppRouter.produitsBoutiquePath),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _Raccourci(
            icone: Icons.receipt_long_outlined,
            titre: l10n.shopOrdersTitle,
            valeur: aTraiter == 0 ? l10n.shopHomeAllHandled : l10n.shopHomeToHandle(aTraiter),
            alerte: aTraiter > 0,
            onTap: () => context.push(AppRouter.commandesBoutiquePath),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _Raccourci(
            icone: Icons.insights_rounded,
            titre: l10n.shopStatsTitle,
            valeur: encaisse == null ? '…' : formatAmount(encaisse),
            onTap: () => context.push(AppRouter.statistiquesBoutiquePath),
          ),
        ),
      ],
    );
  }
}

class _Raccourci extends StatelessWidget {
  const _Raccourci({required this.icone, required this.titre, required this.valeur, required this.onTap, this.alerte = false});

  final IconData icone;
  final String titre;
  final String valeur;
  final VoidCallback onTap;
  final bool alerte;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      borderColor: alerte ? AppColors.indigo.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Badge(
            isLabelVisible: alerte,
            smallSize: 8,
            child: Icon(icone, color: AppColors.indigo),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(titre, style: AppTypography.micro, maxLines: 1, overflow: TextOverflow.ellipsis),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valeur,
              style: AppTypography.bodyStrong.copyWith(color: alerte ? AppColors.indigo : AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Visible sur le marché, ou non : la boutique choisit quand elle est
/// prête à recevoir des demandes.
class _VisibiliteMarche extends ConsumerWidget {
  const _VisibiliteMarche({required this.boutique});

  final Boutique boutique;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final publiee = ref.watch(boutiquePublieeProvider);
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        value: publiee.value ?? false,
        onChanged: publiee.isLoading || occupe
            ? null
            : (valeur) async {
                final ok = await lancerAction(
                  context,
                  ref,
                  (depot) => depot.definirVisibilite(boutique.id, publiee: valeur),
                  succes: valeur ? l10n.shopHomeListed : l10n.shopHomeUnlisted,
                );
                if (ok) ref.invalidate(boutiquePublieeProvider);
              },
        title: Row(
          children: [
            Flexible(child: Text(l10n.shopHomeListedTitle, style: AppTypography.bodyStrong)),
            const SizedBox(width: AppSpacing.xxs + 2),
            InfoBulle(l10n.shopHomeListedHint, taille: 16),
          ],
        ),
      ),
    );
  }
}

class _Tache {
  const _Tache({required this.titre, required this.description, this.faite = false, this.onTap});

  final String titre;
  final String description;
  final bool faite;
  final VoidCallback? onTap;
}

class _LigneTache extends StatelessWidget {
  const _LigneTache({required this.tache});

  final _Tache tache;

  @override
  Widget build(BuildContext context) {
    final aFaire = !tache.faite;
    final contenu = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Coche(faite: tache.faite, active: aFaire),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tache.titre,
                  style: AppTypography.bodyStrong.copyWith(
                    color: AppColors.ink,
                    decoration: tache.faite ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.slate,
                  ),
                ),
                Text(tache.description, style: AppTypography.secondary),
              ],
            ),
          ),
          if (tache.onTap != null) ...[
            const SizedBox(width: AppSpacing.xs),
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.chevron_right, color: AppColors.indigo),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      checked: tache.faite,
      child: tache.onTap == null ? contenu : InkWell(onTap: tache.onTap, child: contenu),
    );
  }
}

class _Coche extends StatelessWidget {
  const _Coche({required this.faite, required this.active});

  final bool faite;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: faite ? AppColors.success : AppColors.surface,
        border: faite ? null : Border.all(color: active ? AppColors.indigo : AppColors.line, width: 1.5),
      ),
      child: faite ? const Icon(Icons.check, size: 16, color: AppColors.surface) : null,
    );
  }
}

class _CarteVersement extends StatelessWidget {
  const _CarteVersement({required this.boutique, required this.profil});

  final Boutique boutique;
  final Profil profil;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final versement = boutique.versement;
    final proprietaire = profil.estProprietaire;

    if (versement == null) {
      return AppCard(
        borderColor: AppColors.warning.withValues(alpha: 0.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance_wallet_outlined, color: AppColors.warningInk),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.shopHomePayoutMissing, style: AppTypography.bodyStrong),
                      Text(
                        proprietaire ? l10n.shopHomePayoutMissingOwner : l10n.shopHomePayoutMissingOther,
                        style: AppTypography.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (proprietaire) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.shopHomePayoutAdd,
                icon: Icons.add,
                onPressed: () => context.go(AppRouter.versementPath),
              ),
            ],
          ],
        ),
      );
    }

    return AppCard(
      onTap: proprietaire ? () => context.go(AppRouter.versementPath) : null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.canvas,
              borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            ),
            child: OperateurPastille(operateur: versement.operateur, size: 18),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(versement.operateur.label(l10n), style: AppTypography.bodyStrong),
                Text(
                  '${versement.numero.masque} · ${versement.titulaire}',
                  style: AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (proprietaire)
            Text(l10n.commonEdit, style: AppTypography.label.copyWith(color: AppColors.indigo))
          else
            AppPill(label: RoleMembre.proprietaire.label(l10n)),
        ],
      ),
    );
  }
}
