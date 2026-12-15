import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Un achat à crédit, côté client. Une question : « où en suis-je, et que
/// dois-je faire maintenant ? » — le reste à payer et l'avancement en tête,
/// l'action du moment, puis les échéances, les paiements et la boutique.
///
/// Mobile : « Payer X » reste collé en bas d'écran. Bureau : le plan en
/// tableau à gauche, l'action du moment (payer, signaler…) à droite.
class AchatPage extends ConsumerWidget {
  const AchatPage({required this.commandeId, super.key});

  final String commandeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    final achatAsync = ref.watch(achatProvider(commandeId));

    PageCarnet simple(Widget enfant) => PageCarnet(
          titre: l10n.purchaseTitle,
          retour: l10n.purchasesTitle,
          retourVers: AppRouter.achatsPath,
          enfants: [enfant],
        );
    if (achatAsync.hasError) {
      return simple(ErrorView(message: messageErreurAuth(achatAsync.error!), onRetry: () => ref.invalidate(mesAchatsProvider)));
    }
    if (!achatAsync.hasValue) return simple(const LoadingView());
    final achat = achatAsync.value;
    if (achat == null) return simple(ErrorView(message: l10n.purchaseNotFound));

    final retard = achat.statut == StatutCommande.enCours ? achat.retard(DateTime.now()) : 0;
    final cible = retard > 0 ? retard : (achat.prochaineEcheance?.reste ?? achat.payable);
    final montantAPayer = min(achat.payable, cible);
    final VoidCallback? payer = achat.statut == StatutCommande.enCours && montantAPayer > 0
        ? () => context.push(AppRouter.payerAchatPath(achat.id))
        : null;

