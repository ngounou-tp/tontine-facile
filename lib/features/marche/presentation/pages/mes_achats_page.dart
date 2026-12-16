import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/documents/documents_pdf.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

enum _Filtre { tous, aPayer, enAttente, termines }

bool _aPayer(Commande c) => c.statut == StatutCommande.enCours || c.statut == StatutCommande.litige;
bool _enAttente(Commande c) => c.statut == StatutCommande.enAttente || c.statut == StatutCommande.soldee;

/// Mes achats à crédit. Une question : « combien dois-je payer, et
/// quand ? » — d'où le total restant en tête (carte nuit sur mobile, trois
/// chiffres au bureau), puis ce qui est à payer, ce qui attend, ce qui est
/// fini. Au bureau, un tableau filtrable et le relevé en PDF.
class MesAchatsPage extends ConsumerStatefulWidget {
  const MesAchatsPage({super.key});

  @override
  ConsumerState<MesAchatsPage> createState() => _MesAchatsPageState();
}

class _MesAchatsPageState extends ConsumerState<MesAchatsPage> {
  _Filtre _filtre = _Filtre.tous;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final bureau = style == StyleAppli.bureau;
    final achatsAsync = ref.watch(mesAchatsProvider);
    final achats = achatsAsync.value ?? const <Commande>[];

    final marche = ActionCarnet(
      libelle: bureau ? l10n.purchasesGoToMarket : l10n.marketTitle,
      icone: Icons.storefront_outlined,
      onTap: () => context.go(AppRouter.marchePath),
    );
    final exporter = bureau && achats.isNotEmpty
        ? ActionCarnet(
            libelle: l10n.purchasesExportPdf,
            icone: Icons.picture_as_pdf_outlined,
            principale: true,
            onTap: () => partagerDocument(
              context,
              () => DocumentsPdf.mesAchats(
                client: achats.first.nomClient,
                reste: achats.where(_aPayer).fold(0, (t, c) => t + c.reste),
                achats: [
                  for (final c in achats) (c.nomProduit, c.nomBoutique, c.paye, c.du, c.statut.label(l10n)),
                ],
              ),
              'mes-achats.pdf',
            ),
          )
        : null;

    final List<Widget> enfants = achatsAsync.when(
      loading: () => const [LoadingView()],
      error: (erreur, _) => [
        ErrorView(message: messageErreurAuth(erreur), onRetry: () => ref.invalidate(mesAchatsProvider)),
      ],
      data: (achats) {
        if (achats.isEmpty) {
          return [
            EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: l10n.purchasesEmptyTitle,
              message: l10n.purchasesEmpty,
              actionLabel: l10n.purchasesExplore,
              onAction: () => context.go(AppRouter.marchePath),
            ),
          ];
        }
        final aPayer = achats.where(_aPayer).toList();
        final enAttente = achats.where(_enAttente).toList();
        final termines = achats.where((c) => c.statut.terminee).toList();

        if (bureau) {
          final visibles = switch (_filtre) {
            _Filtre.tous => achats,
            _Filtre.aPayer => aPayer,
            _Filtre.enAttente => enAttente,
            _Filtre.termines => termines,
          };
          return [
            _Chiffres(achats: achats),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: SegmentCarnet<_Filtre>(
                valeurs: _Filtre.values,
                choisie: _filtre,
                libelle: (f) => switch (f) {
                  _Filtre.tous => l10n.purchasesFilterAll(achats.length),
                  _Filtre.aPayer => l10n.purchasesFilterToPay(aPayer.length),
                  _Filtre.enAttente => l10n.purchasesFilterWaiting(enAttente.length),
                  _Filtre.termines => l10n.purchasesFilterDone(termines.length),
                },
                onChanged: (f) => setState(() => _filtre = f),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _TableauAchats(achats: visibles),
          ];
        }

        final retrait = style == StyleAppli.android ? 0.0 : 72.0;
        return [
          _Synthese(achats: achats),
          const SizedBox(height: AppSpacing.sm),
          // Chaque paiement, sa preuve et son état.
          AppCard(
            onTap: () => context.push(AppRouter.mesPaiementsPath),
            child: Row(
              children: [
                const Icon(Icons.receipt_rounded, color: AppColors.indigo),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(l10n.paymentsMineTitle, style: AppTypography.bodyStrong)),
                const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final (titre, liste) in [
            (l10n.purchasesToPay, aPayer),
            (l10n.purchasesWaiting, enAttente),
            (l10n.purchasesDone, termines),
          ])
            if (liste.isNotEmpty)
              ListeGroupee(
                titre: titre,
                retrait: retrait,
                enfants: [for (final c in liste) _ligne(context, c)],
              ),
        ];
      },
    );

    return PageCarnet(
      titre: l10n.purchasesTitle,
      surtitre: bureau ? l10n.purchasesSurtitle : null,
      retour: bureau ? null : l10n.marketTitle,
      retourVers: AppRouter.marchePath,
      actions: [if (!bureau || exporter == null) marche else ...[marche, exporter]],
      enfants: enfants,
    );
  }

