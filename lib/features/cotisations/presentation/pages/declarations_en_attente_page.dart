import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/declaration.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_declaration.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/tableau.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../../tontine/presentation/widgets/accueil_carnet.dart' show beneficiaireDuTour;
import '../../application/cotisations_providers.dart';
import '../../application/declaration_controller.dart';
import '../widgets/actions_declaration.dart';
import 'detail_declaration_page.dart' show CartePreuve;

enum _Onglet { enAttente, validees, refusees }

extension on _Onglet {
  StatutDeclaration get statut => switch (this) {
        _Onglet.enAttente => StatutDeclaration.enAttente,
        _Onglet.validees => StatutDeclaration.validee,
        _Onglet.refusees => StatutDeclaration.contestee,
      };
}

/// Déclarations de paiement : « qui dit avoir payé, et qu'est-ce que je
/// valide ? ».
///
/// Mobile : onglets En attente / Validées / Refusées, groupés par tour, avec
/// Valider / Refuser directement sur la carte pour le bureau. Bureau (web
/// large) : la liste à gauche, la déclaration choisie à droite — preuve,
/// étapes, motif de refus — pour traiter sans changer de page.
class DeclarationsEnAttentePage extends ConsumerStatefulWidget {
  const DeclarationsEnAttentePage({super.key});

  @override
  ConsumerState<DeclarationsEnAttentePage> createState() => _DeclarationsEnAttentePageState();
}

class _DeclarationsEnAttentePageState extends ConsumerState<DeclarationsEnAttentePage> {
  _Onglet _onglet = _Onglet.enAttente;

  /// Bureau : statuts filtrés (vide : tous).
  var _statuts = <StatutDeclaration>{};

