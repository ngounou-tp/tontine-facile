import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/carnet.dart';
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
        appBar: AppBar(
          flexibleSpace: const AuroraEnTete(),
          // Barre latérale ou rail : la section y est déjà, pas de retour.
          automaticallyImplyLeading: !context.disposition.aNavigationLaterale,
          leading: context.disposition.aNavigationLaterale
              ? null
              : IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: l10n.commonBack,
            onPressed: () => context.canPop() ? context.pop() : context.go(AppRouter.boutiquePath),
          ),
          title: Text(l10n.shopOrdersTitle),
          bottom: TabBar(
            labelColor: AppColors.surface,
            unselectedLabelColor: AppColors.onInkMuted,
            indicatorColor: AppColors.accent,
            dividerColor: Colors.transparent,
            tabs: [
              Tab(text: l10n.shopOrdersToHandle(commandesAsync.value?.where((c) => c.demandeActionBoutique).length ?? 0)),
              Tab(text: l10n.shopOrdersActive),
              Tab(text: l10n.shopOrdersClosed),
            ],
          ),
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

enum _Filtre { aTraiter, enCours, terminees, toutes }

class _CommandesBureauState extends ConsumerState<_CommandesBureau> {
  var _filtre = _Filtre.aTraiter;
  var _recherche = '';

  String? _raison(AppLocalizations l10n, Commande c) {
    if (c.statut == StatutCommande.enAttente) return l10n.shopOrderReasonNew;
    if (c.statut == StatutCommande.litige) return l10n.shopOrderReasonDispute;
    if (c.aVerifier.isNotEmpty) return l10n.shopOrderReasonCheck(formatAmount(c.aVerifier.fold(0, (t, p) => t + p.montant)));
    if (c.statut == StatutCommande.soldee && c.remiseSignaleeLe == null) return l10n.shopOrderReasonHandover;
    return null;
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
    final filtrees = switch (_filtre) {
      _Filtre.aTraiter => aTraiter,
      _Filtre.enCours => commandes.where((c) => !c.demandeActionBoutique && c.statut.ouverte).toList(),
      _Filtre.terminees => commandes.where((c) => c.statut.terminee).toList(),
      _Filtre.toutes => List.of(commandes),
    }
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
            SegmentCarnet<_Filtre>(
              valeurs: _Filtre.values,
              choisie: _filtre,
              libelle: (f) => switch (f) {
                _Filtre.aTraiter => l10n.shopOrdersToHandle(aTraiter.length),
                _Filtre.enCours => l10n.shopOrdersActive,
                _Filtre.terminees => l10n.shopOrdersClosed,
                _Filtre.toutes => l10n.ordersAll,
              },
              onChanged: (f) => setState(() => _filtre = f),
            ),
            const Spacer(),
            ChampRecherche(indice: l10n.ordersSearch, onChanged: (q) => setState(() => _recherche = q)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        TableauDonnees<Commande>(
          lignes: filtrees,
          onTap: (c) => context.push(AppRouter.commandeBoutiquePath(c.id)),
          vide: EmptyState(
            icon: Icons.inbox_outlined,
            message: switch (_filtre) {
              _Filtre.aTraiter => l10n.shopOrdersNothingToHandle,
              _Filtre.terminees => l10n.shopOrdersNoneClosed,
              _ => l10n.shopOrdersNoneActive,
            },
          ),
          colonnes: [
            ColonneTableau(
              libelle: l10n.ordersColClient,
              flex: 3,
              tri: (a, b) => a.nomClient.compareTo(b.nomClient),
              cellule: (c) => CelluleTitre(titre: c.nomClient, sousTitre: formatDate(c.creeLe), initiales: initialesDe(c.nomClient)),
            ),
            ColonneTableau(
              libelle: l10n.ordersColProduct,
              flex: 3,
              tri: (a, b) => a.nomProduit.compareTo(b.nomProduit),
              cellule: (c) => Text(c.nomProduit, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body.copyWith(fontSize: 14.5)),
            ),
            ColonneTableau(
              libelle: l10n.ordersColTotal,
              flex: 2,
              alignement: Alignment.centerRight,
              marge: const EdgeInsets.only(right: AppSpacing.lg),
              tri: (a, b) => a.total.compareTo(b.total),
              cellule: (c) => Text(formatAmount(c.total), style: AppTypography.amountInline.copyWith(fontSize: 14.5)),
            ),
            ColonneTableau(
              libelle: l10n.ordersColPaid,
              flex: 3,
              tri: (a, b) => (a.du == 0 ? 0 : a.paye / a.du).compareTo(b.du == 0 ? 0 : b.paye / b.du),
              cellule: (c) => CelluleProgression(
                valeur: c.paye,
                total: c.du,
                texte: '${formatNumber(c.paye)} / ${formatNumber(c.du)}',
                couleur: c.statut == StatutCommande.litige ? AppColors.danger : AppColors.success,
              ),
            ),
            ColonneTableau(
              libelle: l10n.ordersColStatus,
              largeur: 150,
              alignement: Alignment.center,
              cellule: (c) => StatutCommandePill(statut: c.statut),
            ),
            ColonneTableau(
              libelle: l10n.ordersColNext,
              flex: 3,
              cellule: (c) {
                final raison = _raison(l10n, c);
                final retard = c.statut == StatutCommande.enCours ? c.retard(DateTime.now()) : 0;
                if (raison != null) {
                  return Text(raison, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.label.copyWith(color: AppColors.indigo, fontSize: 13));
                }
                if (retard > 0) {
                  return Text(l10n.shopOrderLate(formatAmount(retard)), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.label.copyWith(color: AppColors.danger, fontSize: 13));
                }
                return Text('—', style: AppTypography.secondary);
              },
            ),
          ],
        ),
      ],
    );
  }
}
