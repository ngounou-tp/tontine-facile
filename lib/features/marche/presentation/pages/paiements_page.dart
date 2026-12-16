import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/chargeur_tontine.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/tableau.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Un paiement et la commande à laquelle il se rapporte.
typedef PaiementSuivi = ({Commande commande, PaiementCommande paiement});

/// Tous les paiements d'un compte, d'un coup d'œil : la boutique y vérifie
/// les preuves et confirme (ou conteste) ; le client y suit chaque paiement,
/// sa preuve ou sa référence et son état. Les listes viennent des flux en
/// direct : une confirmation apparaît chez l'autre sans recharger, et le
/// serveur prévient l'autre partie (notification).
class PaiementsPage extends ConsumerStatefulWidget {
  const PaiementsPage({required this.boutique, super.key});

  /// `true` : paiements reçus par la boutique ; `false` : mes paiements.
  final bool boutique;

  @override
  ConsumerState<PaiementsPage> createState() => _PaiementsPageState();
}

class _PaiementsPageState extends ConsumerState<PaiementsPage> {
  var _statuts = <StatutPaiementCommande>{};
  var _modes = <ModePaiement>{};
  var _recherche = '';

  AsyncValue<List<Commande>> get _commandes =>
      ref.watch(widget.boutique ? commandesBoutiqueProvider : mesAchatsProvider);

  static List<PaiementSuivi> aplatir(List<Commande> commandes) => [
        for (final c in commandes)
          for (final p in c.paiements) (commande: c, paiement: p),
      ]..sort((a, b) => b.paiement.creeLe.compareTo(a.paiement.creeLe));