    // « Ma demande » : tant que la boutique n'a pas accepté, les étapes.
    final demande = achat.origine == OrigineCommande.client &&
        (achat.statut == StatutCommande.enAttente || achat.statut == StatutCommande.refusee);
    final sections = <Widget>[
      if (demande) _EtapesDemande(achat: achat),
      if (achat.reechelonnementPropose case final proposition?) ...[
        const SizedBox(height: AppSpacing.md),
        CarteReechelonnement(
          proposition: proposition,
          reste: achat.reste,
          onRepondre: (accepter) => lancerAction(
            context,
            ref,
            (depot) => depot.repondreReechelonnement(proposition.id, accepter: accepter),
            succes: accepter ? l10n.rescheduleAccepted : l10n.rescheduleRefused,
          ),
        ),
      ],
      if (achat.plan.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.md),
        if (bureau) _TableauPlan(achat: achat) else _Echeances(achat: achat),
      ],
      if (achat.penalites.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: l10n.feesSection),
        AppCard(
          child: Column(
            children: [
              for (final (i, penalite) in achat.penalites.indexed) ...[
                if (i > 0) const Divider(height: 1),
                LignePenalite(
                  penalite: penalite,
                  actions: penalite.statut == StatutPenalite.due && penalite.reponse == null
                      ? Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            icon: const Icon(Icons.gavel_rounded, size: 18),
                            label: Text(l10n.feeContest, maxLines: 1, overflow: TextOverflow.ellipsis),
                            onPressed: () => _contester(context, ref, penalite),
                          ),
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
      if (achat.paiements.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: l10n.purchasePaymentsSection(achat.paiements.length)),
        AppCard(
          child: Column(
            children: [
              for (final (i, paiement) in achat.paiements.indexed) ...[
                if (i > 0) const Divider(height: 1),
                LignePaiement(
                  paiement: paiement,
                  onRecu: paiement.statut.acquis
                      ? () => partagerDocument(
                            context,
                            () => DocumentsPdf.recu(achat, paiement),
                            'recu-${paiement.numeroRecu}.pdf',
                          )
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
      if (achat.conditionsAccepteesLe != null) ...[
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(title: l10n.planTermsTitle),
        AppCard(child: CarteConditions(conditions: achat.conditions, accepteesLe: achat.conditionsAccepteesLe)),
      ],
    ];

    final pied = <Widget>[
      if (achat.paye > 0) ...[
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.docAttestationButton,
          icon: Icons.picture_as_pdf_outlined,
          variant: AppButtonVariant.secondary,
          onPressed: () => partagerDocument(
            context,
            () => DocumentsPdf.attestation(achat),
            'attestation-${achat.nomProduit.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')}.pdf',
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      AppCard(
        child: LigneContact(titre: l10n.purchaseShopContact, nom: achat.nomBoutique, telephone: achat.telephoneBoutique),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(l10n.purchaseRequestedOn(formatDate(achat.creeLe)), style: AppTypography.micro, textAlign: TextAlign.center),
    ];

    if (bureau) {
      return PageCarnet(
        titre: achat.nomProduit,
        surtitre: demande ? '${l10n.purchasesTitle} / ${l10n.requestTitle}' : l10n.purchasesTitle,
        retourVers: AppRouter.achatsPath,
        enfants: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_Resume(achat: achat, retard: retard), ...sections],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [_ActionDuMoment(achat: achat, montantAPayer: montantAPayer), ...pied],
                ),
              ),
            ],
          ),
        ],
      );
    }

    return PageCarnet(
      titre: achat.nomProduit,
      retour: l10n.purchasesTitle,
      retourVers: AppRouter.achatsPath,
      basDePage: payer == null
          ? null
          : BoutonCarnet(
              libelle: l10n.purchasesPayAmount(formatAmount(montantAPayer)),
              icone: Icons.arrow_forward_rounded,
              couleur: retard > 0 ? AppColors.danger : AppColors.accent,
              onPressed: payer,
            ),
      enfants: [
        _Resume(achat: achat, retard: retard),
        const SizedBox(height: AppSpacing.md),
        // Le bouton « Payer » est déjà collé en bas d'écran.
        _ActionDuMoment(achat: achat, montantAPayer: montantAPayer, avecPaiement: false),
        ...sections,
        ...pied,
      ],
    );
  }
}

Future<void> _contester(BuildContext context, WidgetRef ref, PenaliteCommande penalite) async {
  final l10n = context.l10n;
  final motif = await demanderMotif(
    context,
    titre: l10n.feeContestTitle,
    indication: l10n.feeContestHint,
    confirmer: l10n.feeContest,
  );
  if (motif == null || !context.mounted) return;
  await lancerAction(context, ref, (depot) => depot.contesterPenalite(penalite.id, motif), succes: l10n.feeContested);
}

/// Où en est l'achat : anneau des échéances payées et reste à payer
/// (mobile) ; produit, statut et trois chiffres (bureau).
class _Resume extends StatelessWidget {
  const _Resume({required this.achat, required this.retard});

  final Commande achat;
  final int retard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    final suivi = achat.statut != StatutCommande.enAttente && achat.statut != StatutCommande.refusee;
    final payees = achat.plan.where((e) => e.payee).length;
    final planTexte = achat.periodicite.plan(l10n, achat.echeances, formatAmount(achat.montantEcheance));

    final pastilles = Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: [
        StatutCommandePill(statut: achat.statut),
        if (retard > 0) AppPill(label: l10n.purchasesLateTag, tone: AppTone.danger),
      ],
    );

    final details = [
      if (achat.enSequestre > 0)
        _Detail(icone: Icons.verified_user_outlined, texte: l10n.purchaseHeldInEscrow(formatAmount(achat.enSequestre))),
      if (achat.enVerification > 0)
        _Detail(icone: Icons.hourglass_top_rounded, texte: l10n.purchaseBeingChecked(formatAmount(achat.enVerification))),
      if (achat.enCoursFournisseur > 0)
        _Detail(icone: Icons.phonelink_ring_outlined, texte: l10n.purchaseProviderPending(formatAmount(achat.enCoursFournisseur))),
      if (achat.penalitesDues > 0)
        _Detail(icone: Icons.timer_off_outlined, texte: l10n.purchaseFeesIncluded(formatAmount(achat.penalitesDues))),
    ];

    final grand = AppTypography.amountXl.copyWith(fontSize: bureau ? 30 : 34, fontWeight: FontWeight.w800, letterSpacing: -1);

    if (bureau) {
      Widget chiffre(String libelle, int montant, {Color? couleur}) => Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(libelle, style: AppTypography.secondary),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(formatNumber(montant), style: grand.copyWith(color: couleur)),
                ),
              ],
            ),
          );
      return _Carte(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VisuelProduit(graine: achat.produitId, categorie: CategorieBoutique.autre, taille: 64),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(achat.nomProduit, style: AppTypography.sectionTitle),
                      Text('${achat.nomBoutique} · $planTexte', style: AppTypography.secondary),
                      const SizedBox(height: AppSpacing.xs),
                      pastilles,
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                chiffre(l10n.purchaseTotalPrice, achat.du),
                chiffre(l10n.purchasesPaidTotal, achat.paye, couleur: AppColors.success),
                chiffre(l10n.purchasesColLeft, achat.reste),
              ],
            ),
            if (suivi) ...[const SizedBox(height: AppSpacing.md), ProgressionAchat.de(achat)],
            if (details.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.xxs, children: details),
            ],
          ],
        ),
      );
    }

    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  achat.nomBoutique,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.secondary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              pastilles,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (suivi && achat.plan.isNotEmpty)
            Row(
              children: [
                _Anneau(faites: payees, total: achat.plan.length, couleur: retard > 0 ? AppColors.danger : AppColors.success),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.purchasesLeftToPay, style: AppTypography.secondary),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(formatAmount(achat.reste), style: grand),
                      ),
                      Text(
                        l10n.purchasePaidOfShort(formatNumber(achat.paye), formatNumber(achat.du)),
                        style: AppTypography.secondary,
                      ),
                    ],
                  ),
                ),
              ],
            )
          else ...[
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(formatAmount(achat.total), style: grand),
            ),
            Text(planTexte, style: AppTypography.secondary.copyWith(color: AppColors.indigo)),
          ],
          if (details.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.xxs, children: details),
          ],
        ],
      ),
    );
  }
}