  LigneCarnet _ligne(BuildContext context, Commande c) {
    final l10n = context.l10n;
    final retard = c.statut == StatutCommande.enCours ? c.retard(DateTime.now()) : 0;
    final suivi = c.statut != StatutCommande.enAttente && c.statut != StatutCommande.refusee;
    return LigneCarnet(
      tete: VisuelProduit(graine: c.produitId, categorie: CategorieBoutique.autre, taille: 44),
      titre: c.nomProduit,
      // Tout payé : la seule chose qui reste à faire, c'est confirmer la réception.
      sousTitre: c.statut == StatutCommande.soldee
          ? l10n.purchaseConfirmReceptionHint
          : suivi
              ? l10n.purchasesShopPaidOf(c.nomBoutique, formatNumber(c.paye), formatAmount(c.du))
              : c.nomBoutique,
      fin: retard > 0 ? AppPill(label: l10n.purchasesLateTag, tone: AppTone.danger) : StatutCommandePill(statut: c.statut),
      onTap: () => context.push(AppRouter.achatPath(c.id)),
    );
  }
}

/// Synthèse des achats en cours : reste, retard, payé, protégé.
({int reste, int paye, int protege, int retard, int joursRetard, Echeance? prochaine, Commande? commande}) _synthese(
  List<Commande> achats,
) {
  final actifs = achats.where(_aPayer);
  final maintenant = DateTime.now();
  final prochaines = [
    for (final c in actifs)
      if (c.prochaineEcheance != null) (commande: c, echeance: c.prochaineEcheance!),
  ]..sort((a, b) => a.echeance.date.compareTo(b.echeance.date));
  final prochaine = prochaines.firstOrNull;
  final retard = actifs.where((c) => c.statut == StatutCommande.enCours).fold(0, (t, c) => t + c.retard(maintenant));
  final jours = prochaine == null ? 0 : DateUtils.dateOnly(maintenant).difference(DateUtils.dateOnly(prochaine.echeance.date)).inDays;
  return (
    reste: actifs.fold(0, (t, c) => t + c.reste),
    paye: achats.where((c) => c.statut != StatutCommande.annulee).fold(0, (t, c) => t + c.paye),
    protege: achats.fold(0, (t, c) => t + c.enSequestre),
    retard: retard,
    joursRetard: jours,
    prochaine: prochaine?.echeance,
    commande: prochaine?.commande,
  );
}

/// Mobile : le chiffre qui compte sur une carte nuit.
class _Synthese extends StatelessWidget {
  const _Synthese({required this.achats});

