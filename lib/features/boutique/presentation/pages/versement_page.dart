import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../domain/entities/boutique.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/boutique_providers.dart';
import '../widgets/numero_field.dart';
import '../widgets/operateur_selector.dart';
import '../../../../shared/widgets/aurora.dart';

/// Compte Mobile Money de la boutique, défini ou modifié par son
/// propriétaire (le routeur en écarte les autres, le serveur aussi).
class VersementPage extends ConsumerWidget {
  const VersementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final boutiqueAsync = ref.watch(currentBoutiqueProvider);
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.commonBack,
          onPressed: () => context.go(AppRouter.boutiquePath),
        ),
        title: Text(l10n.payoutTitle),
      ),
      body: SafeArea(
        child: switch (boutiqueAsync) {
          AsyncValue(:final error?) => ErrorView(
            message: messageErreurAuth(error),
            onRetry: () => ref.invalidate(currentBoutiqueProvider),
          ),
          AsyncValue(hasValue: true, :final value) when value != null =>
            // Clé = boutique : le formulaire ne se réinitialise pas à chaque
            // mise à jour en direct, seulement si la boutique change.
            _Formulaire(key: ValueKey(value.id), boutique: value),
          AsyncValue(hasValue: true) => ErrorView(message: l10n.shopHomeNotFound),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire({required this.boutique, super.key});

  final Boutique boutique;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  late final _numero = TextEditingController(
    text: NumeroCamerounFormatter.grouper(
      (widget.boutique.versement?.numero ?? widget.boutique.telephoneContact).chiffres,
    ),
  );
  late final _titulaire = TextEditingController(text: widget.boutique.versement?.titulaire ?? '');
  late OperateurMobileMoney? _operateur =
      widget.boutique.versement?.operateur ?? NumeroCameroun.lire(_numero.text)?.operateurProbable;
  var _operateurManuel = false;
  var _tente = false;

  @override
  void dispose() {
    _numero.dispose();
    _titulaire.dispose();
    super.dispose();
  }

  NumeroCameroun? get _lu => NumeroCameroun.lire(_numero.text);

  Future<void> _enregistrer() async {
    final l10n = context.l10n;
    final numero = _lu;
    if (_operateur == null || numero == null || _titulaire.text.trim().length < 2) {
      HapticFeedback.selectionClick();
      setState(() => _tente = true);
      return;
    }
    try {
      await ref
          .read(versementControllerProvider.notifier)
          .definir(
            widget.boutique.id,
            CompteVersement(operateur: _operateur!, numero: numero, titulaire: _titulaire.text.trim()),
          );
      if (!mounted) return;
      // Le messager de l'app survit au changement d'écran : le toast
      // s'affiche sur l'accueil de la boutique.
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.payoutSaved)));
      context.go(AppRouter.boutiquePath);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = ref.watch(versementControllerProvider).isLoading;
    final detecte = _lu?.operateurProbable;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.payoutSubtitle, style: AppTypography.secondary),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.shopFieldOperator, style: AppTypography.label),
                    const SizedBox(height: AppSpacing.xs),
                    OperateurSelector(
                      valeur: _operateur,
                      onChanged: (operateur) {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _operateur = operateur;
                          _operateurManuel = true;
                        });
                      },
                    ),
                    FieldError(message: _tente && _operateur == null ? l10n.shopErrorOperator : null),
                    const SizedBox(height: AppSpacing.lg),
                    LabeledField(
                      label: l10n.shopFieldPayoutPhone,
                      help: detecte != null && detecte == _operateur && !_operateurManuel
                          ? l10n.shopOperatorDetected(detecte.label(l10n))
                          : null,
                      child: NumeroField(
                        controller: _numero,
                        errorText: _tente && _lu == null ? l10n.shopErrorPhone : null,
                        onChanged: (_) => setState(() {
                          final probable = _lu?.operateurProbable;
                          if (!_operateurManuel && probable != null) _operateur = probable;
                        }),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    LabeledField(
                      label: l10n.shopFieldHolder,
                      help: l10n.shopFieldHolderHelp,
                      child: TextField(
                        controller: _titulaire,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          errorText: _tente && _titulaire.text.trim().length < 2 ? l10n.shopErrorHolder : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lock_outline, size: 18, color: AppColors.indigo),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: Text(l10n.shopPayoutSecurity, style: AppTypography.secondary)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: AppButton(
                  label: l10n.payoutSave,
                  variant: AppButtonVariant.accent,
                  busy: occupe,
                  onPressed: _enregistrer,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