enum _EtatEtape { faite, courante, echec, aVenir }

/// « Ma demande » : de l'envoi à la remise du produit, où en est-on. Une
/// demande refusée s'arrête à la décision.
class _EtapesDemande extends StatelessWidget {
  const _EtapesDemande({required this.achat});

  final Commande achat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final refusee = achat.statut == StatutCommande.refusee;
    final etapes = <(String, String?, _EtatEtape)>[
      (l10n.requestStepSent, formatDate(achat.creeLe), _EtatEtape.faite),
      (l10n.requestStepReview, refusee ? null : l10n.requestStepReviewing, refusee ? _EtatEtape.faite : _EtatEtape.courante),
      if (refusee)
        (l10n.requestStepRefused, achat.decideeLe == null ? null : formatDate(achat.decideeLe!), _EtatEtape.echec)
      else ...[
        (l10n.requestStepDecision, null, _EtatEtape.aVenir),
        (achat.conditions.acompte > 0 ? l10n.requestStepDepositPaid : l10n.requestStepFirstPayment, null, _EtatEtape.aVenir),
        (l10n.requestStepInstallments, null, _EtatEtape.aVenir),
        (l10n.requestStepHandover, null, _EtatEtape.aVenir),
      ],
    ];
    return ListeGroupee(
      titre: l10n.requestStepsTitle,
      retrait: 60,
      enfants: [
        for (final (i, (titre, sousTitre, etat)) in etapes.indexed)
          LigneCarnet(
            tete: _PuceEtape(numero: i + 1, etat: etat),
            titre: titre,
            sousTitre: sousTitre,
            titreAttenue: etat == _EtatEtape.aVenir,
          ),
      ],
    );
  }
}

class _PuceEtape extends StatelessWidget {
  const _PuceEtape({required this.numero, required this.etat});

  final int numero;
  final _EtatEtape etat;

  @override
  Widget build(BuildContext context) {
    final (fond, encre) = switch (etat) {
      _EtatEtape.faite => (AppColors.success, AppColors.surface),
      _EtatEtape.courante => (AppColors.accent, AppColors.ink),
      _EtatEtape.echec => (AppColors.danger, AppColors.surface),
      _EtatEtape.aVenir => (Colors.transparent, AppColors.slate),
    };
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fond,
        shape: BoxShape.circle,
        border: etat == _EtatEtape.aVenir ? Border.all(color: AppColors.line, width: 1.5) : null,
      ),
      child: switch (etat) {
        _EtatEtape.faite => Icon(Icons.check_rounded, size: 18, color: encre),
        _EtatEtape.echec => Icon(Icons.close_rounded, size: 18, color: encre),
        _ => Text('$numero', style: AppTypography.label.copyWith(color: encre, fontWeight: FontWeight.w700)),
      },
    );
  }
}

