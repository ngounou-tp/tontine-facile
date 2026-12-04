import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/repositories/marche_repository.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/categorie_grid.dart' show CategorieBoutiqueIcone;
import '../../application/marche_providers.dart';

/// Visuel d'un produit ou d'une boutique sans photo : un dégradé propre à
/// son nom (toujours le même) et l'icône de sa catégorie.
class VisuelProduit extends StatelessWidget {
  const VisuelProduit({required this.graine, required this.categorie, this.taille = 56, this.rayon, super.key});

  final String graine;
  final CategorieBoutique categorie;
  final double taille;
  final double? rayon;

  static const _degrades = [
    [Color(0xFF4F69E6), Color(0xFF2A3AA6)],
    [Color(0xFFF8C866), Color(0xFFE39A2C)],
    [Color(0xFF3DBB85), Color(0xFF1E8A5A)],
    [Color(0xFF6FC3D0), Color(0xFF1E7F93)],
    [Color(0xFFB59CF0), Color(0xFF6E52C8)],
    [Color(0xFFF29A7E), Color(0xFFC2412D)],
  ];

  @override
  Widget build(BuildContext context) {
    final degrade = _degrades[graine.codeUnits.fold(0, (a, b) => a + b) % _degrades.length];
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: degrade),
        borderRadius: BorderRadius.circular(rayon ?? AppSpacing.controlRadius),
      ),
      child: Icon(categorie.icone, color: AppColors.surface, size: taille * 0.46),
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
  const ProgressionAchat({required this.commande, super.key});

  final Commande commande;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chiffres = AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppProgressBar(
          value: commande.progression,
          color: commande.statut == StatutCommande.litige ? AppColors.danger : AppColors.success,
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
            Text(l10n.purchasePaidOf(formatAmount(commande.paye), formatAmount(commande.total)), style: chiffres),
            if (commande.reste > 0) Text(l10n.purchaseRemaining(formatAmount(commande.reste)), style: chiffres),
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
  const LignePaiement({required this.paiement, this.actions, super.key});

  final PaiementCommande paiement;

  /// Boutons de la boutique pour un paiement à vérifier.
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dansApp = paiement.mode == ModePaiement.application;
    final chemin = paiement.cheminPreuve;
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
                  color: (dansApp ? AppColors.indigo : AppColors.slate).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  dansApp ? Icons.phone_iphone_rounded : Icons.receipt_long_outlined,
                  color: dansApp ? AppColors.indigo : AppColors.slate,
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
                      '${dansApp ? l10n.paymentModeApp : l10n.paymentModeOffApp} · ${formatDate(paiement.datePaiement)}',
                      style: AppTypography.secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (chemin != null)
                IconButton(
                  tooltip: l10n.purchaseViewProof,
                  icon: const Icon(Icons.image_outlined, color: AppColors.indigo),
                  onPressed: () => montrerPreuve(context, chemin),
                ),
              StatutPaiementPill(statut: paiement.statut),
            ],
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
  const PlanPaiement({required this.commande, super.key});

  final Commande commande;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final aujourdhui = DateUtils.dateOnly(DateTime.now());
    final prochaine = commande.prochaineEcheance;
    final chiffres = AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return Column(
      children: [
        for (final echeance in commande.plan)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                _PastilleEcheance(
                  payee: echeance.payee,
                  enRetard: !echeance.payee && echeance.date.isBefore(aujourdhui),
                  courante: identical(echeance, prochaine) || echeance.numero == prochaine?.numero,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.purchaseInstallmentNumber(echeance.numero), style: AppTypography.body),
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

/// Nom et numéro de l'autre partie, numéro copiable en un geste.
class LigneContact extends StatelessWidget {
  const LigneContact({required this.titre, required this.nom, required this.telephone, super.key});

  final String titre;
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
              Text(titre, style: AppTypography.micro),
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
              return const SizedBox(height: 240, child: Center(child: CircularProgressIndicator()));
            }
            return InteractiveViewer(child: Image.memory(instantane.data!, fit: BoxFit.contain));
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
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _DialogueMotif(titre: titre, indication: indication, confirmer: confirmer, destructif: destructif),
  );
}

/// Le champ vit avec la boîte de dialogue : son contrôleur n'est libéré
/// qu'une fois l'animation de fermeture terminée.
class _DialogueMotif extends StatefulWidget {
  const _DialogueMotif({required this.titre, required this.indication, required this.confirmer, required this.destructif});

  final String titre;
  final String indication;
  final String confirmer;
  final bool destructif;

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
      content: TextField(
        controller: _controleur,
        autofocus: true,
        maxLength: 280,
        maxLines: 3,
        minLines: 2,
        decoration: InputDecoration(
          hintText: widget.indication,
          errorText: _erreur ? context.l10n.reasonRequired : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(context.l10n.commonCancel)),
        FilledButton(
          style: widget.destructif ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () {
            final texte = _controleur.text.trim();
            if (texte.isEmpty) {
              setState(() => _erreur = true);
              return;
            }
            Navigator.of(context).pop(texte);
          },
          child: Text(widget.confirmer),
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
