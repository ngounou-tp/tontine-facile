import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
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
import '../../../../shared/widgets/en_tete_onglets.dart';
import '../../../../shared/widgets/tableau.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Commandes reçues. Premier onglet : ce qui attend la boutique
/// (demandes, paiements à vérifier, remises, litiges) — façon boîte de
/// réception, vide quand tout est traité.
class CommandesBoutiquePage extends ConsumerWidget {
  const CommandesBoutiquePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final commandesAsync = ref.watch(commandesBoutiqueProvider);
    if (context.styleAppli == StyleAppli.bureau) return const _CommandesBureau();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: enTeteAOnglets(
          titre: l10n.shopOrdersTitle,
          // Barre latérale ou rail : la section y est déjà, pas de retour.
          automaticallyImplyLeading: !context.disposition.aNavigationLaterale,
          leading: context.disposition.aNavigationLaterale
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  tooltip: l10n.commonBack,
                  onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.boutiquePath),
                ),
          actions: [
            // Tous les paiements reçus, preuves et confirmations.
            IconButton(
              tooltip: l10n.paymentsTitle,
              icon: const Icon(Icons.price_check_rounded),
              onPressed: () => context.push(AppRouter.paiementsBoutiquePath),
            ),
          ],
          onglets: [
            Tab(text: l10n.shopOrdersToHandle(commandesAsync.value?.where((c) => c.demandeActionBoutique).length ?? 0)),
            Tab(text: l10n.shopOrdersActive),
            Tab(text: l10n.shopOrdersClosed),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => context.push(AppRouter.nouvelleVentePath),
          icon: const Icon(Icons.add_shopping_cart_rounded),
          label: Text(l10n.saleNew),
        ),
        body: SafeArea(
          child: commandesAsync.when(
            loading: () => const LoadingView(),
            error: (erreur, _) =>
                ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(commandesBoutiqueProvider)),
            data: (commandes) {
              final aTraiter = commandes.where((c) => c.demandeActionBoutique).toList()
                ..sort((a, b) => a.creeLe.compareTo(b.creeLe));
              final enCours = commandes
                  .where((c) => !c.demandeActionBoutique && c.statut.ouverte)
                  .toList();
              final terminees = commandes.where((c) => c.statut.terminee).toList();
              return TabBarView(
                children: [
                  _Liste(commandes: aTraiter, vide: l10n.shopOrdersNothingToHandle, icone: Icons.inbox_outlined),
                  _Liste(commandes: enCours, vide: l10n.shopOrdersNoneActive, icone: Icons.payments_outlined),
                  _Liste(commandes: terminees, vide: l10n.shopOrdersNoneClosed, icone: Icons.history_rounded),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Liste extends StatelessWidget {
  const _Liste({required this.commandes, required this.vide, required this.icone});

  final List<Commande> commandes;
  final String vide;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    if (commandes.isEmpty) return EmptyState(icon: icone, message: vide);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
      itemCount: commandes.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) => _CarteCommande(commande: commandes[i]),
    );
  }
}

class _CarteCommande extends StatelessWidget {
  const _CarteCommande({required this.commande});

  final Commande commande;

  String? _raison(AppLocalizations l10n) {
    if (commande.statut == StatutCommande.enAttente) return l10n.shopOrderReasonNew;
    if (commande.statut == StatutCommande.litige) return l10n.shopOrderReasonDispute;
    final aVerifier = commande.aVerifier;
    if (aVerifier.isNotEmpty) {
      return l10n.shopOrderReasonCheck(formatAmount(aVerifier.fold(0, (t, p) => t + p.montant)));
    }
    if (commande.statut == StatutCommande.soldee && commande.remiseSignaleeLe == null) return l10n.shopOrderReasonHandover;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final raison = _raison(l10n);
    final retard = commande.statut == StatutCommande.enCours ? commande.retard(DateTime.now()) : 0;
    return AppCard(
      onTap: () => context.push(AppRouter.commandeBoutiquePath(commande.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(commande.nomClient, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      '${commande.nomProduit} · ${formatAmount(commande.total)}',
                      style: AppTypography.secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              StatutCommandePill(statut: commande.statut),
            ],
          ),
          if (commande.statut != StatutCommande.enAttente && commande.statut != StatutCommande.refusee) ...[
            const SizedBox(height: AppSpacing.sm),
            ProgressionAchat.de(commande),
          ],
          if (raison != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.indigo),
                const SizedBox(width: 4),
                Expanded(child: Text(raison, style: AppTypography.label.copyWith(color: AppColors.indigo))),
              ],
            ),
          ] else if (retard > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.shopOrderLate(formatAmount(retard)), style: AppTypography.label.copyWith(color: AppColors.danger)),
          ] else if (commande.statut.terminee) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(formatDate(commande.cloturee ?? commande.decideeLe ?? commande.creeLe), style: AppTypography.micro),
          ],
        ],
      ),
    );
  }
}