class _Carte extends StatelessWidget {
  const _Carte({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final style = context.styleAppli;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(switch (style) {
          StyleAppli.android => 16.0,
          StyleAppli.ios => 20.0,
          StyleAppli.bureau => AppSpacing.cardRadius,
        }),
        border: style == StyleAppli.bureau ? Border.all(color: AppColors.line) : null,
      ),
      child: child,
    );
  }
}

/// « 2/6 » au centre d'un anneau : les échéances payées d'un coup d'œil.
class _Anneau extends StatelessWidget {
  const _Anneau({required this.faites, required this.total, required this.couleur});

  final int faites;
  final int total;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 76,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: total == 0 ? 0 : faites / total,
            strokeWidth: 7,
            strokeCap: StrokeCap.round,
            backgroundColor: AppColors.line,
            color: couleur,
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text('$faites/$total', style: AppTypography.bodyStrong.copyWith(fontSize: 18)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// État d'une échéance : payée, en retard (jours), partielle, à venir.
(String, AppTone) _etatEcheance(AppLocalizations l10n, Echeance e) {
  if (e.payee) return (l10n.purchaseStatusPaid, AppTone.success);
  final jours = DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(e.date)).inDays;
  if (jours > 0) return (l10n.purchaseStatusLateDays(jours), AppTone.danger);
  if (e.couvert > 0) return (l10n.purchaseStatusPartial, AppTone.warning);
  return (l10n.purchaseStatusUpcoming, AppTone.neutral);
}

/// Mobile : les échéances jusqu'à la prochaine à payer (+1), le reste
/// replié derrière « + n autres échéances ».
class _Echeances extends StatefulWidget {
  const _Echeances({required this.achat});

  final Commande achat;

  @override
  State<_Echeances> createState() => _EcheancesState();
}

class _EcheancesState extends State<_Echeances> {
  bool _tout = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = widget.achat.plan;
    final decalage = plan.isNotEmpty && plan.first.acompte ? 1 : 0;
    final premiere = plan.indexWhere((e) => !e.payee);
    final limite = premiere < 0 ? plan.length : min(plan.length, premiere + 2);
    final visibles = _tout ? plan : plan.take(limite).toList();
    final caches = plan.length - visibles.length;

    return ListeGroupee(
      titre: l10n.purchaseInstallmentsTitle(widget.achat.echeances, formatNumber(widget.achat.montantEcheance)),
      retrait: context.styleAppli == StyleAppli.android ? 0 : 72,
      enfants: [
        for (final e in visibles)
          () {
            final (libelle, ton) = _etatEcheance(l10n, e);
            final retard = ton == AppTone.danger;
            return LigneCarnet(
              tete: Rond(
                texte: e.payee ? '✓' : (e.acompte ? '0' : '${e.numero - decalage}'),
                couleur: e.payee ? AppColors.success : (retard ? AppColors.danger : AppColors.indigo),
                plein: e.payee,
                taille: 40,
              ),
              titre: formatAmount(e.montant),
              sousTitre: [
                if (e.acompte) l10n.planTermsDeposit,
                formatDate(e.date),
                if (!e.payee && e.couvert > 0) l10n.purchaseInstallmentPartial(formatAmount(e.couvert)),
              ].join(' · '),
              fin: AppPill(label: libelle, tone: ton),
              chevron: false,
            );
          }(),
        if (caches > 0)
          LigneCarnet(
            titre: l10n.purchaseMoreInstallments(caches),
            couleurTitre: AppColors.indigo,
            chevron: false,
            onTap: () => setState(() => _tout = true),
          ),
      ],
    );
  }
}

/// Bureau : le plan complet en tableau, total en pied.
class _TableauPlan extends StatelessWidget {
  const _TableauPlan({required this.achat});

