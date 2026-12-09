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