  /// Bureau : le détail d'une déclaration glisse depuis la droite, par-dessus
  /// le tableau ; il suit la déclaration en direct (validée, refusée).
  Future<void> _ouvrirPanneau(
    BuildContext context,
    String declarationId, {
    required Membre? Function(String) membre,
    required Nom? Function(String) nom,
    required Tour? Function(String) tour,
    required bool isAdmin,
  }) {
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
        child: Material(
          color: AppColors.canvas,
          elevation: 12,
          child: SizedBox(
            width: 480,
            height: double.infinity,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.xs, 0),
                    child: Row(
                      children: [
                        Expanded(child: Text(l10n.navDeclarations, style: AppTypography.sectionTitle)),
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
                      child: Consumer(
                        builder: (_, ref, _) {
                          final d = (ref.watch(declarationsProvider).value ?? const <Declaration>[])
                              .where((x) => x.id == declarationId)
                              .firstOrNull;
                          if (d == null) return const SizedBox.shrink();
                          return _Panneau(
                            key: ValueKey('${d.id}-${d.statut}'),
                            declaration: d,
                            membre: membre(d.membreId),
                            nom: nom(d.nomId),
                            tour: tour(d.tourId),
                            isAdmin: isAdmin,
                            occupe: ref.watch(declarationControllerProvider).isLoading,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    FlashMessageListener.attach(ref, context);
    final l10n = context.l10n;
    final style = context.styleAppli;
    final declarationsAsync = ref.watch(declarationsProvider);
    final nomsAsync = ref.watch(nomsProvider);
    final membresAsync = ref.watch(membresProvider);
    final toursAsync = ref.watch(toursProvider);
    final sources = [declarationsAsync, nomsAsync, membresAsync, toursAsync];

    if (sources.any((a) => a.hasError)) {
      return PageCarnet(
        titre: l10n.navDeclarations,
        enfants: [
          ErrorView(
            message: l10n.declListLoadError,
            onRetry: () {
              ref.invalidate(declarationsProvider);
              ref.invalidate(nomsProvider);
              ref.invalidate(membresProvider);
              ref.invalidate(toursProvider);
            },
          ),
        ],
      );
    }
    if (sources.any((a) => !a.hasValue)) {
      return PageCarnet(titre: l10n.navDeclarations, enfants: const [LoadingView()]);
    }

    final declarations = declarationsAsync.value!;
    final noms = nomsAsync.value!;
    final membres = membresAsync.value!;
    final tours = toursAsync.value!;
    final isAdmin = ref.watch(isAdminProvider);
    final occupe = ref.watch(declarationControllerProvider).isLoading;
    final tourActuel = ref.watch(tourActuelProvider);

    Membre? membre(String id) => membres.where((m) => m.id == id).firstOrNull;
    Tour? tour(String id) => tours.where((t) => t.id == id).firstOrNull;
    Nom? nom(String id) => noms.where((n) => n.id == id).firstOrNull;

    // Qui n'a encore rien déclaré pour le tour en cours : un nom non soldé
    // dont aucun titulaire n'a de déclaration en attente.
    final enAttente = declarations.where((d) => d.statut == StatutDeclaration.enAttente).toList();
    final nonDeclares = <String>{
      for (final etat in ref.watch(nomsNonSoldesTourActuelProvider))
        for (final part in etat.nom.parts)
          if (!enAttente.any((d) => d.membreId == part.membreId && d.tourId == tourActuel?.id)) part.membreId,
    };

    // Déclarer : seulement s'il reste un de ses noms à déclarer pour le tour
    // en cours (déjà déclaré ou payé : le bouton revient au tour suivant).
    final aDeclarer = ref.watch(nomsADeclarerProvider);
    final VoidCallback? declarer = aDeclarer.isEmpty
        ? null
        : aDeclarer.length == 1
            ? () => context.push('${AppRouter.espaceMembrePath}/declarer/${aDeclarer.first.id}')
            : () => context.go(AppRouter.espaceMembrePath);

    // Groupes par tour, le plus récent en tête ; les plus récentes d'abord.
    final bureau = style == StyleAppli.bureau;
    final filtrees = declarations
        .where((d) => bureau ? (_statuts.isEmpty || _statuts.contains(d.statut)) : d.statut == _onglet.statut)
        .toList()
      // Bureau : les déclarations en attente d'abord, puis les plus récentes.
      ..sort((a, b) {
        final attente = (b.statut == StatutDeclaration.enAttente ? 1 : 0) - (a.statut == StatutDeclaration.enAttente ? 1 : 0);
        return attente != 0 ? attente : b.datePaiement.compareTo(a.datePaiement);
      });
    final parTour = <String, List<Declaration>>{};
    for (final d in filtrees) {
      parTour.putIfAbsent(d.tourId, () => []).add(d);
    }
    final groupes = parTour.entries.toList()
      ..sort((a, b) => (tour(b.key)?.position ?? -1).compareTo(tour(a.key)?.position ?? -1));


    final segment = SegmentCarnet<_Onglet>(
      valeurs: _Onglet.values,
      choisie: _onglet,
      libelle: (o) => switch (o) {
        _Onglet.enAttente => l10n.declTabPending(enAttente.length),
        _Onglet.validees => l10n.declTabApproved,
        _Onglet.refusees => l10n.declTabRejected,
      },
      onChanged: (o) => setState(() => _onglet = o),
    );

    final liste = <Widget>[
      if (declarations.isEmpty)
        EmptyState(icon: Icons.receipt_long_outlined, title: l10n.declNone, message: l10n.declNoneMessage)
      else if (filtrees.isEmpty)
        EmptyState(compact: true, icon: Icons.inbox_outlined, message: l10n.declNoneInTab),
      for (final groupe in groupes) ...[
        _EnteteGroupe(
          titre: tour(groupe.key) == null
              ? l10n.unknownTurn
              : l10n.declGroupTitle(tour(groupe.key)!.position, beneficiaireDuTour(tour(groupe.key)!, noms, membres, l10n)),
          detail: () {
            final tous = declarations.where((d) => d.tourId == groupe.key).toList();
            final attente = tous.where((d) => d.statut == StatutDeclaration.enAttente).length;
            return attente > 0 ? l10n.declPendingOf(attente, tous.length) : l10n.declCount(tous.length);
          }(),
        ),
        for (final d in groupe.value)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _CarteDeclaration(
              declaration: d,
              membre: membre(d.membreId),
              choisie: false,
              actions: isAdmin && !bureau && d.statut == StatutDeclaration.enAttente,
              occupe: occupe,
              onTap: () => context.go('${AppRouter.declarationsPath}/${d.id}'),
              onValider: () => validerDeclaration(context, ref, d),
              onRefuser: () => refuserDeclaration(context, ref, d),
            ),
          ),
      ],
      if (_onglet == _Onglet.enAttente && tourActuel != null && nonDeclares.isNotEmpty)
        _ARelancer(
          texte: l10n.declNotYetDeclared(nonDeclares.length, tourActuel.position),
          onRelancer: isAdmin ? () => context.go(AppRouter.membresPath) : null,
        ),
    ];

    if (bureau) {
      return PageCarnet(
        titre: l10n.navDeclarations,
        surtitre: l10n.declSurtitle,
        actions: [
          if (declarer != null)
            ActionCarnet(libelle: l10n.homeDeclareMine, icone: Icons.add_rounded, principale: true, onTap: declarer),
        ],
        enfants: [
          BandeChiffres(chiffres: [
            ChiffreCle(
              libelle: l10n.declStatusPending,
              valeur: '${enAttente.length}',
              detail: formatAmount(enAttente.fold<int>(0, (t, d) => t + d.montantDeclare)),
              icone: Icons.hourglass_top_rounded,
              couleur: enAttente.isEmpty ? AppColors.ink : AppColors.warningInk,
            ),
            ChiffreCle(
              libelle: l10n.declTabApproved,
              valeur: '${declarations.where((d) => d.statut == StatutDeclaration.validee).length}',
              icone: Icons.check_circle_outline_rounded,
              couleur: AppColors.success,
            ),
            ChiffreCle(
              libelle: l10n.declTabRejected,
              valeur: '${declarations.where((d) => d.statut == StatutDeclaration.contestee).length}',
              icone: Icons.cancel_outlined,
            ),
            ChiffreCle(
              libelle: l10n.declKpiToRemind,
              valeur: '${nonDeclares.length}',
              detail: tourActuel == null ? null : '${l10n.declColTurn} ${tourActuel.position}',
              icone: Icons.notifications_active_outlined,
            ),
          ]),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: FiltreDeroulant<StatutDeclaration>(
              libelle: l10n.filterStatus,
              options: StatutDeclaration.values,
              choisies: _statuts,
              compte: (st) => declarations.where((d) => d.statut == st).length,
              etiquette: (st) => _statut(l10n, st).label,
              onChanged: (st) => setState(() => _statuts = st),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TableauDonnees<Declaration>(
                      lignes: filtrees,
                      onTap: (d) => _ouvrirPanneau(context, d.id, membre: membre, nom: nom, tour: tour, isAdmin: isAdmin),
                      vide: declarations.isEmpty
                          ? EmptyState(icon: Icons.receipt_long_outlined, title: l10n.declNone, message: l10n.declNoneMessage)
                          : EmptyState(compact: true, icon: Icons.inbox_outlined, message: l10n.declNoneInTab),
                      colonnes: [
                        ColonneTableau(
                          libelle: l10n.declColMember,
                          flex: 4,
                          tri: (a, b) => (membre(a.membreId)?.nomComplet ?? '').compareTo(membre(b.membreId)?.nomComplet ?? ''),
                          cellule: (d) {
                            final m = membre(d.membreId)?.nomComplet ?? l10n.unknownMember;
                            return CelluleTitre(titre: m, sousTitre: nom(d.nomId)?.libelle, initiales: initialesDe(m));
                          },
                        ),
                        ColonneTableau(
                          libelle: l10n.declColTurn,
                          masquerSous: 760,
                          flex: 3,
                          tri: (a, b) => (tour(a.tourId)?.position ?? 0).compareTo(tour(b.tourId)?.position ?? 0),
                          cellule: (d) {
                            final t = tour(d.tourId);
                            return Text(
                              t == null ? l10n.unknownTurn : l10n.declGroupTitle(t.position, beneficiaireDuTour(t, noms, membres, l10n)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body.copyWith(fontSize: 14),
                            );
                          },
                        ),
                        ColonneTableau(
                          libelle: l10n.ordersColTotal,
                          flex: 3,
                          alignement: Alignment.centerRight,
                          marge: const EdgeInsets.only(right: AppSpacing.lg),
                          tri: (a, b) => a.montantDeclare.compareTo(b.montantDeclare),
                          cellule: (d) => Text(formatAmount(d.montantDeclare), style: AppTypography.amountInline.copyWith(fontSize: 14.5)),
                        ),
                        ColonneTableau(
                          libelle: l10n.declColDate,
                          masquerSous: 620,
                          flex: 3,
                          tri: (a, b) => a.datePaiement.compareTo(b.datePaiement),
                          cellule: (d) => Text(formatDate(d.datePaiement), style: AppTypography.body.copyWith(fontSize: 14)),
                        ),
                        ColonneTableau(
                          libelle: l10n.ordersColStatus,
                          largeur: 120,
                          cellule: (d) {
                            final st = _statut(l10n, d.statut);
                            return AppPill(label: st.label, tone: st.ton);
                          },
                        ),
                      ],
                    ),
                    if ((_statuts.isEmpty || _statuts.contains(StatutDeclaration.enAttente)) && tourActuel != null && nonDeclares.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _ARelancer(
                        texte: l10n.declNotYetDeclared(nonDeclares.length, tourActuel.position),
                        onRelancer: isAdmin ? () => context.go(AppRouter.membresPath) : null,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    }

    return PageCarnet(
      titre: l10n.navDeclarations,
      retour: l10n.navHome,
      retourVers: AppRouter.accueilPath,
      basDePage: declarer == null ? null : BoutonCarnet(libelle: l10n.homeDeclareMine, icone: Icons.add_rounded, onPressed: declarer),
      enfants: [
        segment,
        const SizedBox(height: AppSpacing.md),
        ...liste,
      ],
    );
  }
}

class _EnteteGroupe extends StatelessWidget {
  const _EnteteGroupe({required this.titre, required this.detail});

  final String titre;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxs, AppSpacing.sm, AppSpacing.xxs, AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong.copyWith(fontSize: 17)),
          Text(detail, style: AppTypography.secondary),
        ],
      ),
    );
  }
}

({String label, AppTone ton}) _statut(AppLocalizations l10n, StatutDeclaration s) => switch (s) {
      StatutDeclaration.enAttente => (label: l10n.declStatusPending, ton: AppTone.warning),
      StatutDeclaration.validee => (label: l10n.declStatusApproved, ton: AppTone.success),
      StatutDeclaration.contestee => (label: l10n.declStatusDisputed, ton: AppTone.danger),
    };

/// Carte d'une déclaration : qui, quand, combien, où elle en est.
class _CarteDeclaration extends StatelessWidget {
  const _CarteDeclaration({
    required this.declaration,
    required this.membre,
    required this.choisie,
    required this.actions,
    required this.occupe,
    required this.onTap,
    required this.onValider,
    required this.onRefuser,
  });

  final Declaration declaration;
  final Membre? membre;
  final bool choisie;
  final bool actions;
  final bool occupe;
  final VoidCallback onTap;
  final VoidCallback onValider;
  final VoidCallback onRefuser;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final statut = _statut(l10n, declaration.statut);
    final nomMembre = membre?.nomComplet ?? l10n.unknownMember;
    final rayon = switch (style) {
      StyleAppli.android => 16.0,
      StyleAppli.ios => 20.0,
      StyleAppli.bureau => AppSpacing.cardRadius,
    };

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(rayon),
        side: style == StyleAppli.bureau
            ? BorderSide(color: choisie ? AppColors.indigo : AppColors.line, width: choisie ? 1.5 : 1)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Rond(texte: Monogram.initiales(nomMembre), taille: 40),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nomMembre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong),
                        Text(
                          l10n.declDeclaredOn(formatDate(declaration.datePaiement)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.secondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(formatAmount(declaration.montantDeclare), style: AppTypography.amountInline),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        AppPill(label: statut.label, tone: statut.ton),
                      ],
                    ),
                  ),
                ],
              ),
              if (style == StyleAppli.ios) ...[
                const SizedBox(height: AppSpacing.md),
                _Etapes(statut: declaration.statut),
              ],
              if (declaration.motifContestation != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.declRejectionReason(declaration.motifContestation!),
                  style: AppTypography.secondary.copyWith(color: AppColors.danger),
                ),
              ],
              if (actions) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: occupe ? null : onRefuser,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: AppColors.line),
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(l10n.declReject, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: occupe ? null : onValider,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: AppColors.surface,
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(l10n.commonValidate, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Déclarée → Validation → Cagnotte : où en est l'argent, d'un coup d'œil.
class _Etapes extends StatelessWidget {
  const _Etapes({required this.statut});

  final StatutDeclaration statut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final refusee = statut == StatutDeclaration.contestee;
    final faites = switch (statut) {
      StatutDeclaration.enAttente => 1,
      StatutDeclaration.validee => 3,
      StatutDeclaration.contestee => 1,
    };
    final libelles = [l10n.declStepDeclared, l10n.declStepReview, l10n.declStepPot];
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(height: 2, color: i < faites ? AppColors.success : AppColors.line),
            ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < faites
                      ? AppColors.success
                      : i == 1
                          ? (refusee ? AppColors.danger : AppColors.warning)
                          : AppColors.line,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(libelles[i], style: AppTypography.micro),
            ],
          ),
        ],
      ],
    );
  }
}

