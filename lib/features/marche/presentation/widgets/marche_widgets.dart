import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../core/documents/documents_pdf.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/partage.dart';
import '../../../../data/repositories/marche_repository.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/categorie_grid.dart' show CategorieBoutiqueIcone;
import '../../application/marche_providers.dart';
import '../../../../shared/widgets/chargeur_tontine.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';

/// Visuel d'un produit ou d'une boutique sans photo : une tuile teintée
/// propre à son nom (toujours la même) et l'icône de sa catégorie.
class VisuelProduit extends StatelessWidget {
  const VisuelProduit({required this.graine, required this.categorie, this.taille = 56, this.largeur, this.rayon, super.key});

  final String graine;
  final CategorieBoutique categorie;
  final double taille;

  /// Bandeau plus large que haut (vignette d'une carte) : l'icône garde la
  /// mesure de la hauteur, sans grossir avec la largeur.
  final double? largeur;
  final double? rayon;

  /// (fond, encre) : des teintes du thème, jamais une couleur de statut.
  static const _teintes = [
    (AppColors.sand, AppColors.ink),
    (AppColors.accentSoft, AppColors.warningInk),
    (AppColors.indigoSoft, AppColors.indigo),
    (AppColors.field, AppColors.slate),
  ];

  @override
  Widget build(BuildContext context) {
    final (fond, encre) = _teintes[graine.codeUnits.fold(0, (a, b) => a + b) % _teintes.length];
    return Container(
      width: largeur ?? taille,
      height: taille,
      decoration: BoxDecoration(
        color: fond,
        borderRadius: BorderRadius.circular(rayon ?? AppSpacing.controlRadius),
        border: fond == AppColors.field ? Border.all(color: AppColors.line) : null,
      ),
      child: Icon(categorie.icone, color: encre, size: largeur == null ? taille * 0.46 : taille * 0.34),
    );
  }
}

class StatutCommandePill extends StatelessWidget {
  const StatutCommandePill({required this.statut, super.key});

  final StatutCommande statut;

  @override
  Widget build(BuildContext context) => AppPill(
        label: statut.label(context.l10n),
        tone: switch (statut) {
          StatutCommande.enAttente => AppTone.warning,
          StatutCommande.enCours => AppTone.info,
          StatutCommande.soldee || StatutCommande.livree => AppTone.success,
          StatutCommande.litige || StatutCommande.refusee => AppTone.danger,
          StatutCommande.annulee => AppTone.neutral,
        },
      );
}

class StatutPaiementPill extends StatelessWidget {
  const StatutPaiementPill({required this.statut, super.key});

  final StatutPaiementCommande statut;

  @override
  Widget build(BuildContext context) => AppPill(
        label: statut.label(context.l10n),
        tone: switch (statut) {
          StatutPaiementCommande.enAttente => AppTone.warning,
          StatutPaiementCommande.sequestre => AppTone.info,
          StatutPaiementCommande.confirme || StatutPaiementCommande.verse => AppTone.success,
          StatutPaiementCommande.conteste => AppTone.danger,
          StatutPaiementCommande.rembourse => AppTone.neutral,
        },
      );
}

/// Montant payé sur le total, barre de progression et reste.
class ProgressionAchat extends StatelessWidget {
  const ProgressionAchat({required this.paye, required this.du, this.litige = false, super.key});

  ProgressionAchat.de(Commande commande, {Key? key})
      : this(paye: commande.paye, du: commande.du, litige: commande.statut == StatutCommande.litige, key: key);

  final int paye;

  /// Prix + pénalités dues.
  final int du;
  final bool litige;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chiffres = AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppProgressBar(
          value: du == 0 ? 0 : (paye / du).clamp(0, 1),
          color: litige ? AppColors.danger : AppColors.success,
          height: 8,
        ),
        const SizedBox(height: AppSpacing.xs),
        // Wrap : avec de gros montants ou un texte agrandi, le reste passe
        // à la ligne au lieu de déborder.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          runSpacing: 2,
          children: [
            Text(l10n.purchasePaidOf(formatAmount(paye), formatAmount(du)), style: chiffres),
            if (du > paye) Text(l10n.purchaseRemaining(formatAmount(du - paye)), style: chiffres),
          ],
        ),
      ],
    );
  }
}