  final Commande achat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = achat.plan;
    final decalage = plan.isNotEmpty && plan.first.acompte ? 1 : 0;
    final entete = AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700);
    final chiffres = AppTypography.body.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    Widget col(String t, int flex, {TextAlign align = TextAlign.start}) =>
        Expanded(flex: flex, child: Text(t.toUpperCase(), textAlign: align, maxLines: 1, style: entete));
    Widget ligne(List<Widget> cellules, {Color? fond}) => Container(
          color: fond,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
          child: Row(children: cellules),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.sm),
          child: Text(l10n.purchasePlanSection, style: AppTypography.sectionTitle),
        ),
        DecoratedBox(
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
                ligne(
                  [
                    col(l10n.purchaseColNumber, 1),
                    col(l10n.purchaseColDue, 3),
                    col(l10n.purchaseColAmount, 2, align: TextAlign.end),
                    const SizedBox(width: AppSpacing.lg),
                    col(l10n.purchasesColStatus, 2),
                  ],
                  fond: AppColors.field,
                ),
                for (final e in plan) ...[
                  const Divider(height: 1, color: AppColors.line),
                  () {
                    final (libelle, ton) = _etatEcheance(l10n, e);
                    final jours = DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(e.date)).inDays;
                    return ligne(
                      [
                        Expanded(flex: 1, child: Text(e.acompte ? '—' : '${e.numero - decalage}', style: AppTypography.bodyStrong)),
                        Expanded(
                          flex: 3,
                          child: Text(
                            e.acompte
                                ? '${l10n.planTermsDeposit} · ${formatDate(e.date)}'
                                : ton == AppTone.danger
                                    ? l10n.purchaseLateSince(jours)
                                    : formatDate(e.date),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.body.copyWith(color: ton == AppTone.danger ? AppColors.danger : null),
                          ),
                        ),
                        Expanded(flex: 2, child: Text(formatNumber(e.montant), textAlign: TextAlign.end, style: chiffres)),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: AppPill(label: libelle, tone: ton))),
                      ],
                      fond: ton == AppTone.danger ? AppColors.danger.withValues(alpha: 0.04) : null,
                    );
                  }(),
                ],
                const Divider(height: 1, color: AppColors.line),
                ligne([
                  Expanded(flex: 4, child: Text(l10n.purchaseTotalRow, style: AppTypography.bodyStrong)),
                  Expanded(
                    flex: 2,
                    child: Text(
                      formatNumber(plan.fold(0, (t, e) => t + e.montant)),
                      textAlign: TextAlign.end,
                      style: chiffres.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  const Spacer(flex: 2),
                ]),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icone, required this.texte});

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: AppColors.slate),
        const SizedBox(width: 4),
        Flexible(child: Text(texte, style: AppTypography.micro)),
      ],
    );
  }
}

/// L'état de l'achat expliqué en une phrase, et ce qu'on peut faire.
class _ActionDuMoment extends ConsumerWidget {
  const _ActionDuMoment({required this.achat, required this.montantAPayer, this.avecPaiement = true});

  final Commande achat;
  final int montantAPayer;

  /// Faux sur mobile : « Payer » y est déjà collé en bas d'écran.
  final bool avecPaiement;

