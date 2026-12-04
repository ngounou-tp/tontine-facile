import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';

/// Créer ou modifier un produit vendu à crédit : prix, nombre
/// d'échéances et rythme, avec l'échéance calculée sous les yeux.
class ProduitFormPage extends ConsumerWidget {
  const ProduitFormPage({this.produitId, super.key});

  /// `null` : nouveau produit.
  final String? produitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (produitId == null) return const _Formulaire(produit: null);
    return ref.watch(produitsBoutiqueProvider).when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (erreur, _) => Scaffold(appBar: AppBar(), body: ErrorView(message: '$erreur')),
          data: (produits) {
            final produit = produits.where((p) => p.id == produitId).firstOrNull;
            return produit == null
                ? Scaffold(appBar: AppBar(), body: ErrorView(message: l10n.errorProductUnavailable))
                : _Formulaire(produit: produit);
          },
        );
  }
}

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire({required this.produit});

  final Produit? produit;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  static const _prixMin = 500;
  static const _prixMax = 50000000;
  static const _echeancesMax = 52;

  late final _nom = TextEditingController(text: widget.produit?.nom);
  late final _description = TextEditingController(text: widget.produit?.description);
  late final _prix = TextEditingController(text: widget.produit == null ? '' : '${widget.produit!.prix}');
  late var _echeances = widget.produit?.echeances ?? 6;
  late var _periodicite = widget.produit?.periodicite ?? PeriodiciteAchat.mensuelle;
  late var _actif = widget.produit?.actif ?? true;
  String? _erreurNom;
  String? _erreurPrix;

  @override
  void dispose() {
    _nom.dispose();
    _description.dispose();
    _prix.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final l10n = context.l10n;
    final prix = int.tryParse(_prix.text);
    setState(() {
      _erreurNom = _nom.text.trim().length < 2 ? l10n.shopProductNameRequired : null;
      _erreurPrix = prix == null || prix < _prixMin || prix > _prixMax
          ? l10n.shopProductPriceRange(formatAmount(_prixMin), formatAmount(_prixMax))
          : null;
    });
    if (_erreurNom != null || _erreurPrix != null) return;

    final boutiqueId = widget.produit?.boutiqueId ?? ref.read(sessionProvider).value?.profil?.groupeId;
    if (boutiqueId == null) return;
    final description = _description.text.trim();
    final produit = Produit(
      id: widget.produit?.id ?? '',
      boutiqueId: boutiqueId,
      nom: _nom.text.trim(),
      description: description.isEmpty ? null : description,
      prix: prix!,
      echeances: _echeances,
      periodicite: _periodicite,
      actif: _actif,
    );
    final ok = await lancerAction(
      context,
      ref,
      (depot) => depot.enregistrerProduit(produit),
      succes: widget.produit == null ? l10n.shopProductCreated : l10n.shopProductSaved,
    );
    if (ok && mounted) context.canPop() ? context.pop() : context.go(AppRouter.produitsBoutiquePath);
  }

  Future<void> _supprimer() async {
    final l10n = context.l10n;
    final confirme = await confirmer(
      context,
      titre: l10n.shopProductDeleteTitle,
      message: l10n.shopProductDeleteMessage,
      libelleConfirmation: l10n.commonDelete,
      destructif: true,
    );
    if (!confirme || !mounted) return;
    final ok = await lancerAction(
      context,
      ref,
      (depot) => depot.supprimerProduit(widget.produit!.id),
      succes: l10n.shopProductDeleted,
    );
    if (ok && mounted) context.go(AppRouter.produitsBoutiquePath);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    final prix = int.tryParse(_prix.text) ?? 0;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(widget.produit == null ? l10n.shopProductNew : l10n.shopProductEdit),
        actions: [
          if (widget.produit != null)
            IconButton(
              tooltip: l10n.commonDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: occupe ? null : _supprimer,
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
          children: [
            LabeledField(
              label: l10n.shopProductName,
              child: TextField(
                controller: _nom,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.shopProductNameHint, errorText: _erreurNom, counterText: ''),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledField(
              label: l10n.shopProductDescription,
              child: TextField(
                controller: _description,
                maxLength: 500,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            LabeledField(
              label: l10n.shopProductPrice,
              child: TextField(
                controller: _prix,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTypography.amountXl.copyWith(fontSize: 28),
                decoration: InputDecoration(
                  suffixText: AppConstants.currency,
                  suffixStyle: AppTypography.bodyStrong.copyWith(color: AppColors.slate),
                  errorText: _erreurPrix,
                ),
                onChanged: (_) => setState(() => _erreurPrix = null),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.shopProductRhythm, style: AppTypography.bodyStrong),
            const SizedBox(height: AppSpacing.xs),
            SegmentedButton<PeriodiciteAchat>(
              showSelectedIcon: false,
              segments: [
                for (final p in PeriodiciteAchat.values) ButtonSegment(value: p, label: Text(p.label(l10n))),
              ],
              selected: {_periodicite},
              onSelectionChanged: (choix) => setState(() => _periodicite = choix.first),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: Text(l10n.shopProductInstallments, style: AppTypography.bodyStrong)),
                IconButton.outlined(
                  tooltip: l10n.commonLess,
                  onPressed: _echeances > 1 ? () => setState(() => _echeances--) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                SizedBox(
                  width: 48,
                  child: Text(
                    '$_echeances',
                    textAlign: TextAlign.center,
                    style: AppTypography.amount.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                ),
                IconButton.outlined(
                  tooltip: l10n.commonMore,
                  onPressed: _echeances < _echeancesMax ? () => setState(() => _echeances++) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedSwitcher(
              duration: AppMotion.fast,
              child: Container(
                key: ValueKey('$prix-$_echeances-$_periodicite'),
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.indigoSoft,
                  borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
                ),
                child: Text(
                  prix <= 0
                      ? l10n.shopProductPlanPreviewEmpty
                      : _periodicite.plan(l10n, _echeances, formatAmount(montantEcheanceDe(prix, _echeances))),
                  style: AppTypography.bodyStrong.copyWith(color: AppColors.indigo),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _actif,
              onChanged: (valeur) => setState(() => _actif = valeur),
              title: Text(l10n.shopProductOnSale, style: AppTypography.bodyStrong),
              subtitle: Text(l10n.shopProductOnSaleHint, style: AppTypography.secondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: widget.produit == null ? l10n.shopProductCreate : l10n.commonSave,
              busy: occupe,
              onPressed: occupe ? null : _enregistrer,
            ),
          ],
        ),
      ),
    );
  }
}