/// Le paiement protégé, expliqué en une phrase : la raison de préférer
/// payer dans l'application.
class BandeauSequestre extends StatelessWidget {
  const BandeauSequestre({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user_outlined, color: AppColors.success, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.escrowTitle, style: AppTypography.bodyStrong.copyWith(color: AppColors.success)),
                if (!compact) Text(l10n.escrowExplanation, style: AppTypography.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Une ligne d'historique de paiement.
class LignePaiement extends StatelessWidget {
  const LignePaiement({required this.paiement, this.actions, this.onRecu, super.key});

  final PaiementCommande paiement;

  /// Partage du reçu (paiement acquis, numéroté).
  final VoidCallback? onRecu;

  /// Boutons de la boutique pour un paiement à vérifier.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dansApp = paiement.mode == ModePaiement.application;
    final chemin = paiement.cheminPreuve;
    final couleur = dansApp ? AppColors.indigo : AppColors.slate;
    final numero = paiement.numeroRecu;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  switch (paiement.mode) {
                    ModePaiement.application => Icons.phone_iphone_rounded,
                    ModePaiement.horsApplication => Icons.receipt_long_outlined,
                    ModePaiement.especes => Icons.payments_outlined,
                  },
                  color: couleur,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatAmount(paiement.montant), style: AppTypography.amountInline),
                    Text(
                      [
                        paiement.mode.label(l10n),
                        formatDate(paiement.datePaiement),
                        if (numero != null) l10n.receiptNumber('$numero'),
                      ].join(' · '),
                      style: AppTypography.secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (onRecu case final onRecu? when numero != null) BoutonRecu(onPressed: onRecu),
              if (chemin != null)
                IconButton(
                  tooltip: l10n.purchaseViewProof,
                  icon: const Icon(Icons.image_outlined, color: AppColors.indigo),
                  onPressed: () => montrerPreuve(context, chemin),
                ),
              StatutPaiementPill(statut: paiement.statut),
            ],
          ),
          if (paiement.note != null)
            Padding(
              padding: const EdgeInsets.only(left: 36 + AppSpacing.sm, top: 4),
              child: Text(paiement.note!, style: AppTypography.secondary),
            ),
          if (paiement.motifContestation != null)
            Padding(
              padding: const EdgeInsets.only(left: 36 + AppSpacing.sm, top: 4),
              child: Text(paiement.motifContestation!, style: AppTypography.secondary.copyWith(color: AppColors.danger)),
            ),
          if (actions != null) Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: actions),
        ],
      ),
    );
  }
}

/// Plan de paiement : chaque échéance, réglée, en retard ou à venir.
class PlanPaiement extends StatelessWidget {
  const PlanPaiement({required this.plan, super.key});

  final List<Echeance> plan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    final prochaine = plan.where((e) => !e.payee).firstOrNull;
    final decalage = plan.isNotEmpty && plan.first.acompte ? 1 : 0;
    final chiffres = AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Column(
      children: [
        for (final echeance in plan)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                _PastilleEcheance(
                  payee: echeance.payee,
                  enRetard: !echeance.payee && echeance.date.isBefore(aujourdhui),
                  courante: echeance.numero == prochaine?.numero,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        echeance.acompte
                            ? l10n.planTermsDeposit
                            : l10n.purchaseInstallmentNumber(echeance.numero - decalage),
                        style: AppTypography.body,
                      ),
                      Text(formatDate(echeance.date), style: AppTypography.micro),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(formatAmount(echeance.montant), style: chiffres.copyWith(color: AppColors.ink)),
                    if (!echeance.payee && echeance.couvert > 0)
                      Text(l10n.purchaseInstallmentPartial(formatAmount(echeance.couvert)), style: AppTypography.micro),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PastilleEcheance extends StatelessWidget {
  const _PastilleEcheance({required this.payee, required this.enRetard, required this.courante});

  final bool payee;
  final bool enRetard;
  final bool courante;

  @override
  Widget build(BuildContext context) {
    final couleur = payee
        ? AppColors.success
        : enRetard
            ? AppColors.danger
            : courante
                ? AppColors.indigo
                : AppColors.line;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: payee ? couleur : couleur.withValues(alpha: 0.12),
        border: Border.all(color: couleur, width: 1.5),
      ),
      child: payee ? const Icon(Icons.check_rounded, size: 14, color: AppColors.surface) : null,
    );
  }
}

/// Photo d'un produit (bucket `product-photos`), ou son visuel tant qu'elle
/// charge ou s'il n'en a pas.
class PhotoProduit extends ConsumerWidget {
  const PhotoProduit({
    required this.chemin,
    required this.graine,
    required this.categorie,
    this.taille = 56,
    this.hauteur,
    this.rayon,
    super.key,
  });