  final List<Commande> achats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = _synthese(achats);
    return CarteNuit(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.purchasesLeftToPay, style: AppTypography.onBrand),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatAmount(s.reste),
              style: AppTypography.amountXl.copyWith(color: AppColors.surface, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1.2),
            ),
          ),
          if (s.prochaine != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              s.retard > 0 && s.joursRetard > 0
                  ? l10n.purchasesLateBy(formatAmount(s.retard), s.joursRetard)
                  : l10n.purchasesNextDue(
                      formatAmount(s.prochaine!.reste),
                      formatEcheanceRelative(s.prochaine!.date),
                      s.commande!.nomProduit,
                    ),
              style: AppTypography.onBrand.copyWith(color: s.retard > 0 ? AppColors.accent : null),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: TuileNuit(libelle: l10n.purchasesPaidTotal, valeur: formatAmount(s.paye))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: TuileNuit(libelle: l10n.purchasesInEscrow, valeur: formatAmount(s.protege))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bureau : trois cartes chiffrées.
class _Chiffres extends StatelessWidget {
  const _Chiffres({required this.achats});

  final List<Commande> achats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = _synthese(achats);
    Widget carte(String libelle, int montant, String? detail, {Color? couleurDetail, bool nuit = false}) {
      final contenu = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(libelle, style: nuit ? AppTypography.onBrand : AppTypography.secondary),
          const SizedBox(height: AppSpacing.xs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatAmount(montant),
              style: AppTypography.amountXl.copyWith(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                color: nuit ? AppColors.surface : null,
              ),
            ),
          ),
          if (detail != null)
            Text(
              detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: (nuit ? AppTypography.onBrand : AppTypography.secondary).copyWith(color: couleurDetail),
            ),
        ],
      );
      if (nuit) return CarteNuit(rayon: AppSpacing.cardRadius, child: contenu);
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.line),
        ),
        child: contenu,
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: carte(
              l10n.purchasesLeftToPay,
              s.reste,
              s.retard > 0 && s.joursRetard > 0
                  ? l10n.purchasesLateBy(formatAmount(s.retard), s.joursRetard)
                  : s.prochaine == null
                      ? null
                      : l10n.purchaseNextInstallment(formatAmount(s.prochaine!.reste), formatEcheanceRelative(s.prochaine!.date)),
              couleurDetail: s.retard > 0 ? AppColors.accent : null,
              nuit: true,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: carte(l10n.purchasesPaidTotal, s.paye, l10n.purchasesPaidAcross(achats.length))),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: carte(l10n.purchasesInEscrow, s.protege, l10n.purchasesEscrowHint)),
        ],
      ),
    );
  }
}

class _TableauAchats extends StatelessWidget {
  const _TableauAchats({required this.achats});

  final List<Commande> achats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entete = AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700);
    Widget col(String t, int flex, {TextAlign align = TextAlign.start}) => Expanded(
          flex: flex,
          child: Text(t.toUpperCase(), textAlign: align, maxLines: 1, overflow: TextOverflow.ellipsis, style: entete),
        );
    final maintenant = DateTime.now();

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
                  col(l10n.purchasesColItem, 4),
                  col(l10n.purchasesColShop, 3),
                  col(l10n.purchasesColPaid, 3, align: TextAlign.end),
                  col(l10n.purchasesColLeft, 2, align: TextAlign.end),
                  const SizedBox(width: AppSpacing.lg),
                  col(l10n.purchasesColStatus, 2),
                  col(l10n.purchasesColAction, 2),
                ],
              ),
            ),
            if (achats.isEmpty)
              Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l10n.notifNoneInFilter, style: AppTypography.secondary)),
            for (final (i, c) in achats.indexed) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.line),
              _LigneTableau(commande: c, retard: c.statut == StatutCommande.enCours ? c.retard(maintenant) : 0),
            ],
          ],
        ),
      ),
    );
  }
}

class _LigneTableau extends StatelessWidget {
  const _LigneTableau({required this.commande, required this.retard});

  final Commande commande;
  final int retard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = commande;
    final suivi = c.statut != StatutCommande.enAttente && c.statut != StatutCommande.refusee;
    final payable = c.statut == StatutCommande.enCours && c.payable > 0;
    final montantAPayer = retard > 0 ? retard : (c.prochaineEcheance?.reste ?? c.payable);
    final chiffres = AppTypography.body.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    return InkWell(
      onTap: () => context.push(AppRouter.achatPath(c.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  VisuelProduit(graine: c.produitId, categorie: CategorieBoutique.autre, taille: 36),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.nomProduit, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong),
                        if (retard > 0)
                          Text(
                            l10n.purchaseLate(formatAmount(retard)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.micro.copyWith(color: AppColors.danger, fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(flex: 3, child: Text(c.nomBoutique, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.body)),
            Expanded(
              flex: 3,
              child: Text(
                suivi ? '${formatNumber(c.paye)} / ${formatNumber(c.du)}' : '—',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: chiffres,
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                suivi ? formatNumber(c.reste) : '—',
                textAlign: TextAlign.end,
                maxLines: 1,
                style: chiffres.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: StatutCommandePill(statut: c.statut))),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: payable
                    ? FilledButton(
                        onPressed: () => context.push(AppRouter.payerAchatPath(c.id)),
                        style: FilledButton.styleFrom(
                          backgroundColor: retard > 0 ? AppColors.danger : AppColors.ink,
                          foregroundColor: AppColors.surface,
                          minimumSize: const Size(0, 36),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                        ),
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.purchasesPayAmount(formatNumber(montantAPayer)))),
                      )
                    : TextButton(
                        onPressed: () => context.push(AppRouter.achatPath(c.id)),
                        child: Text(l10n.purchasesView, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
