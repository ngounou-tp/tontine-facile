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
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../../boutique/presentation/widgets/bandeau_mode_paiement.dart';
import '../../../boutique/presentation/widgets/operateur_selector.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../espace_membre/application/espace_membre_providers.dart';
import '../../application/caisse_providers.dart';

/// Payer sa part du tour par Mobile Money : l'argent rejoint la cagnotte
/// du tour, la cotisation est validée d'office (pas de preuve à fournir).
class CotiserPage extends ConsumerStatefulWidget {
  const CotiserPage({required this.nomId, super.key});

  final String nomId;

  @override
  ConsumerState<CotiserPage> createState() => _CotiserPageState();
}

class _CotiserPageState extends ConsumerState<CotiserPage> {
  final _montant = TextEditingController();
  final _telephone = TextEditingController();
  OperateurMobileMoney? _operateur;
  String? _erreur;
  var _initialise = false;
  var _cle = const Uuid().v4();

  @override
  void dispose() {
    _montant.dispose();
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _payer({required String tourId, required int reste}) async {
    final l10n = context.l10n;
    final montant = int.tryParse(_montant.text);
    final telephone = NumeroCameroun.lire(_telephone.text);
    final erreur = montant == null || montant <= 0 || montant > reste
        ? l10n.purchaseAmountTooHigh(formatAmount(reste))
        : telephone == null
            ? l10n.errorInvalidPhone
            : _operateur == null
                ? l10n.purchaseOperatorRequired
                : null;
    setState(() => _erreur = erreur);
    if (erreur != null) return;
    final messager = ScaffoldMessenger.of(context);
    try {
      final resultat = await ref.read(actionCaisseProvider.notifier).executer(
            (depot) => depot.cotiser(
              tourId: tourId,
              nomId: widget.nomId,
              montant: montant!,
              operateur: _operateur!,
              telephone: telephone!,
              cleIdempotence: _cle,
            ),
          );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      messager.showSnackBar(
        SnackBar(
          content: Text(
            resultat.enAttente ? l10n.paymentApproveOnPhone(formatAmount(montant!)) : l10n.contribPaidMobileMoney(formatAmount(montant!)),
          ),
        ),
      );
      context.canPop() ? context.pop() : context.go(AppRouter.espaceMembrePath);
    } catch (e) {
      if (!mounted) return;
      final code = e is DonneesInvalidesException ? e.details : null;
      setState(() {
        if (code != null) _cle = const Uuid().v4();
        _erreur = code == 'provider_not_configured' ? l10n.contribMobileMoneyUnavailable : messageErreurAuth(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tour = ref.watch(tourActuelProvider);
    final situation = ref.watch(mesSituationsTourActuelProvider).where((s) => s.nom.id == widget.nomId).firstOrNull;
    final occupe = ref.watch(actionCaisseProvider).isLoading;

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.contribPayMobileMoney)),
      body: SafeArea(
        child: () {
          if (tour == null || situation == null) return ErrorView(message: l10n.contribNothingToPay);
          final reste = situation.montantDu - situation.montantVerse;
          if (reste <= 0) return ErrorView(message: l10n.contribNothingToPay);
          if (!_initialise) {
            _initialise = true;
            _montant.text = '$reste';
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
            children: [
              Text(situation.nom.libelle, style: AppTypography.screenTitle),
              Text(l10n.contribRemainingForTurn(formatAmount(reste)), style: AppTypography.secondary),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.bolt_rounded, color: AppColors.success),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(l10n.contribMobileMoneyExplanation, style: AppTypography.secondary)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              LabeledField(
                label: l10n.purchaseAmount,
                child: TextField(
                  controller: _montant,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTypography.amountXl.copyWith(fontSize: 28),
                  decoration: const InputDecoration(suffixText: AppConstants.currency),
                  onChanged: (_) => setState(() => _erreur = null),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              LabeledField(
                label: l10n.purchasePayingNumber,
                child: NumeroField(
                  controller: _telephone,
                  onChanged: (valeur) {
                    final probable = NumeroCameroun.lire(valeur)?.operateurProbable;
                    setState(() {
                      _erreur = null;
                      if (probable != null) _operateur = probable;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const BandeauModePaiement(),
              OperateurSelector(valeur: _operateur, onChanged: (v) => setState(() => _operateur = v)),
              if (_erreur != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(_erreur!, style: AppTypography.secondary.copyWith(color: AppColors.danger)),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.purchasePayNow,
                icon: Icons.lock_outline_rounded,
                busy: occupe,
                onPressed: occupe ? null : () => _payer(tourId: tour.id, reste: reste),
              ),
            ],
          );
        }(),
      ),
    );
  }
}