  final String? chemin;
  final String graine;
  final CategorieBoutique categorie;

  /// Largeur (et hauteur, sauf [hauteur]) ; `double.infinity` pour une
  /// bannière.
  final double taille;
  final double? hauteur;
  final double? rayon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rond = BorderRadius.circular(rayon ?? AppSpacing.controlRadius);
    final h = hauteur ?? taille;
    Widget visuel() => taille.isFinite && h == taille
        ? VisuelProduit(graine: graine, categorie: categorie, taille: taille, rayon: rayon)
        : VisuelProduit(graine: graine, categorie: categorie, taille: h, largeur: taille, rayon: rayon);
    final c = chemin;
    if (c == null) return visuel();
    final photo = ref.watch(photoProduitProvider(c)).value;
    return AnimatedSwitcher(
      duration: AppMotion.fast,
      child: photo == null
          ? KeyedSubtree(key: const ValueKey('visuel'), child: visuel())
          : ClipRRect(
              key: ValueKey(c),
              borderRadius: rond,
              child: Image.memory(photo, width: taille, height: h, fit: BoxFit.cover, gaplessPlayback: true),
            ),
    );
  }
}

/// Conditions d'un plan : acompte, pénalité de retard, abandon. Montrées
/// avant l'accord du client, puis rappelées sur la commande.
class CarteConditions extends StatelessWidget {
  const CarteConditions({required this.conditions, this.accepteesLe, super.key});

  final ConditionsPlan conditions;
  final DateTime? accepteesLe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = conditions;
    Widget ligne(IconData icone, String titre, String texte) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, size: 20, color: AppColors.indigo),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titre, style: AppTypography.label),
                    Text(texte, style: AppTypography.secondary),
                  ],
                ),
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.acompte > 0) ligne(Icons.savings_outlined, l10n.planTermsDeposit, l10n.planTermsDepositText(formatAmount(c.acompte))),
        ligne(
          Icons.schedule_rounded,
          l10n.planTermsLateFee,
          c.penaliteRetard > 0
              ? l10n.planTermsLateFeeValue(formatAmount(c.penaliteRetard), c.joursGrace)
              : l10n.planTermsNoLateFee,
        ),
        ligne(Icons.undo_rounded, l10n.planTermsCancellation, c.politique.description(l10n, c.pourcentageFrais)),
        if (accepteesLe != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: [
                const Icon(Icons.verified_outlined, size: 16, color: AppColors.success),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    l10n.planTermsAcceptedOn(formatDate(accepteesLe!)),
                    style: AppTypography.micro.copyWith(color: AppColors.success),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Une pénalité de retard, son statut et la discussion qui l'accompagne.
class LignePenalite extends StatelessWidget {
  const LignePenalite({required this.penalite, this.actions, super.key});

  final PenaliteCommande penalite;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = penalite;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.timer_off_outlined, color: AppColors.warningInk, size: 20),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatAmount(p.montant),
                      style: AppTypography.amountInline.copyWith(
                        decoration: p.statut == StatutPenalite.annulee ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    Text(
                      '${l10n.feeInstallment(p.echeance)} · ${formatDate(p.creeLe)}',
                      style: AppTypography.secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              AppPill(
                label: p.statut.label(l10n),
                tone: switch (p.statut) {
                  StatutPenalite.due => AppTone.warning,
                  StatutPenalite.contestee => AppTone.danger,
                  StatutPenalite.annulee => AppTone.neutral,
                },
              ),
            ],
          ),
          if (p.motifContestation != null)
            Padding(
              padding: const EdgeInsets.only(left: 36 + AppSpacing.sm, top: 4),
              child: Text(l10n.feeClientReason(p.motifContestation!), style: AppTypography.secondary),
            ),
          if (p.reponse != null)
            Padding(
              padding: const EdgeInsets.only(left: 36 + AppSpacing.sm, top: 2),
              child: Text(l10n.feeShopAnswer(p.reponse!), style: AppTypography.secondary.copyWith(color: AppColors.ink)),
            ),
          if (actions != null) Padding(padding: const EdgeInsets.only(top: AppSpacing.xs), child: actions),
        ],
      ),
    );
  }
}

/// Nouveau plan proposé par la boutique pour le reste dû : le client
/// l'accepte ou le refuse.
class CarteReechelonnement extends ConsumerWidget {
  const CarteReechelonnement({required this.proposition, required this.reste, required this.onRepondre, super.key});