/// Bureau : chiffres du jour, onglets et recherche, tableau paginé ;
/// « Nouvelle vente » dans l'en-tête.
class _CommandesBureau extends ConsumerStatefulWidget {
  const _CommandesBureau();

  @override
  ConsumerState<_CommandesBureau> createState() => _CommandesBureauState();
}

enum _Filtre { aTraiter, enCours, terminees }

class _CommandesBureauState extends ConsumerState<_CommandesBureau> {
  /// Vide : toutes les commandes.
  var _filtres = <_Filtre>{};
  var _recherche = '';

  String? _raison(AppLocalizations l10n, Commande c) {
    if (c.statut == StatutCommande.enAttente) return l10n.shopOrderReasonNew;
    if (c.statut == StatutCommande.litige) return l10n.shopOrderReasonDispute;
    if (c.aVerifier.isNotEmpty) return l10n.shopOrderReasonCheck(formatAmount(c.aVerifier.fold(0, (t, p) => t + p.montant)));
    if (c.statut == StatutCommande.soldee && c.remiseSignaleeLe == null) return l10n.shopOrderReasonHandover;
    return null;
  }

  /// Aperçu d'une commande dans le panneau latéral : l'essentiel, bien rangé,
  /// et le lien vers la fiche complète.
  Future<void> _apercu(BuildContext context, AppLocalizations l10n, Commande c) {
    final raison = _raison(l10n, c);
    final retard = c.statut == StatutCommande.enCours ? c.retard(DateTime.now()) : 0;
    Widget ligne(String libelle, String valeur, {Color? couleur}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Expanded(child: Text(libelle, style: AppTypography.secondary)),
              Text(valeur, style: AppTypography.bodyStrong.copyWith(color: couleur, fontFeatures: const [FontFeature.tabularFigures()])),
            ],
          ),
        );
    return ouvrirPanneauLateral(
      context,
      titre: l10n.shopOrderTitle,
      contenu: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(c.nomProduit, style: AppTypography.sectionTitle, maxLines: 2, overflow: TextOverflow.ellipsis)),
                    StatutCommandePill(statut: c.statut),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(formatAmount(c.total), style: AppTypography.amountXl.copyWith(fontSize: 30)),
                Text(c.periodicite.plan(l10n, c.echeances, formatAmount(c.montantEcheance)), style: AppTypography.secondary.copyWith(color: AppColors.indigo)),
                if (c.statut != StatutCommande.enAttente && c.statut != StatutCommande.refusee) ...[
                  const SizedBox(height: AppSpacing.md),
                  ProgressionAchat.de(c),
                ],
              ],
            ),
          ),
          if (raison != null || retard > 0) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: (retard > 0 && raison == null ? AppColors.danger : AppColors.indigo).withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
              ),
              child: Row(
                children: [
                  Icon(Icons.arrow_forward_rounded, size: 18, color: retard > 0 && raison == null ? AppColors.danger : AppColors.indigo),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      raison ?? l10n.shopOrderLate(formatAmount(retard)),
                      style: AppTypography.label.copyWith(color: retard > 0 && raison == null ? AppColors.danger : AppColors.indigo),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              children: [
                ligne(l10n.shopOrderCustomer, c.nomClient),
                ligne(l10n.purchasePhone, NumeroCameroun.lire(c.telephoneClient)?.affiche ?? c.telephoneClient),
                const Divider(height: AppSpacing.md),
                ligne(l10n.ordersColPaid, formatAmount(c.paye), couleur: AppColors.success),
                if (c.du > c.paye) ligne(l10n.ordersKpiToCollect, formatAmount(c.du - c.paye)),
                ligne(l10n.ordersColDate, formatDate(c.creeLe)),
              ],
            ),
          ),
          if (c.message != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.chat_bubble_outline_rounded, color: AppColors.slate, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(c.message!, style: AppTypography.body)),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.ordersOpen,
            icon: Icons.open_in_new_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              context.push(AppRouter.commandeBoutiquePath(c.id));
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final commandesAsync = ref.watch(commandesBoutiqueProvider);
    return PageCarnet(
      titre: l10n.shopOrdersTitle,
      largeurMax: AppLayout.contentMax + 240,
      actions: [
        ActionCarnet(
          libelle: l10n.saleNew,
          icone: Icons.add_shopping_cart_rounded,
          principale: true,
          onTap: () => context.push(AppRouter.nouvelleVentePath),
        ),
      ],
      enfants: [
        commandesAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(commandesBoutiqueProvider)),
          data: (commandes) => _contenu(context, l10n, commandes),
        ),
      ],
    );
  }

  Widget _contenu(BuildContext context, AppLocalizations l10n, List<Commande> commandes) {
    final aTraiter = commandes.where((c) => c.demandeActionBoutique).toList();
    final ouvertes = commandes.where((c) => c.statut.ouverte).toList();
    final resteAEncaisser = ouvertes.fold<int>(0, (t, c) => t + c.reste);
    final encaisse = commandes.fold<int>(0, (t, c) => t + c.paye);
    _Filtre groupe(Commande c) => c.demandeActionBoutique
        ? _Filtre.aTraiter
        : c.statut.terminee
            ? _Filtre.terminees
            : _Filtre.enCours;
    final filtrees = commandes
        .where((c) => _filtres.isEmpty || _filtres.contains(groupe(c)))
        .where((c) {
          final q = _recherche.trim().toLowerCase();
          return q.isEmpty || c.nomClient.toLowerCase().contains(q) || c.nomProduit.toLowerCase().contains(q);
        })
        .toList()
      ..sort((a, b) => b.creeLe.compareTo(a.creeLe));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BandeChiffres(chiffres: [
          ChiffreCle(libelle: l10n.ordersKpiToHandle, valeur: '${aTraiter.length}', icone: Icons.inbox_outlined, couleur: aTraiter.isEmpty ? AppColors.ink : AppColors.warningInk),
          ChiffreCle(libelle: l10n.ordersKpiActive, valeur: '${ouvertes.length}', icone: Icons.autorenew_rounded),
          ChiffreCle(libelle: l10n.ordersKpiToCollect, valeur: formatAmount(resteAEncaisser), icone: Icons.schedule_rounded),
          ChiffreCle(libelle: l10n.ordersKpiCollected, valeur: formatAmount(encaisse), icone: Icons.savings_outlined, couleur: AppColors.success),
        ]),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            FiltreDeroulant<_Filtre>(
              libelle: l10n.filterStatus,
              options: _Filtre.values,
              choisies: _filtres,
              compte: (f) => commandes.where((c) => groupe(c) == f).length,
              etiquette: (f) => switch (f) {
                _Filtre.aTraiter => l10n.ordersKpiToHandle,
                _Filtre.enCours => l10n.shopOrdersActive,
                _Filtre.terminees => l10n.shopOrdersClosed,
              },
              onChanged: (f) => setState(() => _filtres = f),
            ),
            const SizedBox(width: AppSpacing.md),
            // La recherche rétrécit avec la fenêtre plutôt que de déborder.
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: ChampRecherche(indice: l10n.ordersSearch, onChanged: (q) => setState(() => _recherche = q)),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TableauDonnees<Commande>(
          lignes: filtrees,
          onTap: (c) => _apercu(context, l10n, c),
          vide: EmptyState(
            icon: Icons.inbox_outlined,
            message: _filtres.length == 1 && _filtres.first == _Filtre.aTraiter
                ? l10n.shopOrdersNothingToHandle
                : _filtres.length == 1 && _filtres.first == _Filtre.terminees
                    ? l10n.shopOrdersNoneClosed
                    : l10n.shopOrdersNoneActive,
          ),
          colonnes: [
            ColonneTableau(
              libelle: l10n.ordersColClient,
              flex: 5,
              tri: (a, b) => a.nomClient.compareTo(b.nomClient),
              cellule: (c) => CelluleTitre(titre: c.nomClient, sousTitre: c.nomProduit, initiales: initialesDe(c.nomClient)),
            ),
            ColonneTableau(
              libelle: l10n.ordersColPayment,
              flex: 4,
              masquerSous: 560,
              marge: const EdgeInsets.only(right: AppSpacing.xl),
              tri: (a, b) => (a.du == 0 ? 0 : a.paye / a.du).compareTo(b.du == 0 ? 0 : b.paye / b.du),
              cellule: (c) => CelluleProgression(
                valeur: c.paye,
                total: c.du,
                texte: '${formatNumber(c.paye)} / ${formatAmount(c.du)}',
                couleur: c.statut == StatutCommande.litige ? AppColors.danger : AppColors.success,
              ),
            ),
            ColonneTableau(
              libelle: l10n.ordersColStatus,
              largeur: 160,
              cellule: (c) => StatutCommandePill(statut: c.statut),
            ),
            ColonneTableau(
              libelle: l10n.ordersColDate,
              largeur: 120,
              masquerSous: 760,
              tri: (a, b) => a.creeLe.compareTo(b.creeLe),
              cellule: (c) => Text(formatDate(c.creeLe), style: AppTypography.secondary.copyWith(fontSize: 13.5)),
            ),
          ],
        ),
      ],
    );
  }
}
