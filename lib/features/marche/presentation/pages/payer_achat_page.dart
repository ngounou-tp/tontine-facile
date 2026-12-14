import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../../boutique/presentation/widgets/bandeau_mode_paiement.dart';
import '../../../boutique/presentation/widgets/operateur_selector.dart';
import '../../../cotisations/presentation/widgets/preuve_picker.dart';
import '../../application/marche_providers.dart';

/// Payer une échéance. Deux voies, la plus sûre en premier : dans
/// l'application (l'argent reste en séquestre jusqu'à la réception), ou
/// directement à la boutique, preuve à l'appui.
class PayerAchatPage extends ConsumerStatefulWidget {
  const PayerAchatPage({required this.commandeId, super.key});

  final String commandeId;

  @override
  ConsumerState<PayerAchatPage> createState() => _PayerAchatPageState();
}

class _PayerAchatPageState extends ConsumerState<PayerAchatPage> {
  final _montant = TextEditingController();
  final _telephone = TextEditingController();
  var _mode = ModePaiement.application;
  OperateurMobileMoney? _operateur;
  var _datePaiement = DateTime.now();
  Uint8List? _preuve;
  String? _erreurMontant;
  String? _erreurTelephone;
  String? _erreurEnvoi;
  var _initialise = false;

  /// Une clé par tentative de paiement : si l'appel est rejoué (réseau
  /// coupé, double appui), le serveur ne débite pas deux fois.
  var _cle = const Uuid().v4();

  @override
  void dispose() {
    _montant.dispose();
    _telephone.dispose();
    super.dispose();
  }

