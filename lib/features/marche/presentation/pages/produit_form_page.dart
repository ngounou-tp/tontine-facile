import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/choix_deroulant.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../boutique/application/boutique_providers.dart';
import '../../../cotisations/presentation/widgets/preuve_picker.dart';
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
  late var _conditions = widget.produit?.conditions ?? const ConditionsPlan();
  late final _acompte = TextEditingController(text: _entier(widget.produit?.conditions.acompte));
  late final _penalite = TextEditingController(text: _entier(widget.produit?.conditions.penaliteRetard));
  late var _categorieProduit = widget.produit?.categorie;
  late var _disponibilite = widget.produit?.disponibilite ?? DisponibiliteProduit.enStock;
  late final _garantie = TextEditingController(text: widget.produit?.garantieMois?.toString() ?? '');
  late final _livraison = TextEditingController(text: widget.produit?.livraison ?? '');
  Uint8List? _photo;
  String? _erreurNom;
  String? _erreurPrix;
  String? _erreurAcompte;

  /// Photo d'un produit : plus nette qu'une preuve, toujours légère.
  static const _photoMaxOctets = 300 * 1024;

  static String _entier(int? valeur) => valeur == null || valeur == 0 ? '' : '$valeur';

  @override
  void dispose() {
    _nom.dispose();
    _description.dispose();
    _prix.dispose();
    _acompte.dispose();
    _penalite.dispose();
    _garantie.dispose();
    _livraison.dispose();
    super.dispose();
  }

  ConditionsPlan get _conditionsSaisies => _conditions.copyWith(
        acompte: int.tryParse(_acompte.text) ?? 0,
        penaliteRetard: int.tryParse(_penalite.text) ?? 0,
      );

  Future<void> _enregistrer() async {
    final l10n = context.l10n;
    final prix = int.tryParse(_prix.text);
    final conditions = _conditionsSaisies;
    setState(() {
      _erreurNom = _nom.text.trim().length < 2 ? l10n.shopProductNameRequired : null;
      _erreurPrix = prix == null || prix < _prixMin || prix > _prixMax
          ? l10n.shopProductPriceRange(formatAmount(_prixMin), formatAmount(_prixMax))
          : null;
      _erreurAcompte = prix != null &&
              _erreurPrix == null &&
              (conditions.acompte >= prix || montantEcheanceDe(prix - conditions.acompte, _echeances) < echeanceMinimale)
          ? l10n.shopProductInstallmentTooSmall(formatAmount(echeanceMinimale))
          : null;
    });
    if (_erreurNom != null || _erreurPrix != null || _erreurAcompte != null) return;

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
      conditions: conditions,
      cheminPhoto: widget.produit?.cheminPhoto,
      categorie: _categorieProduit,
      disponibilite: _disponibilite,
      garantieMois: int.tryParse(_garantie.text)?.clamp(0, 120),
      livraison: _livraison.text.trim().isEmpty ? null : _livraison.text.trim(),
    );
    final photo = _photo;
    final ok = await lancerAction(
      context,
      ref,
      (depot) => depot.enregistrerProduit(produit, photo: photo),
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
    final conditions = _conditionsSaisies;
    final finance = prix - conditions.acompte;
    final boutique = ref.watch(currentBoutiqueProvider).value;
    final categorie = _categorieProduit ?? boutique?.categorie;
    final categoriesBoutique = boutique?.categories ?? const <CategorieBoutique>[];
    final cheminActuel = widget.produit?.cheminPhoto;

    final photo = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_photo == null && cheminActuel != null && categorie != null) ...[
          PhotoProduit(chemin: cheminActuel, graine: widget.produit!.nom, categorie: categorie, taille: double.infinity, hauteur: 180),
          const SizedBox(height: AppSpacing.xs),
        ],
        PreuvePicker(
          libelle: l10n.shopProductPhoto,
          tailleMaxOctets: _photoMaxOctets,
          value: _photo,
          onChanged: (octets) => setState(() => _photo = octets),
        ),
      ],
    );
    final nom = LabeledField(
      label: l10n.shopProductName,
      child: TextField(
        controller: _nom,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.shopProductNameHint, errorText: _erreurNom, counterText: ''),
        onChanged: (_) => setState(() {}),
      ),
    );
    final description = LabeledField(
      label: l10n.shopProductDescription,
      child: TextField(controller: _description, maxLength: 500, minLines: 2, maxLines: 4, textCapitalization: TextCapitalization.sentences),
    );
    final champPrix = LabeledField(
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
    );
    final rythme = LabeledField(
      label: l10n.shopProductRhythm,
      child: SegmentedButton<PeriodiciteAchat>(
        showSelectedIcon: false,
        segments: [for (final p in PeriodiciteAchat.values) ButtonSegment(value: p, label: Text(p.label(l10n)))],
        selected: {_periodicite},
        onSelectionChanged: (choix) => setState(() => _periodicite = choix.first),
      ),
    );
    final echeances = Row(
      children: [
        Expanded(child: Text(l10n.shopProductInstallments, style: AppTypography.label)),
        IconButton.outlined(
          tooltip: l10n.commonLess,
          onPressed: _echeances > 1 ? () => setState(() => _echeances--) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        SizedBox(
          width: 48,
          child: Text('$_echeances', textAlign: TextAlign.center, style: AppTypography.amount.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        ),
        IconButton.outlined(
          tooltip: l10n.commonMore,
          onPressed: _echeances < _echeancesMax ? () => setState(() => _echeances++) : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
    final textePlan = prix <= 0 || finance <= 0
        ? l10n.shopProductPlanPreviewEmpty
        : conditions.acompte > 0
            ? l10n.planWithDeposit(
                formatAmount(conditions.acompte),
                _periodicite.plan(l10n, _echeances, formatAmount(montantEcheanceDe(finance, _echeances))),
              )
            : _periodicite.plan(l10n, _echeances, formatAmount(montantEcheanceDe(finance, _echeances)));
    final apercuPlan = AnimatedSwitcher(
      duration: AppMotion.fast,
      child: Container(
        key: ValueKey(textePlan),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(AppSpacing.controlRadius)),
        child: Text(textePlan, style: AppTypography.bodyStrong.copyWith(color: AppColors.indigo)),
      ),
    );
    final champCategorie = categoriesBoutique.length > 1
        ? LabeledField(
            label: l10n.productFieldCategory,
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final c in categoriesBoutique)
                  ChoiceChip(
                    label: Text(c.label(l10n)),
                    selected: (categorie ?? categoriesBoutique.first) == c,
                    showCheckmark: false,
                    selectedColor: AppColors.ink,
                    labelStyle: AppTypography.label.copyWith(
                      color: (categorie ?? categoriesBoutique.first) == c ? AppColors.surface : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _categorieProduit = c),
                  ),
              ],
            ),
          )
        : null;
    final disponibilite = LabeledField(
      label: l10n.productFieldAvailability,
      child: SegmentedButton<DisponibiliteProduit>(
        segments: [
          ButtonSegment(value: DisponibiliteProduit.enStock, label: Text(l10n.productAvailabilityInStock), icon: const Icon(Icons.inventory_2_outlined)),
          ButtonSegment(value: DisponibiliteProduit.surCommande, label: Text(l10n.productAvailabilityOnOrder), icon: const Icon(Icons.schedule_outlined)),
        ],
        selected: {_disponibilite},
        showSelectedIcon: false,
        onSelectionChanged: (choix) => setState(() => _disponibilite = choix.first),
      ),
    );
    final garantieLivraison = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LabeledField(
            label: l10n.productFieldWarranty,
            help: l10n.productFieldWarrantyHelp,
            child: TextField(
              controller: _garantie,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: LabeledField(
            label: l10n.productFieldDelivery,
            child: TextField(
              controller: _livraison,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.productFieldDeliveryHint, counterText: ''),
            ),
          ),
        ),
      ],
    );
    final acompte = LabeledField(
      label: l10n.shopProductDeposit,
      help: l10n.shopProductDepositHint,
      child: TextField(
        controller: _acompte,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTypography.amountInline,
        decoration: InputDecoration(hintText: '0', suffixText: AppConstants.currency, errorText: _erreurAcompte),
        onChanged: (_) => setState(() => _erreurAcompte = null),
      ),
    );
    final penalite = LabeledField(
      label: l10n.shopProductLateFee,
      help: l10n.shopProductLateFeeHint,
      child: TextField(
        controller: _penalite,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTypography.amountInline,
        decoration: InputDecoration(hintText: '0', suffixText: AppConstants.currency),
        onChanged: (_) => setState(() {}),
      ),
    );
    final grace = conditions.penaliteRetard > 0
        ? _Compteur(
            libelle: l10n.shopProductGraceDays,
            valeur: _conditions.joursGrace,
            min: 0,
            max: 15,
            format: l10n.recapGraceDaysValue,
            onChanged: (v) => setState(() => _conditions = _conditions.copyWith(joursGrace: v)),
          )
        : null;
    final annulation = LabeledField(
      label: l10n.planTermsCancellation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Libellés longs : un menu plutôt que trois segments qui
          // s'empilent sur plusieurs lignes au téléphone.
          ChoixDeroulant<PolitiqueAnnulation>(
            semantique: l10n.planTermsCancellation,
            options: [for (final p in PolitiqueAnnulation.values) (valeur: p, titre: p.label(l10n), texte: null, icone: null)],
            valeur: _conditions.politique,
            onChanged: (p) => setState(() => _conditions = _conditions.copyWith(politique: p)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(_conditions.politique.description(l10n, _conditions.pourcentageFrais), style: AppTypography.secondary),
        ],
      ),
    );
    final frais = _conditions.politique == PolitiqueAnnulation.remboursementMoinsFrais
        ? _Compteur(
            libelle: l10n.shopProductCancellationFee,
            valeur: _conditions.pourcentageFrais,
            min: 0,
            max: 30,
            pas: 5,
            format: (v) => '$v %',
            onChanged: (v) => setState(() => _conditions = _conditions.copyWith(pourcentageFrais: v)),
          )
        : null;
    final enVente = SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      value: _actif,
      onChanged: (valeur) => setState(() => _actif = valeur),
      title: Row(
        children: [
          Flexible(child: Text(l10n.shopProductOnSale, style: AppTypography.bodyStrong)),
          const SizedBox(width: AppSpacing.xxs + 2),
          InfoBulle(l10n.shopProductOnSaleHint, taille: 16),
        ],
      ),
    );
    final enregistrer = AppButton(
      label: widget.produit == null ? l10n.shopProductCreate : l10n.commonSave,
      busy: occupe,
      onPressed: occupe ? null : _enregistrer,
    );
    final titreConditions = Row(
      children: [
        Text(l10n.planTermsTitle, style: AppTypography.sectionTitle),
        const SizedBox(width: AppSpacing.xs),
        InfoBulle(l10n.shopProductTermsHint),
      ],
    );
    const espace = SizedBox(height: AppSpacing.md);

    if (context.styleAppli == StyleAppli.bureau) {
      Widget section(Widget titre, List<Widget> champs) => Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.md),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [titre, const SizedBox(height: AppSpacing.md), ...champs],
            ),
          );
      final garantieMois = int.tryParse(_garantie.text);
      return PageCarnet(
        titre: widget.produit == null ? l10n.shopProductNew : l10n.shopProductEdit,
        retour: l10n.shopProductsTitle,
        retourVers: AppRouter.produitsBoutiquePath,
        largeurMax: AppLayout.contentMax + 120,
        actions: [
          if (widget.produit != null) ActionCarnet(libelle: l10n.commonDelete, icone: Icons.delete_outline_rounded, onTap: occupe ? () {} : _supprimer),
        ],
        enfants: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    section(Text(l10n.productSectionInfo, style: AppTypography.sectionTitle), [
                      photo, espace, nom, espace, description,
                      if (champCategorie != null) ...[espace, champCategorie],
                      espace, disponibilite, espace, garantieLivraison,
                    ]),
                    section(Text(l10n.productSectionPrice, style: AppTypography.sectionTitle), [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: champPrix),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: rythme),
                        ],
                      ),
                      espace, echeances, const SizedBox(height: AppSpacing.sm), apercuPlan,
                    ]),
                    section(titreConditions, [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: acompte),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: penalite),
                        ],
                      ),
                      if (grace != null) ...[const SizedBox(height: AppSpacing.sm), grace],
                      espace, annulation,
                      if (frais != null) ...[const SizedBox(height: AppSpacing.sm), frais],
                    ]),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.productPreviewTitle.toUpperCase(), style: AppTypography.overline),
                    const SizedBox(height: AppSpacing.xs),
                    _ApercuMarche(
                      nom: _nom.text.trim().isEmpty ? l10n.shopProductNameHint : _nom.text.trim(),
                      prix: prix,
                      plan: textePlan,
                      categorie: categorie ?? CategorieBoutique.autre,
                      photo: _photo,
                      cheminPhoto: cheminActuel,
                      surCommande: _disponibilite == DisponibiliteProduit.surCommande,
                      garantie: garantieMois == null || garantieMois == 0 ? null : l10n.productWarrantyBadge(garantieMois),
                      nomBoutique: boutique?.nom,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.md),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Material(type: MaterialType.transparency, child: enVente),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    enregistrer,
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        title: Text(widget.produit == null ? l10n.shopProductNew : l10n.shopProductEdit),
        actions: [
          if (widget.produit != null)
            IconButton(tooltip: l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: occupe ? null : _supprimer),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
          children: [
            photo, espace, nom, espace, description, espace, champPrix, espace, rythme, espace, echeances,
            const SizedBox(height: AppSpacing.sm), apercuPlan,
            const SizedBox(height: AppSpacing.lg), titreConditions, espace,
            if (champCategorie != null) ...[champCategorie, espace],
            disponibilite, espace, garantieLivraison, espace, acompte, espace, penalite,
            if (grace != null) ...[const SizedBox(height: AppSpacing.sm), grace],
            espace, annulation,
            if (frais != null) ...[const SizedBox(height: AppSpacing.sm), frais],
            espace, enVente, const SizedBox(height: AppSpacing.lg), enregistrer,
          ],
        ),
      ),
    );
  }
}