  bool _correspond(PaiementSuivi l) {
    final q = _recherche.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      widget.boutique ? l.commande.nomClient : l.commande.nomBoutique,
      l.commande.nomProduit,
      l.paiement.referenceFournisseur ?? '',
      if (l.paiement.numeroRecu != null) '${l.paiement.numeroRecu}',
    ].any((t) => t.toLowerCase().contains(q));
  }

  void _ouvrir(BuildContext context, PaiementSuivi l) {
    final l10n = context.l10n;
    final detail = _DetailPaiement(boutique: widget.boutique, paiementId: l.paiement.id);
    if (context.styleAppli == StyleAppli.bureau) {
      ouvrirPanneauLateral(context, titre: l10n.paymentsDetailTitle, contenu: detail);
    } else {
      montrerFeuille<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
            child: detail,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    return PageCarnet(
      titre: widget.boutique ? l10n.paymentsTitle : l10n.paymentsMineTitle,
      titreInfo: widget.boutique ? l10n.paymentsShopIntro : l10n.paymentsMineIntro,
      // Téléphone : la page part des Commandes (boutique) ou des achats.
      retour: bureau ? null : (widget.boutique ? l10n.shopOrdersTitle : l10n.purchasesTitle),
      retourVers: widget.boutique ? AppRouter.commandesBoutiquePath : AppRouter.achatsPath,
      largeurMax: AppLayout.contentMax + 240,
      enfants: [
        _commandes.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(
            message: messageErreurAuth(erreur),
            onRetry: () => ref.invalidate(widget.boutique ? commandesBoutiqueProvider : mesAchatsProvider),
          ),
          data: (commandes) {
            final toutes = aplatir(commandes);
            final filtrees = toutes
                .where((l) => _statuts.isEmpty || _statuts.contains(l.paiement.statut))
                .where((l) => _modes.isEmpty || _modes.contains(l.paiement.mode))
                .where(_correspond)
                .toList();
            return bureau ? _bureau(context, l10n, toutes, filtrees) : _telephone(context, l10n, toutes, filtrees);
          },
        ),
      ],
    );
  }

  List<ChiffreCle> _chiffres(AppLocalizations l10n, List<PaiementSuivi> toutes) {
    int somme(bool Function(PaiementCommande p) garder) =>
        toutes.where((l) => garder(l.paiement)).fold(0, (t, l) => t + l.paiement.montant);
    final aVerifier = toutes.where((l) => l.paiement.statut == StatutPaiementCommande.enAttente).length;
    final contestes = toutes.where((l) => l.paiement.statut == StatutPaiementCommande.conteste).length;
    if (widget.boutique) {
      return [
        ChiffreCle(
          libelle: l10n.paymentsKpiToCheck,
          valeur: '$aVerifier',
          icone: Icons.fact_check_outlined,
          couleur: aVerifier == 0 ? AppColors.ink : AppColors.warningInk,
          detail: aVerifier == 0 ? null : formatAmount(somme((p) => p.statut == StatutPaiementCommande.enAttente)),
        ),
        ChiffreCle(
          libelle: l10n.paymentsKpiInApp,
          valeur: formatAmount(somme((p) => p.mode == ModePaiement.application && p.statut.acquis)),
          icone: Icons.phone_iphone_rounded,
          couleur: AppColors.indigo,
        ),
        ChiffreCle(
          libelle: l10n.paymentsKpiOutside,
          valeur: formatAmount(somme((p) => p.mode != ModePaiement.application && p.statut.acquis)),
          icone: Icons.receipt_long_outlined,
          couleur: AppColors.success,
        ),
        ChiffreCle(
          libelle: l10n.paymentsKpiContested,
          valeur: '$contestes',
          icone: Icons.report_gmailerrorred_rounded,
          couleur: contestes == 0 ? AppColors.ink : AppColors.danger,
        ),
      ];
    }
    return [
      ChiffreCle(
        libelle: l10n.paymentsKpiPaid,
        valeur: formatAmount(somme((p) => p.statut.acquis)),
        icone: Icons.savings_outlined,
        couleur: AppColors.success,
      ),
      ChiffreCle(
        libelle: l10n.paymentsKpiPending,
        valeur: formatAmount(somme((p) => p.statut == StatutPaiementCommande.enAttente)),
        icone: Icons.hourglass_bottom_rounded,
        couleur: aVerifier == 0 ? AppColors.ink : AppColors.warningInk,
      ),
      ChiffreCle(
        libelle: l10n.paymentsKpiProtected,
        valeur: formatAmount(somme((p) => p.statut == StatutPaiementCommande.sequestre)),
        icone: Icons.verified_user_outlined,
        couleur: AppColors.indigo,
      ),
      ChiffreCle(
        libelle: l10n.paymentsKpiContested,
        valeur: '$contestes',
        icone: Icons.report_gmailerrorred_rounded,
        couleur: contestes == 0 ? AppColors.ink : AppColors.danger,
      ),
    ];
  }

  Widget _vide(AppLocalizations l10n, List<PaiementSuivi> toutes) => EmptyState(
        icon: Icons.receipt_long_outlined,
        message: toutes.isEmpty ? l10n.paymentsEmpty : l10n.paymentsEmptyFiltered,
      );

  Widget _bureau(BuildContext context, AppLocalizations l10n, List<PaiementSuivi> toutes, List<PaiementSuivi> filtrees) {
    final aVerifier = toutes.where((l) => l.paiement.statut == StatutPaiementCommande.enAttente).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BandeChiffres(chiffres: _chiffres(l10n, toutes)),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            FiltreDeroulant<StatutPaiementCommande>(
              libelle: l10n.filterStatus,
              options: StatutPaiementCommande.values,
              choisies: _statuts,
              compte: (s) => toutes.where((l) => l.paiement.statut == s).length,
              etiquette: (s) => s.label(l10n),
              onChanged: (s) => setState(() => _statuts = s),
            ),
            const SizedBox(width: AppSpacing.sm),
            FiltreDeroulant<ModePaiement>(
              libelle: l10n.paymentsFilterMode,
              options: ModePaiement.values,
              choisies: _modes,
              compte: (m) => toutes.where((l) => l.paiement.mode == m).length,
              etiquette: (m) => m.label(l10n),
              onChanged: (m) => setState(() => _modes = m),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: ChampRecherche(
                  indice: widget.boutique ? l10n.paymentsSearch : l10n.paymentsSearchMine,
                  onChanged: (q) => setState(() => _recherche = q),
                ),
              ),
            ),
          ],
        ),
        if (widget.boutique && aVerifier > 0 && _statuts.isEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _BandeauAVerifier(
            nombre: aVerifier,
            onTap: () => setState(() => _statuts = {StatutPaiementCommande.enAttente}),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        TableauDonnees<PaiementSuivi>(
          lignes: filtrees,
          hauteurLigne: 68,
          onTap: (l) => _ouvrir(context, l),
          vide: _vide(l10n, toutes),
          colonnes: [
            ColonneTableau(
              libelle: widget.boutique ? l10n.paymentsColPayer : l10n.paymentsColShop,
              flex: 5,
              tri: (a, b) => (widget.boutique ? a.commande.nomClient : a.commande.nomBoutique)
                  .compareTo(widget.boutique ? b.commande.nomClient : b.commande.nomBoutique),
              cellule: (l) {
                final nom = widget.boutique ? l.commande.nomClient : l.commande.nomBoutique;
                return CelluleTitre(titre: nom, sousTitre: l.commande.nomProduit, initiales: initialesDe(nom));
              },
            ),
            ColonneTableau(
              libelle: l10n.paymentsColAmount,
              flex: 3,
              tri: (a, b) => a.paiement.montant.compareTo(b.paiement.montant),
              cellule: (l) => Text(
                formatAmount(l.paiement.montant),
                style: AppTypography.label.copyWith(fontSize: 14.5, fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
            ColonneTableau(
              libelle: l10n.paymentsColMode,
              flex: 3,
              masquerSous: 720,
              cellule: (l) => _CelluleMode(paiement: l.paiement),
            ),
            ColonneTableau(
              libelle: l10n.paymentsColProof,
              flex: 3,
              masquerSous: 900,
              cellule: (l) => _PreuveOuReference(paiement: l.paiement),
            ),
            ColonneTableau(
              libelle: l10n.ordersColDate,
              largeur: 116,
              masquerSous: 820,
              tri: (a, b) => a.paiement.datePaiement.compareTo(b.paiement.datePaiement),
              cellule: (l) => Text(formatDate(l.paiement.datePaiement), style: AppTypography.secondary.copyWith(fontSize: 13.5)),
            ),
            ColonneTableau(
              libelle: l10n.ordersColStatus,
              largeur: 132,
              cellule: (l) => StatutPaiementPill(statut: l.paiement.statut),
            ),
            ColonneTableau(
              libelle: l10n.receiptButton,
              largeur: 96,
              cellule: (l) => recuDisponible(l.paiement)
                  ? BoutonRecu(onPressed: () => envoyerRecu(context, l.commande, l.paiement, boutique: widget.boutique))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _telephone(BuildContext context, AppLocalizations l10n, List<PaiementSuivi> toutes, List<PaiementSuivi> filtrees) {
    final aVerifier = toutes.where((l) => l.paiement.statut == StatutPaiementCommande.enAttente).length;
    // Les états présents seulement : pas de filtre qui ne mène à rien.
    final presents = [for (final s in StatutPaiementCommande.values) if (toutes.any((l) => l.paiement.statut == s)) s];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.boutique && aVerifier > 0 && _statuts.isEmpty) ...[
          _BandeauAVerifier(
            nombre: aVerifier,
            onTap: () => setState(() => _statuts = {StatutPaiementCommande.enAttente}),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (presents.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.paymentsAll),
                  selected: _statuts.isEmpty,
                  onSelected: (_) => setState(() => _statuts = {}),
                ),
                for (final s in presents) ...[
                  const SizedBox(width: AppSpacing.xs),
                  ChoiceChip(
                    label: Text('${s.label(l10n)} · ${toutes.where((l) => l.paiement.statut == s).length}'),
                    selected: _statuts.length == 1 && _statuts.first == s,
                    onSelected: (_) => setState(() => _statuts = {s}),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        if (filtrees.isEmpty)
          Padding(padding: const EdgeInsets.only(top: AppSpacing.xl), child: _vide(l10n, toutes))
        else
          for (final l in filtrees) ...[
            _CartePaiement(ligne: l, boutique: widget.boutique, onTap: () => _ouvrir(context, l)),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// « 3 paiements attendent votre vérification » : un geste pour les voir.
class _BandeauAVerifier extends StatelessWidget {
  const _BandeauAVerifier({required this.nombre, required this.onTap});

  final int nombre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warning.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: Row(
            children: [
              const Icon(Icons.fact_check_outlined, color: AppColors.warningInk, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  context.l10n.paymentsToCheckBanner(nombre),
                  style: AppTypography.label.copyWith(color: AppColors.warningInk),
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: AppColors.warningInk, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mode du paiement (icône, libellé, opérateur).
class _CelluleMode extends StatelessWidget {
  const _CelluleMode({required this.paiement});

  final PaiementCommande paiement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final operateur = paiement.operateur;
    return Row(
      children: [
        Icon(_icone(paiement.mode), size: 18, color: paiement.mode == ModePaiement.application ? AppColors.indigo : AppColors.slate),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(paiement.mode.label(l10n), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body.copyWith(fontSize: 13.5)),
              if (operateur != null)
                Text(operateur.label(l10n), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 12.5)),
            ],
          ),
        ),
      ],
    );
  }
}

IconData _icone(ModePaiement mode) => switch (mode) {
      ModePaiement.application => Icons.phone_iphone_rounded,
      ModePaiement.horsApplication => Icons.receipt_long_outlined,
      ModePaiement.especes => Icons.payments_outlined,
    };

/// La pièce qui atteste le paiement : la preuve (photo), sinon la référence
/// de l'opérateur, sinon le numéro de reçu.
class _PreuveOuReference extends StatelessWidget {
  const _PreuveOuReference({required this.paiement});

  final PaiementCommande paiement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chemin = paiement.cheminPreuve;
    if (chemin != null) {
      return TextButton.icon(
        onPressed: () => montrerPreuve(context, chemin),
        style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs), minimumSize: const Size(0, 32)),
        icon: const Icon(Icons.image_outlined, size: 18),
        label: Text(l10n.purchaseViewProof, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
    }
    final texte = paiement.referenceFournisseur ?? (paiement.numeroRecu == null ? null : l10n.receiptNumber('${paiement.numeroRecu}'));
    return Text(
      texte ?? '—',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.secondary.copyWith(fontSize: 12.5, fontFeatures: const [FontFeature.tabularFigures()]),
    );
  }
}

/// Un paiement au téléphone : qui, combien, comment, où en est-il ; la
/// boutique confirme ou conteste sur place.
class _CartePaiement extends ConsumerWidget {
  const _CartePaiement({required this.ligne, required this.boutique, required this.onTap});

  final PaiementSuivi ligne;
  final bool boutique;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = ligne.paiement;
    final c = ligne.commande;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: (p.mode == ModePaiement.application ? AppColors.indigo : AppColors.slate).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.sm),
                ),
                child: Icon(_icone(p.mode), size: 20, color: p.mode == ModePaiement.application ? AppColors.indigo : AppColors.slate),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(boutique ? c.nomClient : c.nomBoutique, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong),
                    Text(
                      '${c.nomProduit} · ${formatDate(p.datePaiement)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.secondary.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(formatAmount(p.montant), style: AppTypography.amountInline),
                  const SizedBox(height: 2),
                  StatutPaiementPill(statut: p.statut),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  [p.mode.label(l10n), if (p.operateur != null) p.operateur!.label(l10n)].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.micro.copyWith(fontWeight: FontWeight.w500),
                ),
              ),
              // Preuve et reçu côte à côte : la preuve cède la place (libellé
              // abrégé) plutôt que de déborder sur un petit téléphone.
              Flexible(child: _PreuveOuReference(paiement: p)),
              if (recuDisponible(p)) BoutonRecu(onPressed: () => envoyerRecu(context, c, p, boutique: boutique)),
            ],
          ),
          if (boutique && p.statut == StatutPaiementCommande.enAttente) ...[
            const SizedBox(height: AppSpacing.xs),
            ExamenPaiement(paiement: p, occupe: occupe),
          ],
        ],
      ),
    );
  }
}

/// Détail d'un paiement (panneau latéral au bureau, feuille au téléphone).
/// Relu en direct : après « Confirmer », l'état change sous les yeux.
class _DetailPaiement extends ConsumerWidget {
  const _DetailPaiement({required this.boutique, required this.paiementId});

  final bool boutique;
  final String paiementId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commandes = ref.watch(boutique ? commandesBoutiqueProvider : mesAchatsProvider).value ?? const <Commande>[];
    final ligne = _PaiementsPageState.aplatir(commandes).where((l) => l.paiement.id == paiementId).firstOrNull;
    if (ligne == null) return const SizedBox(height: 200, child: ChargeurCentre());
    final p = ligne.paiement;
    final c = ligne.commande;
    final occupe = ref.watch(actionMarcheProvider).isLoading;

    Widget info(String libelle, String valeur) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(libelle, style: AppTypography.secondary)),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  valeur,
                  textAlign: TextAlign.end,
                  style: AppTypography.bodyStrong.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ],
          ),
        );

    final (explication, couleur) = switch (p.statut) {
      StatutPaiementCommande.enAttente => (boutique ? l10n.paymentsExplainPendingShop : l10n.paymentsExplainPendingMine, AppColors.warningInk),
      StatutPaiementCommande.sequestre => (boutique ? l10n.paymentsExplainEscrowShop : l10n.paymentsExplainEscrowMine, AppColors.indigo),
      StatutPaiementCommande.conteste => (boutique ? l10n.paymentsExplainContestedShop : l10n.paymentsExplainContestedMine, AppColors.danger),
      StatutPaiementCommande.rembourse => (l10n.paymentsExplainRefunded, AppColors.slate),
      StatutPaiementCommande.confirme || StatutPaiementCommande.verse => (l10n.paymentsExplainDone, AppColors.success),
    };
    // Le client libère l'argent protégé une fois le produit remis.
    final peutConfirmerReception =
        !boutique && c.statut == StatutCommande.soldee && c.remiseSignaleeLe != null && p.statut == StatutPaiementCommande.sequestre;
    final peutRedeclarer = !boutique && p.statut == StatutPaiementCommande.conteste && c.statut == StatutCommande.enCours;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(c.nomProduit, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.sectionTitle),
                  ),
                  StatutPaiementPill(statut: p.statut),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(formatAmount(p.montant), style: AppTypography.amountXl.copyWith(fontSize: 30)),
              Text(boutique ? c.nomClient : c.nomBoutique, style: AppTypography.secondary),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: couleur.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          ),
          child: Text(explication, style: AppTypography.label.copyWith(color: couleur)),
        ),
        if (p.motifContestation != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(p.motifContestation!, style: AppTypography.secondary.copyWith(color: AppColors.danger)),
        ],
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              info(l10n.paymentsColMode, p.mode.label(l10n)),
              if (p.operateur != null) info(l10n.paymentsOperator, p.operateur!.label(l10n)),
              if (p.referenceFournisseur != null) info(l10n.paymentsReference, p.referenceFournisseur!),
              info(l10n.paymentsPaidOn, formatDate(p.datePaiement)),
              info(l10n.paymentsDeclaredOn, formatDate(p.creeLe)),
              if (boutique) info(l10n.purchasePhone, NumeroCameroun.lire(c.telephoneClient)?.affiche ?? c.telephoneClient),
            ],
          ),
        ),
        if (p.note != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(p.note!, style: AppTypography.secondary),
        ],
        if (recuDisponible(p) || p.statut == StatutPaiementCommande.enAttente) ...[
          const SizedBox(height: AppSpacing.md),
          CarteRecu(commande: c, paiement: p, boutique: boutique),
        ],
        if (p.mode == ModePaiement.horsApplication) ...[
          const SizedBox(height: AppSpacing.md),
          Text(l10n.paymentsProof, style: AppTypography.label),
          const SizedBox(height: AppSpacing.xs),
          if (p.cheminPreuve case final chemin?)
            _ApercuPreuve(chemin: chemin)
          else
            Text(l10n.paymentsNoProof, style: AppTypography.secondary),
        ],
        if (boutique && p.statut == StatutPaiementCommande.enAttente) ...[
          const SizedBox(height: AppSpacing.lg),
          ExamenPaiement(paiement: p, occupe: occupe),
        ],
        if (peutConfirmerReception) ...[
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.purchaseConfirmReception,
            icon: Icons.check_rounded,
            busy: occupe,
            onPressed: occupe
                ? null
                : () async {
                    final ok = await confirmer(
                      context,
                      titre: l10n.purchaseConfirmReceptionTitle,
                      message: l10n.purchaseConfirmReceptionMessage(c.nomBoutique),
                      libelleConfirmation: l10n.purchaseConfirmReception,
                    );
                    if (!ok || !context.mounted) return;
                    final fait = await lancerAction(
                      context,
                      ref,
                      (depot) => depot.confirmerReception(c.id),
                      succes: l10n.purchaseReceptionConfirmed,
                    );
                    if (fait) HapticFeedback.mediumImpact();
                  },
          ),
        ],
        if (peutRedeclarer) ...[
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.paymentsRedeclare,
            icon: Icons.upload_file_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              context.push(AppRouter.payerAchatPath(c.id));
            },
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: boutique ? l10n.paymentsOpenOrder : l10n.paymentsOpenPurchase,
          icon: Icons.open_in_new_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: () {
            Navigator.of(context).pop();
            context.push(boutique ? AppRouter.commandeBoutiquePath(c.id) : AppRouter.achatPath(c.id));
          },
        ),
      ],
    );
  }
}

/// La preuve dans le détail, en vignette ; plein écran au toucher.
class _ApercuPreuve extends ConsumerStatefulWidget {
  const _ApercuPreuve({required this.chemin});

  final String chemin;

  @override
  ConsumerState<_ApercuPreuve> createState() => _ApercuPreuveState();
}

class _ApercuPreuveState extends ConsumerState<_ApercuPreuve> {
  late final _image = ref.read(marcheRepositoryProvider).preuve(widget.chemin);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      child: Material(
        color: AppColors.field,
        child: InkWell(
          onTap: () => montrerPreuve(context, widget.chemin),
          child: SizedBox(
            height: 220,
            child: FutureBuilder(
              future: _image,
              builder: (context, instantane) {
                if (instantane.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(messageErreurAuth(instantane.error!), style: AppTypography.secondary, textAlign: TextAlign.center),
                    ),
                  );
                }
                if (!instantane.hasData) return const ChargeurCentre();
                return Image.memory(
                  instantane.data!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  // Fichier illisible : l'icône plutôt qu'une erreur.
                  errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined, color: AppColors.slate, size: 32)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