class _ARelancer extends StatelessWidget {
  const _ARelancer({required this.texte, required this.onRelancer});

  final String texte;
  final VoidCallback? onRelancer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      // Le bouton passe sous la phrase : côte à côte, un libellé long ne
      // tient pas sur un téléphone.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.notifications_none_rounded, color: AppColors.warningInk),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(texte, style: AppTypography.body)),
            ],
          ),
          if (onRelancer != null)
            Padding(
              padding: const EdgeInsets.only(left: 24 + AppSpacing.sm - AppSpacing.xs),
              child: TextButton(onPressed: onRelancer, child: Text(context.l10n.declRemindMembers, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ),
        ],
      ),
    );
  }
}

class _Cadre extends StatelessWidget {
  const _Cadre({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

/// Bureau : la déclaration choisie, traitable sur place.
class _Panneau extends ConsumerStatefulWidget {
  const _Panneau({
    required this.declaration,
    required this.membre,
    required this.nom,
    required this.tour,
    required this.isAdmin,
    required this.occupe,
    super.key,
  });

  final Declaration declaration;
  final Membre? membre;
  final Nom? nom;
  final Tour? tour;
  final bool isAdmin;
  final bool occupe;

  @override
  ConsumerState<_Panneau> createState() => _PanneauState();
}

class _PanneauState extends ConsumerState<_Panneau> {
  final _motif = TextEditingController();

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final d = widget.declaration;
    final nomMembre = widget.membre?.nomComplet ?? l10n.unknownMember;
    final prenom = nomMembre.split(' ').first;
    final statut = _statut(l10n, d.statut);
    final enAttente = d.statut == StatutDeclaration.enAttente;

    Widget info(String libelle, String valeur) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(child: Text(libelle, style: AppTypography.secondary)),
              Flexible(child: Text(valeur, textAlign: TextAlign.end, style: AppTypography.bodyStrong)),
            ],
          ),
        );