  final Reechelonnement proposition;
  final int reste;
  final Future<void> Function(bool accepter) onRepondre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    final p = proposition;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.indigoSoft,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.indigo.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.event_repeat_rounded, color: AppColors.indigo),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(l10n.rescheduleProposedTitle, style: AppTypography.bodyStrong)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.rescheduleProposedText(
              formatAmount(reste),
              p.periodicite.plan(l10n, p.echeances, formatAmount(montantEcheanceDe(reste, p.echeances))),
              formatDate(p.premiereEcheance),
            ),
            style: AppTypography.body,
          ),
          if (p.note != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text('« ${p.note} »', style: AppTypography.secondary),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.rescheduleRefuse,
                  variant: AppButtonVariant.secondary,
                  onPressed: occupe ? null : () => onRepondre(false),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: l10n.rescheduleAccept,
                  busy: occupe,
                  onPressed: occupe ? null : () => onRepondre(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Ce que devient l'argent payé en cas d'abandon, en phrases courtes.
/// [client] : formulé pour le client (sinon pour la boutique) ; [passe] :
/// l'abandon a eu lieu.
String texteRepartition(AppLocalizations l10n, RepartitionAbandon r, {required bool client, bool passe = false}) {
  final lignes = [
    if (r.rembourse > 0) client ? l10n.abandonRefundApp(formatAmount(r.rembourse)) : l10n.abandonShopRefundApp(formatAmount(r.rembourse)),
    if (r.retenue > 0 && r.avoir == 0) l10n.abandonFeeKept(formatAmount(r.retenue)),
    if (r.remboursementDu > 0)
      client ? l10n.abandonRefundByShop(formatAmount(r.remboursementDu)) : l10n.abandonShopMustRefund(formatAmount(r.remboursementDu)),
    if (r.avoir > 0) l10n.abandonCredit(formatAmount(r.avoir)),
  ];
  if (lignes.isEmpty) return passe ? '' : l10n.abandonNothingPaid;
  return [if (!passe) l10n.abandonPreviewIntro, ...lignes].join('\n');
}

/// Nom et numéro de l'autre partie, numéro copiable en un geste.
class LigneContact extends StatelessWidget {
  const LigneContact({required this.nom, required this.telephone, this.titre, super.key});

  /// Petit libellé au-dessus du nom (« Client ») ; omis sous un titre de section.
  final String? titre;
  final String nom;
  final String telephone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final numero = NumeroCameroun.lire(telephone);
    final affiche = numero?.affiche ?? telephone;
    return Row(
      children: [
        const Icon(Icons.person_outline_rounded, color: AppColors.slate),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (titre case final titre?) Text(titre, style: AppTypography.micro),
              Text(nom, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(affiche, style: AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.commonCopyNumber,
          icon: const Icon(Icons.copy_rounded, color: AppColors.indigo),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: affiche));
            HapticFeedback.selectionClick();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.commonNumberCopied)));
          },
        ),
      ],
    );
  }
}

/// Confirmer ou contester un paiement déclaré hors application.
class ExamenPaiement extends ConsumerWidget {
  const ExamenPaiement({required this.paiement, required this.occupe, super.key});