  Future<void> _retirer(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.purchaseWithdrawTitle,
      message: l10n.purchaseWithdrawMessage,
      libelleConfirmation: l10n.purchaseWithdraw,
      destructif: true,
    );
    if (!ok || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.annulerDemande(achat.id), succes: l10n.purchaseWithdrawn);
  }

  Future<void> _confirmerReception(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.purchaseConfirmReceptionTitle,
      message: l10n.purchaseConfirmReceptionMessage(achat.nomBoutique),
      libelleConfirmation: l10n.purchaseConfirmReception,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(
      context,
      ref,
      (depot) => depot.confirmerReception(achat.id),
      succes: l10n.purchaseReceptionConfirmed,
    );
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _signalerProbleme(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final motif = await demanderMotif(
      context,
      titre: l10n.purchaseReportTitle,
      indication: l10n.purchaseReportHint,
      confirmer: l10n.purchaseReport,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerAction(context, ref, (depot) => depot.signalerProbleme(achat.id, motif), succes: l10n.purchaseReported);
  }

  Future<void> _accepterVente(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final jeton = achat.jetonLien;
    if (jeton == null) return;
    final ok = await confirmer(
      context,
      titre: l10n.saleAcceptTitle,
      message: l10n.saleAcceptMessage(achat.nomBoutique),
      libelleConfirmation: l10n.saleAccept,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(context, ref, (depot) => depot.accepterLien(jeton), succes: l10n.saleAccepted);
    if (fait) HapticFeedback.mediumImpact();
  }

  Future<void> _abandonner(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final apercu = achat.repartitionAbandon;
    final motif = await demanderMotif(
      context,
      titre: l10n.abandonTitle,
      message: texteRepartition(l10n, apercu, client: true),
      indication: l10n.abandonHint,
      confirmer: l10n.abandonConfirm,
      destructif: true,
    );
    if (motif == null || !context.mounted) return;
    await lancerActionValeur(context, ref, (depot) => depot.abandonner(achat.id, motif), succes: l10n.abandonDone);
  }

  Future<void> _leverProbleme(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    await lancerAction(context, ref, (depot) => depot.leverProbleme(achat.id), succes: l10n.purchaseProblemResolved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    final signaler = AppButton(
      label: l10n.purchaseReport,
      icon: Icons.flag_outlined,
      variant: AppButtonVariant.tertiary,
      onPressed: occupe ? null : () => _signalerProbleme(context, ref),
    );

    return switch (achat.statut) {
      StatutCommande.enAttente when achat.origine == OrigineCommande.boutique => _Encart(
          icone: Icons.storefront_outlined,
          couleur: AppColors.indigo,
          titre: l10n.saleProposedTitle(achat.nomBoutique),
          texte: l10n.saleProposedMessage,
          enfant: CarteConditions(conditions: achat.conditions),
          actions: [
            AppButton(
              label: l10n.saleAccept,
              icon: Icons.check_rounded,
              busy: occupe,
              onPressed: occupe || achat.jetonLien == null ? null : () => _accepterVente(context, ref),
            ),
            AppButton(
              label: l10n.saleDecline,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _retirer(context, ref),
            ),
          ],
        ),
      StatutCommande.enAttente => _Encart(
          icone: Icons.hourglass_top_rounded,
          couleur: AppColors.warning,
          titre: l10n.purchasePendingTitle,
          texte: l10n.purchasePendingMessage(achat.nomBoutique),
          actions: [
            AppButton(
              label: l10n.purchaseWithdraw,
              variant: AppButtonVariant.destructive,
              onPressed: occupe ? null : () => _retirer(context, ref),
            ),
          ],
        ),
      StatutCommande.refusee => _Encart(
          icone: Icons.block_rounded,
          couleur: AppColors.danger,
          titre: l10n.purchaseRejectedTitle,
          texte: achat.motif ?? l10n.purchaseRejectedNoReason,
          actions: [
            AppButton(
              label: l10n.purchasesExplore,
              variant: AppButtonVariant.secondary,
              onPressed: () => context.go(AppRouter.marchePath),
            ),
          ],
        ),
      StatutCommande.annulee => _Encart(
          icone: Icons.do_not_disturb_on_outlined,
          couleur: AppColors.slate,
          titre: achat.abandonneePar == null ? l10n.purchaseCancelledTitle : l10n.abandonedTitle,
          texte: [
            if (achat.motif != null) achat.motif!,
            if (achat.abandonneePar != null)
              texteRepartition(
                l10n,
                RepartitionAbandon(
                  retenue: achat.retenue,
                  rembourse: achat.paiements.fold(0, (t, p) => t + p.montantRembourse),
                  remboursementDu: achat.remboursementDu,
                  avoir: achat.avoir,
                ),
                client: true,
                passe: true,
              )
            else if (achat.paiements.any((p) => p.statut == StatutPaiementCommande.rembourse))
              l10n.purchaseRefunded,
          ].join('\n').ifEmpty(l10n.purchaseCancelledMessage),
        ),
      StatutCommande.enCours => _Encart(
          icone: Icons.payments_outlined,
          couleur: AppColors.indigo,
          titre: _titreEnCours(l10n),
          texte: l10n.purchaseActiveMessage,
          actions: [
            if (avecPaiement)
              AppButton(
                label: montantAPayer > 0 ? l10n.purchasesPayAmount(formatAmount(montantAPayer)) : l10n.purchasePay,
                icon: Icons.arrow_forward_rounded,
                iconEnFin: true,
                onPressed: achat.payable > 0 ? () => context.push(AppRouter.payerAchatPath(achat.id)) : null,
              ),
            if (achat.payable == 0)
              Text(
                achat.enCoursFournisseur > 0 ? l10n.purchaseProviderPendingHint : l10n.purchaseAllDeclared,
                style: AppTypography.micro,
                textAlign: TextAlign.center,
              ),
            signaler,
            AppButton(
              label: l10n.abandonButton,
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.tertiary,
              onPressed: occupe ? null : () => _abandonner(context, ref),
            ),
          ],
        ),
      StatutCommande.soldee => _Encart(
          icone: Icons.inventory_2_outlined,
          couleur: AppColors.success,
          titre: l10n.purchasePaidTitle,
          texte: achat.remiseSignaleeLe == null
              ? l10n.purchasePaidWaitingHandover(achat.nomBoutique)
              : l10n.purchaseHandedOver(
                  formatDate(achat.remiseSignaleeLe!),
                  formatDate(achat.remiseSignaleeLe!.add(const Duration(days: 7))),
                ),
          actions: [
            if (achat.cheminPhotoRemise case final photo?)
              AppButton(
                label: l10n.handoverViewPhoto,
                icon: Icons.photo_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: () => montrerPreuve(context, photo),
              ),
            AppButton(
              label: l10n.purchaseConfirmReception,
              icon: Icons.check_rounded,
              busy: occupe,
              onPressed: occupe ? null : () => _confirmerReception(context, ref),
            ),
            signaler,
          ],
        ),
      StatutCommande.livree => _Encart(
          icone: Icons.verified_rounded,
          couleur: AppColors.success,
          titre: l10n.purchaseDeliveredTitle,
          texte: l10n.purchaseDeliveredMessage(achat.cloturee == null ? '' : formatDate(achat.cloturee!)),
        ),
      StatutCommande.litige => _Encart(
          icone: Icons.report_gmailerrorred_rounded,
          couleur: AppColors.danger,
          titre: l10n.purchaseDisputeTitle,
          texte: [
            if (achat.motif != null) achat.motif!,
            if (achat.reponseProbleme != null) l10n.disputeShopAnswer(achat.reponseProbleme!) else l10n.purchaseDisputeMessage,
          ].join('\n'),
          actions: [
            AppButton(
              label: l10n.purchaseResolveProblem,
              variant: AppButtonVariant.secondary,
              onPressed: occupe ? null : () => _leverProbleme(context, ref),
            ),
          ],
        ),
    };
  }

  String _titreEnCours(AppLocalizations l10n) {
    final retard = achat.retard(DateTime.now());
    if (retard > 0) return l10n.purchaseLate(formatAmount(retard));
    final prochaine = achat.prochaineEcheance;
    if (prochaine == null) return l10n.orderStatusActive;
    return l10n.purchaseNextInstallment(
      formatAmount(prochaine.montant - prochaine.couvert),
      formatEcheanceRelative(prochaine.date),
    );
  }
}

class _Encart extends StatelessWidget {
  const _Encart({
    required this.icone,
    required this.couleur,
    required this.titre,
    required this.texte,
    this.actions = const [],
    this.enfant,
  });

  final IconData icone;
  final Color couleur;
  final String titre;
  final String texte;
  final List<Widget> actions;
  final Widget? enfant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: couleur.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: couleur),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titre, style: AppTypography.bodyStrong),
                    const SizedBox(height: 2),
                    Text(texte, style: AppTypography.secondary),
                  ],
                ),
              ),
            ],
          ),
          if (enfant != null) ...[
            const SizedBox(height: AppSpacing.sm),
            enfant!,
          ],
          for (final action in actions) ...[
            const SizedBox(height: AppSpacing.sm),
            action,
          ],
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String remplacement) => isEmpty ? remplacement : this;
}
