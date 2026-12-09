import 'package:flutter/material.dart';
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
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Demande d'achat à crédit : ce que l'on s'engage à payer, quand, et
/// comment l'argent est protégé — avant d'envoyer quoi que ce soit.
class DemandeAchatPage extends ConsumerStatefulWidget {
  const DemandeAchatPage({required this.boutiqueId, required this.produitId, super.key});

  final String boutiqueId;
  final String produitId;

  @override
  ConsumerState<DemandeAchatPage> createState() => _DemandeAchatPageState();
}

class _DemandeAchatPageState extends ConsumerState<DemandeAchatPage> {
  final _nom = TextEditingController();
  final _telephone = TextEditingController();
  final _message = TextEditingController();
  String? _erreurNom;
  String? _erreurTelephone;
  var _accepte = false;
  var _erreurConditions = false;

  @override
  void dispose() {
    _nom.dispose();
    _telephone.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _envoyer(Produit produit) async {
    final l10n = context.l10n;
    final telephone = NumeroCameroun.lire(_telephone.text);
    setState(() {
      _erreurNom = _nom.text.trim().length < 2 ? l10n.purchaseNameRequired : null;
      _erreurTelephone = telephone == null ? l10n.errorInvalidPhone : null;
      _erreurConditions = !_accepte;
    });
    if (_erreurNom != null || telephone == null || !_accepte) return;

    final messager = ScaffoldMessenger.of(context);
    try {
      final id = await ref.read(actionMarcheProvider.notifier).executer(
            (depot) => depot.demanderAchat(
              produitId: produit.id,
              nomComplet: _nom.text,
              telephone: telephone,
              accepterConditions: _accepte,
              message: _message.text.trim().isEmpty ? null : _message.text,
            ),
          );
      if (!mounted) return;
      messager.showSnackBar(SnackBar(content: Text(l10n.purchaseRequestSent)));
      context.go(AppRouter.achatPath(id));
    } catch (erreur) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final produitsAsync = ref.watch(produitsMarcheProvider(widget.boutiqueId));
    final boutique = ref.watch(boutiquesMarcheProvider).value?.where((b) => b.id == widget.boutiqueId).firstOrNull;
    final enCours = ref.watch(actionMarcheProvider).isLoading;

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.purchaseRequestTitle)),
      body: SafeArea(
        child: produitsAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur)),
          data: (produits) {
            final produit = produits.where((p) => p.id == widget.produitId).firstOrNull;
            if (produit == null) return ErrorView(message: l10n.errorProductUnavailable);
            final plan = calculerPlan(
              total: produit.prix,
              echeances: produit.echeances,
              periodicite: produit.periodicite,
              premiere: DateUtils.dateOnly(DateTime.now()),
              paye: 0,
              acompte: produit.conditions.acompte,
            );
            final apercu = plan.take(3).toList();
            final decalage = produit.conditions.acompte > 0 ? 1 : 0;
            final regulier = produit.periodicite.plan(l10n, produit.echeances, formatAmount(produit.montantEcheance));
            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (boutique != null) ...[
                            PhotoProduit(chemin: produit.cheminPhoto, graine: produit.nom, categorie: boutique.categorie, taille: 48),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(produit.nom, style: AppTypography.bodyStrong),
                                if (boutique != null) Text(boutique.nom, style: AppTypography.secondary),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(formatAmount(produit.prix), style: AppTypography.amountXl),
                      Text(
                        produit.conditions.acompte > 0
                            ? l10n.planWithDeposit(formatAmount(produit.conditions.acompte), regulier)
                            : regulier,
                        style: AppTypography.secondary.copyWith(color: AppColors.indigo),
                      ),
                      const Divider(height: AppSpacing.lg),
                      Text(l10n.purchaseSchedulePreview, style: AppTypography.label),
                      const SizedBox(height: AppSpacing.xs),
                      for (final (i, e) in apercu.indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.acompte ? l10n.planTermsDeposit : l10n.purchaseInstallmentNumber(e.numero - decalage),
                                  style: AppTypography.secondary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: Text(
                                  '${formatAmount(e.montant)} · ${i == 0 ? l10n.purchaseFirstDueOnAcceptance : formatDate(e.date)}',
                                  textAlign: TextAlign.end,
                                  style: AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (plan.length > 3)
                        Text(l10n.purchaseMoreInstallments(plan.length - 3), style: AppTypography.micro),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.purchaseHowItWorks),
                _Etape(numero: 1, texte: l10n.purchaseStepAccept),
                _Etape(numero: 2, texte: l10n.purchaseStepPay),
                _Etape(numero: 3, texte: l10n.purchaseStepReceive),
                const SizedBox(height: AppSpacing.sm),
                const BandeauSequestre(),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.purchaseYourDetails),
                LabeledField(
                  label: l10n.purchaseFullName,
                  child: TextField(
                    controller: _nom,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(errorText: _erreurNom),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: l10n.purchasePhone,
                  help: l10n.purchasePhoneHelp,
                  child: NumeroField(controller: _telephone, errorText: _erreurTelephone),
                ),
                const SizedBox(height: AppSpacing.md),
                LabeledField(
                  label: l10n.purchaseMessage,
                  child: TextField(
                    controller: _message,
                    maxLength: 280,
                    maxLines: 3,
                    minLines: 2,
                    decoration: InputDecoration(hintText: l10n.purchaseMessageHint),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.planTermsTitle),
                AppCard(child: CarteConditions(conditions: produit.conditions)),
                const SizedBox(height: AppSpacing.xs),
                CheckboxListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _accepte,
                  onChanged: (v) => setState(() {
                    _accepte = v ?? false;
                    if (_accepte) _erreurConditions = false;
                  }),
                  title: Text(l10n.purchaseAcceptTerms, style: AppTypography.body),
                  subtitle: _erreurConditions
                      ? Text(l10n.errorTermsRequired, style: AppTypography.secondary.copyWith(color: AppColors.danger))
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.purchaseSendRequest,
                  icon: Icons.send_rounded,
                  busy: enCours,
                  onPressed: enCours ? null : () => _envoyer(produit),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.purchaseNoChargeYet, style: AppTypography.micro, textAlign: TextAlign.center),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Etape extends StatelessWidget {
  const _Etape({required this.numero, required this.texte});

  final int numero;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: AppColors.indigoSoft, shape: BoxShape.circle),
            child: Text('$numero', style: AppTypography.micro.copyWith(color: AppColors.indigo)),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(texte, style: AppTypography.body)),
        ],
      ),
    );
  }
}