    return _Cadre(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.tour == null ? l10n.declTitle : l10n.declPanelTitle(widget.tour!.position),
            style: AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatAmount(d.montantDeclare),
              style: AppTypography.amountXl.copyWith(fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: AppPill(label: enAttente ? l10n.declAwaitingReview : statut.label, tone: statut.ton),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.line),
          info(l10n.declDeclaredBy, nomMembre),
          info(l10n.declDateLabel, formatDate(d.datePaiement)),
          if (widget.nom != null) info(l10n.declNameLabel, widget.nom!.libelle),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(constraints: const BoxConstraints(maxHeight: 200), child: CartePreuve(preuveId: d.preuveId)),
          const SizedBox(height: AppSpacing.lg),
          _Chronologie(
            etapes: [
              (l10n.declTimelineDeclared(nomMembre), formatDate(d.datePaiement), true),
              (l10n.declTimelineReview, '', d.statut != StatutDeclaration.enAttente),
              (
                widget.tour == null ? l10n.declStepPot : l10n.declTimelinePot(widget.tour!.position),
                '',
                d.statut == StatutDeclaration.validee,
              ),
            ],
            refusee: d.statut == StatutDeclaration.contestee,
          ),
          if (d.motifContestation != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l10n.declRejectionReason(d.motifContestation!), style: AppTypography.secondary.copyWith(color: AppColors.danger)),
          ],
          if (widget.isAdmin && enAttente) ...[
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _motif,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.declRejectNoteLabel, hintText: l10n.declRejectNoteHint(prenom)),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: widget.occupe ? null : () => validerDeclaration(context, ref, d),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: AppColors.surface,
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(l10n.declApprovePayment, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: widget.occupe ? null : () => refuserDeclaration(context, ref, d, motif: _motif.text),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.line),
                    minimumSize: const Size(0, 48),
                  ),
                  child: Text(l10n.declRejectEllipsis, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Étapes verticales : faite (pastille verte), en cours (orange), refusée
/// (rouge), à venir (contour).
class _Chronologie extends StatelessWidget {
  const _Chronologie({required this.etapes, required this.refusee});

  final List<(String, String, bool)> etapes;
  final bool refusee;

  @override
  Widget build(BuildContext context) {
    final premiereAFaire = etapes.indexWhere((e) => !e.$3);
    return Column(
      children: [
        for (final (i, (titre, date, faite)) in etapes.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: faite
                        ? AppColors.success
                        : i == premiereAFaire
                            ? (refusee ? AppColors.danger : AppColors.warning)
                            : null,
                    border: faite || i == premiereAFaire ? null : Border.all(color: AppColors.line, width: 2),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    titre,
                    style: faite ? AppTypography.body : AppTypography.secondary,
                  ),
                ),
                if (date.isNotEmpty) Text(date, style: AppTypography.micro),
              ],
            ),
          ),
      ],
    );
  }
}