  final PaiementCommande paiement;
  final bool occupe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: occupe
                ? null
                : () async {
                    final motif = await demanderMotif(
                      context,
                      titre: l10n.shopPaymentContestTitle,
                      indication: l10n.shopPaymentContestHint,
                      confirmer: l10n.shopPaymentContest,
                      destructif: true,
                    );
                    if (motif == null || !context.mounted) return;
                    await lancerAction(
                      context,
                      ref,
                      (depot) => depot.examinerPaiement(paiement.id, confirmer: false, motif: motif),
                      succes: l10n.shopPaymentContested,
                    );
                  },
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, shape: const StadiumBorder()),
            child: Text(l10n.shopPaymentContest, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: FilledButton(
            onPressed: occupe
                ? null
                : () => lancerAction(
                      context,
                      ref,
                      (depot) => depot.examinerPaiement(paiement.id, confirmer: true),
                      succes: l10n.shopPaymentConfirmed(formatAmount(paiement.montant)),
                    ),
            style: FilledButton.styleFrom(backgroundColor: AppColors.success, shape: const StadiumBorder()),
            child: Text(l10n.shopPaymentConfirm, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

/// Pénalité contestée par le client : la lever, ou la maintenir en
/// expliquant pourquoi.
Future<void> montrerPreuve(BuildContext context, String chemin) {
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: Consumer(
        builder: (context, ref, _) => FutureBuilder<Uint8List>(
          future: ref.read(marcheRepositoryProvider).preuve(chemin),
          builder: (context, instantane) {
            if (instantane.hasError) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(messageErreurAuth(instantane.error!)),
              );
            }
            if (!instantane.hasData) {
              return const SizedBox(height: 240, child: ChargeurCentre());
            }
            return InteractiveViewer(
              child: Image.memory(
                instantane.data!,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const SizedBox(
                  height: 240,
                  child: Center(child: Icon(Icons.broken_image_outlined, color: AppColors.slate, size: 40)),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

/// Demande un motif (refus, contestation, problème, annulation). `null` si
/// la personne renonce.
Future<String?> demanderMotif(
  BuildContext context, {
  required String titre,
  required String indication,
  required String confirmer,
  bool destructif = false,
  String? message,
  bool facultatif = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogueMotif(
      titre: titre,
      indication: indication,
      confirmer: confirmer,
      destructif: destructif,
      message: message,
      facultatif: facultatif,
    ),
  );
}

/// Le champ vit avec la boîte de dialogue : son contrôleur n'est libéré
/// qu'une fois l'animation de fermeture terminée.
class _DialogueMotif extends StatefulWidget {
  const _DialogueMotif({
    required this.titre,
    required this.indication,
    required this.confirmer,
    required this.destructif,
    this.message,
    this.facultatif = false,
  });

  final String titre;
  final String indication;
  final String confirmer;
  final bool destructif;
  final String? message;

  /// Le texte peut rester vide (renvoie alors une chaîne vide).
  final bool facultatif;

  @override
  State<_DialogueMotif> createState() => _DialogueMotifState();
}

class _DialogueMotifState extends State<_DialogueMotif> {
  final _controleur = TextEditingController();
  var _erreur = false;

  @override
  void dispose() {
    _controleur.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titre),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.message != null) ...[
            Text(widget.message!, style: AppTypography.secondary.copyWith(color: AppColors.ink)),
            const SizedBox(height: AppSpacing.sm),
          ],
          TextField(
            controller: _controleur,
            autofocus: widget.message == null,
            maxLength: 280,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(
              hintText: widget.indication,
              errorText: _erreur ? context.l10n.reasonRequired : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonCancel, maxLines: 1, overflow: TextOverflow.ellipsis)),
        FilledButton(
          style: widget.destructif ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () {
            final texte = _controleur.text.trim();
            if (texte.isEmpty && !widget.facultatif) {
              setState(() => _erreur = true);
              return;
            }
            Navigator.of(context).pop(texte);
          },
          child: Text(widget.confirmer, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

/// Lance une action du marché : message de succès, ou l'erreur traduite.
/// Renvoie `true` si l'action a abouti.
Future<bool> lancerAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(MarcheRepository depot) action, {
  String? succes,
}) async {
  final messager = ScaffoldMessenger.of(context);
  try {
    await ref.read(actionMarcheProvider.notifier).executer(action);
    if (succes != null) messager.showSnackBar(SnackBar(content: Text(succes)));
    return true;
  } catch (erreur) {
    messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    return false;
  }
}

/// Comme [lancerAction], pour une action qui renvoie une valeur ; `null` en
/// cas d'échec (l'erreur traduite est affichée).
Future<T?> lancerActionValeur<T>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function(MarcheRepository depot) action, {
  String? succes,
}) async {
  final messager = ScaffoldMessenger.of(context);
  try {
    final resultat = await ref.read(actionMarcheProvider.notifier).executer(action);
    if (succes != null) messager.showSnackBar(SnackBar(content: Text(succes)));
    return resultat;
  } catch (erreur) {
    messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    return null;
  }
}

/// Crée puis partage un document PDF ; l'erreur s'affiche si la création
/// échoue.
Future<void> partagerDocument(BuildContext context, Future<Uint8List> Function() creer, String nomFichier) async {
  final messager = ScaffoldMessenger.of(context);
  final erreur = context.l10n.docError;
  try {
    await DocumentsPdf.partager(await creer(), nomFichier);
  } catch (_) {
    messager.showSnackBar(SnackBar(content: Text(erreur)));
  }
}

// ------------------------------------------------------------ reçus

/// Un paiement acquis porte un reçu numéroté par le serveur (confirmé, protégé
/// ou versé) : avant, pas de reçu.
bool recuDisponible(PaiementCommande paiement) => paiement.statut.acquis && paiement.numeroRecu != null;

/// Le reçu en PDF : partagé (téléphone) ou téléchargé (web).
Future<void> telechargerRecu(BuildContext context, Commande commande, PaiementCommande paiement) =>
    partagerDocument(context, () => DocumentsPdf.recu(commande, paiement), 'recu-${paiement.numeroRecu}.pdf');

/// Le reçu par WhatsApp, au numéro du client : numéro de reçu, montant, date,
/// payé et reste dû.
Future<void> envoyerRecuWhatsApp(BuildContext context, Commande commande, PaiementCommande paiement) async {
  final l10n = context.l10n;
  final messager = ScaffoldMessenger.of(context);
  final ouvert = await ouvrirWhatsApp(
    telephone: commande.telephoneClient,
    message: l10n.receiptWhatsappText(
      '${paiement.numeroRecu ?? ''}',
      commande.nomBoutique,
      formatAmount(paiement.montant),
      formatDate(paiement.datePaiement),
      commande.nomProduit,
      formatAmount(commande.paye),
      formatAmount(commande.du),
    ),
  );
  if (!ouvert) messager.showSnackBar(SnackBar(content: Text(l10n.whatsappUnavailable)));
}

/// Reçu d'un paiement : côté boutique, WhatsApp au client ou PDF ; côté
/// client, le PDF directement.
Future<void> envoyerRecu(BuildContext context, Commande commande, PaiementCommande paiement, {bool boutique = true}) async {
  if (!boutique) return telechargerRecu(context, commande, paiement);
  final l10n = context.l10n;
  final choix = await montrerFeuille<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.chat_outlined, color: AppColors.success),
            title: Text(l10n.receiptSendWhatsapp),
            subtitle: Text(commande.nomClient),
            onTap: () => Navigator.of(context).pop('whatsapp'),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.indigo),
            title: Text(l10n.receiptDownload),
            onTap: () => Navigator.of(context).pop('pdf'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (choix) {
    case 'whatsapp':
      await envoyerRecuWhatsApp(context, commande, paiement);
    case 'pdf':
      await telechargerRecu(context, commande, paiement);
  }
}

/// Le reçu d'un paiement, en clair dans son détail : numéro, à quoi il sert,
/// et les gestes pour l'envoyer ou le garder. Paiement encore à vérifier :
/// quand le reçu viendra. Contesté ou remboursé : rien.
class CarteRecu extends StatelessWidget {
  const CarteRecu({required this.commande, required this.paiement, required this.boutique, super.key});

  final Commande commande;
  final PaiementCommande paiement;

  /// Vu par la boutique (envoi au client) ou par le client (téléchargement).
  final bool boutique;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final numero = paiement.numeroRecu;
    if (!recuDisponible(paiement)) {
      if (paiement.statut != StatutPaiementCommande.enAttente) return const SizedBox.shrink();
      return Row(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 18, color: AppColors.slate),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(l10n.receiptPendingHint, style: AppTypography.secondary)),
        ],
      );
    }
    final telecharger = AppButton(
      label: l10n.receiptDownload,
      icon: Icons.picture_as_pdf_outlined,
      variant: boutique ? AppButtonVariant.secondary : AppButtonVariant.primary,
      onPressed: () => telechargerRecu(context, commande, paiement),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(AppSpacing.sm)),
                child: const Icon(Icons.receipt_long_rounded, color: AppColors.indigo, size: 22),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.receiptNumber('$numero'), style: AppTypography.bodyStrong),
                    Text(boutique ? l10n.receiptReadyShop : l10n.receiptReadyMine, style: AppTypography.secondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (boutique) ...[
            AppButton(
              label: l10n.receiptSendWhatsapp,
              icon: Icons.chat_outlined,
              onPressed: () => envoyerRecuWhatsApp(context, commande, paiement),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          telecharger,
        ],
      ),
    );
  }
}

/// Bouton « Reçu » d'une ligne de paiement (tableau, carte, historique).
class BoutonRecu extends StatelessWidget {
  const BoutonRecu({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs), minimumSize: const Size(0, 32)),
      icon: const Icon(Icons.receipt_long_rounded, size: 18),
      label: Text(l10n.receiptButton, maxLines: 1),
    );
  }
}