/// Le produit tel que les clients le verront sur le marché, mis à jour à
/// chaque frappe.
class _ApercuMarche extends StatelessWidget {
  const _ApercuMarche({
    required this.nom,
    required this.prix,
    required this.plan,
    required this.categorie,
    required this.photo,
    required this.cheminPhoto,
    required this.surCommande,
    required this.garantie,
    required this.nomBoutique,
  });

  final String nom;
  final int prix;
  final String plan;
  final CategorieBoutique categorie;
  final Uint8List? photo;
  final String? cheminPhoto;
  final bool surCommande;
  final String? garantie;
  final String? nomBoutique;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(color: AppColors.line),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 200,
            child: photo != null
                ? Image.memory(photo!, fit: BoxFit.cover)
                : PhotoProduit(chemin: cheminPhoto, graine: nom, categorie: categorie, taille: double.infinity, hauteur: 200, rayon: 0),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xxs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    AppPill(
                      label: surCommande ? l10n.productAvailabilityOnOrder : l10n.productAvailabilityInStock,
                      tone: surCommande ? AppTone.info : AppTone.success,
                    ),
                    if (garantie != null) AppPill(label: garantie!),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(nom, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.sectionTitle),
                if (nomBoutique != null) Text(nomBoutique!, style: AppTypography.secondary.copyWith(fontSize: 13)),
                const SizedBox(height: AppSpacing.sm),
                Text(prix > 0 ? formatAmount(prix) : '—', style: AppTypography.amount.copyWith(fontSize: 24, fontWeight: FontWeight.w700)),
                Text(plan, style: AppTypography.secondary.copyWith(color: AppColors.indigo, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Valeur entière réglée par − / + (jours de grâce, pourcentage de frais).
class _Compteur extends StatelessWidget {
  const _Compteur({
    required this.libelle,
    required this.valeur,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
    this.pas = 1,
  });

  final String libelle;
  final int valeur;
  final int min;
  final int max;
  final int pas;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(child: Text(libelle, style: AppTypography.body)),
        IconButton.outlined(
          tooltip: l10n.commonLess,
          onPressed: valeur > min ? () => onChanged((valeur - pas).clamp(min, max)) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 72),
          child: Text(
            format(valeur),
            textAlign: TextAlign.center,
            style: AppTypography.bodyStrong.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ),
        IconButton.outlined(
          tooltip: l10n.commonMore,
          onPressed: valeur < max ? () => onChanged((valeur + pas).clamp(min, max)) : null,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    );
  }
}