  void _initialiser(Commande achat) {
    if (_initialise) return;
    _initialise = true;
    final prochaine = achat.prochaineEcheance;
    final suggere = prochaine == null ? achat.payable : (prochaine.montant - prochaine.couvert).clamp(1, achat.payable);
    _montant.text = '$suggere';
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _datePaiement,
      firstDate: DateTime.now().subtract(const Duration(days: 90)),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _datePaiement = date);
  }

  Future<void> _payer(Commande achat) async {
    final l10n = context.l10n;
    final montant = int.tryParse(_montant.text);
    final telephone = NumeroCameroun.lire(_telephone.text);
    setState(() {
      _erreurEnvoi = null;
      _erreurMontant = montant == null || montant <= 0
          ? l10n.declareInvalidAmount
          : montant > achat.payable
              ? l10n.purchaseAmountTooHigh(formatAmount(achat.payable))
              : null;
      _erreurTelephone = _mode == ModePaiement.application && telephone == null ? l10n.errorInvalidPhone : null;
    });
    if (_erreurMontant != null || _erreurTelephone != null) return;

    if (_mode == ModePaiement.application && _operateur == null) {
      setState(() => _erreurEnvoi = l10n.purchaseOperatorRequired);
      return;
    }
    if (_mode == ModePaiement.horsApplication && _preuve == null) {
      setState(() => _erreurEnvoi = l10n.declareProofRequired);
      return;
    }

    try {
      final resultat = await ref.read(actionMarcheProvider.notifier).executer<ResultatPaiement?>(
            (depot) async => _mode == ModePaiement.application
                ? depot.payerDansApplication(
                    commandeId: achat.id,
                    montant: montant!,
                    operateur: _operateur!,
                    telephone: telephone!,
                    cleIdempotence: _cle,
                  )
                : await depot
                    .declarerPaiement(
                      commandeId: achat.id,
                      montant: montant!,
                      datePaiement: _datePaiement,
                      preuve: _preuve!,
                    )
                    .then((_) => null),
          );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultat?.enAttente == true
                ? l10n.paymentApproveOnPhone(formatAmount(montant!))
                : _mode == ModePaiement.application
                    ? l10n.purchasePaidInApp(formatAmount(montant!))
                    : l10n.purchasePaymentDeclared,
          ),
        ),
      );
      context.canPop() ? context.pop() : context.go(AppRouter.achatPath(achat.id));
    } catch (erreur) {
      if (!mounted) return;
      final code = erreur is DonneesInvalidesException ? erreur.details : null;
      setState(() {
        // Un refus définitif (solde, opérateur) appelle une nouvelle
        // tentative, donc une nouvelle clé ; une erreur réseau garde la
        // même, pour que le rejeu reste sans double débit.
        if (code != null) _cle = const Uuid().v4();
        _erreurEnvoi = code == 'provider_not_configured' ? l10n.purchaseInAppUnavailable : messageErreurAuth(erreur);
        if (code == 'provider_not_configured') _mode = ModePaiement.horsApplication;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final achatAsync = ref.watch(achatProvider(widget.commandeId));
    final occupe = ref.watch(actionMarcheProvider).isLoading;

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.purchasePayTitle)),
      body: SafeArea(
        child: achatAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(message: messageErreurAuth(erreur)),
          data: (achat) {
            if (achat == null) return ErrorView(message: l10n.purchaseNotFound);
            if (achat.statut != StatutCommande.enCours || achat.payable == 0) {
              return ErrorView(message: l10n.purchaseNothingToPay);
            }
            _initialiser(achat);
            final dansApp = _mode == ModePaiement.application;
            return ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
              children: [
                Text(achat.nomProduit, style: AppTypography.screenTitle),
                Text(
                  l10n.purchaseRemainingToPay(formatAmount(achat.payable), achat.nomBoutique),
                  style: AppTypography.secondary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l10n.purchasePaymentMode, style: AppTypography.bodyStrong),
                const SizedBox(height: AppSpacing.xs),
                _ChoixMode(
                  mode: ModePaiement.application,
                  selection: _mode,
                  icone: Icons.verified_user_outlined,
                  titre: l10n.paymentModeApp,
                  texte: l10n.purchaseModeAppDetail,
                  recommande: true,
                  onTap: () => setState(() {
                    _mode = ModePaiement.application;
                    _erreurEnvoi = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ChoixMode(
                  mode: ModePaiement.horsApplication,
                  selection: _mode,
                  icone: Icons.receipt_long_outlined,
                  titre: l10n.paymentModeOffApp,
                  texte: l10n.purchaseModeOffAppDetail,
                  onTap: () => setState(() {
                    _mode = ModePaiement.horsApplication;
                    _erreurEnvoi = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledField(
                  label: l10n.purchaseAmount,
                  child: TextField(
                    controller: _montant,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTypography.amountXl.copyWith(fontSize: 28),
                    decoration: InputDecoration(
                      suffixText: AppConstants.currency,
                      suffixStyle: AppTypography.bodyStrong.copyWith(color: AppColors.slate),
                      errorText: _erreurMontant,
                    ),
                    onChanged: (_) => setState(() => _erreurMontant = null),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                ChoixMontants(
                  montant: int.tryParse(_montant.text),
                  prochaine: achat.prochaineEcheance?.reste,
                  solde: achat.payable,
                  onChoisi: (valeur) => setState(() {
                    _montant.text = '$valeur';
                    _erreurMontant = null;
                  }),
                ),
                const SizedBox(height: AppSpacing.md),
                AnimatedSwitcher(
                  duration: AppMotion.medium,
                  switchInCurve: AppMotion.easeOut,
                  switchOutCurve: AppMotion.easeOut,
                  child: dansApp ? _champsApplication(l10n) : _champsHorsApplication(l10n),
                ),
                AnimatedSize(
                  duration: AppMotion.medium,
                  curve: AppMotion.easeOut,
                  child: _erreurEnvoi == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.error_outline, size: 18, color: AppColors.danger),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(_erreurEnvoi!, style: AppTypography.secondary.copyWith(color: AppColors.danger)),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: dansApp ? l10n.purchasePayNow : l10n.purchaseDeclarePayment,
                  icon: dansApp ? Icons.lock_outline_rounded : Icons.upload_rounded,
                  variant: dansApp ? AppButtonVariant.primary : AppButtonVariant.accent,
                  busy: occupe,
                  onPressed: occupe ? null : () => _payer(achat),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  dansApp ? l10n.purchasePayNowFootnote : l10n.purchaseDeclareFootnote,
                  style: AppTypography.micro,
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _champsApplication(AppLocalizations l10n) => Column(
        key: const ValueKey('application'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledField(
            label: l10n.purchasePayingNumber,
            child: NumeroField(
              controller: _telephone,
              errorText: _erreurTelephone,
              onChanged: (valeur) {
                final probable = NumeroCameroun.lire(valeur)?.operateurProbable;
                setState(() {
                  _erreurTelephone = null;
                  if (probable != null) _operateur = probable;
                });
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const BandeauModePaiement(),
          OperateurSelector(valeur: _operateur, onChanged: (valeur) => setState(() => _operateur = valeur)),
        ],
      );

  Widget _champsHorsApplication(AppLocalizations l10n) => Column(
        key: const ValueKey('horsApplication'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.contribPaymentDate, style: AppTypography.bodyStrong),
          const SizedBox(height: AppSpacing.xs),
          InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            onTap: _choisirDate,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.indigo),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(formatDate(_datePaiement), style: AppTypography.body)),
                  Text(formatEcheanceRelative(_datePaiement), style: AppTypography.secondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          PreuvePicker(
            value: _preuve,
            obligatoire: true,
            onChanged: (valeur) => setState(() {
              _preuve = valeur;
              if (valeur != null) _erreurEnvoi = null;
            }),
          ),
        ],
      );
}

class _ChoixMode extends StatelessWidget {
  const _ChoixMode({
    required this.mode,
    required this.selection,
    required this.icone,
    required this.titre,
    required this.texte,
    required this.onTap,
    this.recommande = false,
  });

  final ModePaiement mode;
  final ModePaiement selection;
  final IconData icone;
  final String titre;
  final String texte;
  final VoidCallback onTap;
  final bool recommande;

  @override
  Widget build(BuildContext context) {
    final actif = mode == selection;
    final couleur = recommande ? AppColors.success : AppColors.indigo;
    return Semantics(
      selected: actif,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.easeOut,
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: actif ? couleur.withValues(alpha: 0.07) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
            border: Border.all(color: actif ? couleur : AppColors.line, width: actif ? 1.5 : 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icone, color: actif ? couleur : AppColors.slate),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(titre, style: AppTypography.bodyStrong),
                        if (recommande)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              context.l10n.purchaseRecommended,
                              style: AppTypography.micro.copyWith(color: AppColors.success),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(texte, style: AppTypography.secondary),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                actif ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: actif ? couleur : AppColors.line,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Raccourcis de montant : la prochaine échéance, ou tout le reste (solder
/// d'un coup).
class ChoixMontants extends StatelessWidget {
  const ChoixMontants({required this.montant, required this.prochaine, required this.solde, required this.onChoisi, super.key});

  final int? montant;
  final int? prochaine;
  final int solde;
  final ValueChanged<int> onChoisi;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = prochaine?.clamp(1, solde);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: [
        if (p != null && p < solde)
          ChoiceChip(
            label: Text(l10n.payChipNext(formatAmount(p))),
            selected: montant == p,
            onSelected: (_) => onChoisi(p),
          ),
        ChoiceChip(
          label: Text(l10n.payChipPayOff(formatAmount(solde))),
          selected: montant == solde,
          onSelected: (_) => onChoisi(solde),
        ),
      ],
    );
  }
}
