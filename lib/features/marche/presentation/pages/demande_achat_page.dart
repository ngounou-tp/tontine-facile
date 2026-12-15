import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/partage.dart';
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';
import 'marche_page.dart' show texteCredit;

/// Fiche d'un équipement, puis demande d'achat à crédit. Une question :
/// « combien vais-je payer, et quand ? » — avant d'envoyer quoi que ce soit.
///
/// * iOS : fiche, barre collée « 6 mois · 27 500 / mois — Demander » ; la
///   demande s'ouvre en feuille (Annuler · Achat à crédit · Envoyer).
/// * Android : même fiche ; la demande est un dialogue plein écran en trois
///   étapes (Plan, Infos, Envoi).
/// * Bureau : fiche à gauche, demande et questions à droite, sans détour.
class DemandeAchatPage extends ConsumerWidget {
  const DemandeAchatPage({required this.boutiqueId, required this.produitId, super.key});

  final String boutiqueId;
  final String produitId;

  void _envoye(BuildContext context, String commandeId) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.purchaseRequestSent)));
    context.go(AppRouter.achatPath(commandeId));
  }

  Future<void> _demander(BuildContext context, Produit produit, BoutiqueMarche? boutique) async {
    Widget formulaire(_Presentation presentation) => _FormulaireDemande(
          produit: produit,
          boutique: boutique,
          presentation: presentation,
          onEnvoye: (id, contexte) => Navigator.of(contexte).pop(id),
        );
    final id = context.styleAppli == StyleAppli.android
        ? await Navigator.of(context).push<String>(
            MaterialPageRoute(fullscreenDialog: true, builder: (_) => formulaire(_Presentation.etapes)),
          )
        : await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: AppColors.canvas,
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.cardRadius))),
            builder: (_) => FractionallySizedBox(heightFactor: 0.94, child: formulaire(_Presentation.feuille)),
          );
    if (id == null || !context.mounted) return;
    _envoye(context, id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final produitsAsync = ref.watch(produitsMarcheProvider(boutiqueId));
    final boutique = ref.watch(boutiquesMarcheProvider).value?.where((b) => b.id == boutiqueId).firstOrNull;

    PageCarnet simple(Widget enfant) => PageCarnet(
          titre: l10n.marketTitle,
          retour: l10n.marketTitle,
          retourVers: AppRouter.marchePath,
          enfants: [enfant],
        );
    if (produitsAsync.hasError) return simple(ErrorView(message: messageErreurAuth(produitsAsync.error!)));
    if (!produitsAsync.hasValue) return simple(const LoadingView());
    final produit = produitsAsync.value!.where((p) => p.id == produitId).firstOrNull;
    if (produit == null) return simple(ErrorView(message: l10n.errorProductUnavailable));

    final bureau = context.styleAppli == StyleAppli.bureau;
    final categorie = produit.categorie ?? boutique?.categorie ?? CategorieBoutique.autre;
    final specs = <(String, String)>[
      (l10n.productFieldCategory, categorie.label(l10n)),
      (
        l10n.productFieldAvailability,
        produit.disponibilite == DisponibiliteProduit.enStock ? l10n.productAvailabilityInStock : l10n.productAvailabilityOnOrder,
      ),
      if (produit.garantieMois != null) (l10n.productSpecWarranty, l10n.productWarrantyValue(produit.garantieMois!)),
      if (produit.livraison != null) (l10n.productSpecDelivery, produit.livraison!),
    ];
    final fiche = <Widget>[
      PhotoProduit(
        chemin: produit.cheminPhoto,
        graine: produit.nom,
        categorie: categorie,
        taille: double.infinity,
        hauteur: bureau ? 320 : 220,
        rayon: AppSpacing.cardRadius,
      ),
      const SizedBox(height: AppSpacing.md),
      if (boutique != null) Text('${boutique.nom} · ${boutique.lieu}', style: AppTypography.secondary),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(formatAmount(produit.prix), maxLines: 1, style: AppTypography.amountXl),
      ),
      Text(texteCredit(l10n, produit), style: AppTypography.secondary.copyWith(color: AppColors.indigo)),
      const SizedBox(height: AppSpacing.md),
      _CartePlan(produit: produit),
      // Ce qu'on veut savoir avant d'acheter : catégorie, disponibilité,
      // garantie, livraison.
      ListeGroupee(
        titre: l10n.productSpecsTitle,
        retrait: AppSpacing.md,
        enfants: [
          for (final (libelle, valeur) in specs)
            LigneCarnet(
              titre: libelle,
              fin: Text(
                valeur,
                textAlign: TextAlign.end,
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valeur == l10n.productAvailabilityOnOrder ? AppColors.warningInk : AppColors.ink,
                ),
              ),
            ),
        ],
      ),
      if (produit.description?.trim() case final description? when description.isNotEmpty)
        ListeGroupee(
          titre: l10n.productDescription,
          enfants: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: bureau ? AppSpacing.lg : AppSpacing.md, vertical: AppSpacing.sm),
              child: Text(description, style: AppTypography.body),
            ),
          ],
        ),
      if (boutique != null)
        ListeGroupee(
          titre: l10n.purchaseShopContact,
          enfants: [
            LigneCarnet(
              tete: VisuelProduit(graine: boutique.nom, categorie: boutique.categorie, taille: 44),
              titre: boutique.nom,
              sousTitre: '${boutique.categories.map((c) => c.label(l10n)).join(', ')} · ${boutique.lieu} · ${l10n.productShopProducts(boutique.nombreProduits)}',
              onTap: () => context.push(AppRouter.boutiqueMarchePath(boutique.id)),
            ),
          ],
        ),
    ];
    final questions = boutique == null ? null : _Questions(produit: produit, boutique: boutique);

    if (bureau) {
      return PageCarnet(
        titre: produit.nom,
        surtitre: '${l10n.marketTitle} / ${categorie.label(l10n)}',
        retour: l10n.marketTitle,
        retourVers: AppRouter.marchePath,
        enfants: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: fiche)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FormulaireDemande(
                      produit: produit,
                      boutique: boutique,
                      presentation: _Presentation.enLigne,
                      onEnvoye: (id, _) => _envoye(context, id),
                    ),
                    ?questions,
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    }

    return PageCarnet(
      titre: produit.nom,
      retour: l10n.marketTitle,
      retourVers: AppRouter.marchePath,
      basDePage: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_duree(l10n, produit), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_parPeriode(l10n, produit), maxLines: 1, style: AppTypography.amount.copyWith(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: BoutonCarnet(libelle: l10n.productAsk, onPressed: () => _demander(context, produit, boutique)),
          ),
        ],
      ),
      enfants: [...fiche, ?questions],
    );
  }
}

String _duree(AppLocalizations l10n, Produit p) =>
    p.periodicite == PeriodiciteAchat.mensuelle ? l10n.productPlanMonths(p.echeances) : l10n.productPlanWeeks(p.echeances);

String _parPeriode(AppLocalizations l10n, Produit p) => p.periodicite == PeriodiciteAchat.mensuelle
    ? l10n.productPerMonthShort(formatNumber(p.montantEcheance))
    : l10n.productPerWeekShort(formatNumber(p.montantEcheance));

/// Carte blanche du carnet : bordée au bureau, posée sur le fond ailleurs.
class _Carte extends StatelessWidget {
  const _Carte({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bureau = context.styleAppli == StyleAppli.bureau;
    // Un Material (pas une DecoratedBox) : la case à cocher y dessine son
    // effet d'encre.
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: bureau ? const BorderSide(color: AppColors.line) : BorderSide.none,
      ),
      child: Padding(padding: EdgeInsets.all(bureau ? AppSpacing.lg : AppSpacing.md), child: child),
    );
  }
}

/// Le plan de la boutique : durée, échéance, premières dates, protection.
class _CartePlan extends StatelessWidget {
  const _CartePlan({required this.produit});

  final Produit produit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = calculerPlan(
      total: produit.prix,
      echeances: produit.echeances,
      periodicite: produit.periodicite,
      premiere: DateUtils.dateOnly(DateTime.now()),
      paye: 0,
      acompte: produit.conditions.acompte,
    );
    final decalage = produit.conditions.acompte > 0 ? 1 : 0;
    final regulier = produit.periodicite.plan(l10n, produit.echeances, formatAmount(produit.montantEcheance));
    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.purchaseSchedulePreview, style: AppTypography.label),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(_parPeriode(l10n, produit), maxLines: 1, style: AppTypography.amount.copyWith(fontSize: 24, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(_duree(l10n, produit), style: AppTypography.secondary),
            ],
          ),
          if (produit.conditions.acompte > 0)
            Text(l10n.planWithDeposit(formatAmount(produit.conditions.acompte), regulier), style: AppTypography.secondary),
          const Divider(height: AppSpacing.lg),
          for (final (i, e) in plan.take(3).indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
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
                      style: AppTypography.secondary.copyWith(color: AppColors.ink, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                ],
              ),
            ),
          if (plan.length > 3) Text(l10n.purchaseMoreInstallments(plan.length - 3), style: AppTypography.micro),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.productPlanSetByShop(formatAmount(produit.prix)), style: AppTypography.micro),
          const SizedBox(height: AppSpacing.sm),
          const BandeauSequestre(compact: true),
        ],
      ),
    );
  }
}

/// « Poser une question » : la question part dans WhatsApp, déjà écrite,
/// vers le numéro de la boutique (pas de messagerie interne à simuler).
class _Questions extends StatelessWidget {
  const _Questions({required this.produit, required this.boutique});

  final Produit produit;
  final BoutiqueMarche boutique;

  Future<void> _ouvrir(BuildContext context, String message) async {
    final ouvert = await ouvrirWhatsApp(message: message, telephone: boutique.telephone);
    if (ouvert || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.productQuestionNoWhatsapp(boutique.telephone))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    final sujets = [
      (Icons.inventory_2_outlined, l10n.productQuestionAvailability, l10n.productQuestionMessageAvailability(produit.nom)),
      (Icons.local_shipping_outlined, l10n.productQuestionDelivery, l10n.productQuestionMessageDelivery(produit.nom)),
      (Icons.sell_outlined, l10n.productQuestionPrice, l10n.productQuestionMessagePrice(produit.nom)),
    ];
    return ListeGroupee(
      titre: l10n.productQuestionTitle,
      enfants: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            bureau ? AppSpacing.lg : AppSpacing.md,
            bureau ? 0 : AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.productQuestionHint, style: AppTypography.secondary),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final (icone, libelle, message) in sujets)
                    ActionChip(
                      avatar: Icon(icone, size: 18, color: AppColors.indigo),
                      label: Text(libelle),
                      onPressed: () => _ouvrir(context, message),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ la demande

enum _Presentation {
  /// Bureau : panneau à droite de la fiche.
  enLigne,

  /// iOS : feuille, « Envoyer » dans la barre.
  feuille,

  /// Android : dialogue plein écran en trois étapes.
  etapes,
}

class _FormulaireDemande extends ConsumerStatefulWidget {
  const _FormulaireDemande({
    required this.produit,
    required this.boutique,
    required this.presentation,
    required this.onEnvoye,
  });

  final Produit produit;
  final BoutiqueMarche? boutique;
  final _Presentation presentation;

  /// La commande est créée : son id, et le contexte du formulaire (pour
  /// refermer la feuille qui le porte).
  final void Function(String commandeId, BuildContext contexte) onEnvoye;

  @override
  ConsumerState<_FormulaireDemande> createState() => _FormulaireDemandeState();
}

class _FormulaireDemandeState extends ConsumerState<_FormulaireDemande> {
  final _nom = TextEditingController();
  final _telephone = TextEditingController();
  final _message = TextEditingController();
  String? _erreurNom;
  String? _erreurTelephone;
  var _accepte = false;
  var _erreurConditions = false;

  /// Étape affichée (Android) : 0 plan, 1 infos, 2 envoi.
  var _etape = 0;

  Produit get _produit => widget.produit;

  @override
  void dispose() {
    _nom.dispose();
    _telephone.dispose();
    _message.dispose();
    super.dispose();
  }

  bool _validerInfos() {
    final l10n = context.l10n;
    setState(() {
      _erreurNom = _nom.text.trim().length < 2 ? l10n.purchaseNameRequired : null;
      _erreurTelephone = NumeroCameroun.lire(_telephone.text) == null ? l10n.errorInvalidPhone : null;
    });
    return _erreurNom == null && _erreurTelephone == null;
  }

  Future<void> _envoyer() async {
    final infos = _validerInfos();
    setState(() => _erreurConditions = !_accepte);
    if (!infos) {
      if (widget.presentation == _Presentation.etapes) setState(() => _etape = 1);
      return;
    }
    if (!_accepte) return;

    final messager = ScaffoldMessenger.of(context);
    try {
      final id = await ref.read(actionMarcheProvider.notifier).executer(
            (depot) => depot.demanderAchat(
              produitId: _produit.id,
              nomComplet: _nom.text,
              telephone: NumeroCameroun.lire(_telephone.text)!,
              accepterConditions: _accepte,
              message: _message.text.trim().isEmpty ? null : _message.text,
            ),
          );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      widget.onEnvoye(id, context);
    } catch (erreur) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    }
  }

  void _suivant() {
    if (_etape == 1 && !_validerInfos()) return;
    setState(() => _etape++);
  }

  // ------------------------------------------------------------- morceaux

  Widget _resume() {
    final l10n = context.l10n;
    return Row(
      children: [
        PhotoProduit(
          chemin: _produit.cheminPhoto,
          graine: _produit.nom,
          categorie: widget.boutique?.categorie ?? CategorieBoutique.autre,
          taille: 48,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_produit.nom, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong),
              Text(
                l10n.productPlanLine('${_produit.echeances} × ${formatNumber(_produit.montantEcheance)}', formatAmount(_produit.prix)),
                style: AppTypography.secondary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _infos() {
    final l10n = context.l10n;
    return [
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
    ];
  }

  List<Widget> _conditions() {
    final l10n = context.l10n;
    return [
      Text(l10n.planTermsTitle, style: AppTypography.label),
      const SizedBox(height: AppSpacing.xxs),
      CarteConditions(conditions: _produit.conditions),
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
    ];
  }

  Widget _total() {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(child: Text(l10n.productTotalToPay, style: AppTypography.body)),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(formatAmount(_produit.prix), maxLines: 1, style: AppTypography.amount),
          ),
        ),
      ],
    );
  }

  Widget _boutonEnvoyer(bool occupe) => AppButton(
        label: context.l10n.purchaseSendRequest,
        icon: Icons.send_rounded,
        busy: occupe,
        onPressed: occupe ? null : _envoyer,
      );

  Widget _note() => Text(context.l10n.productNoChargeWithdraw, style: AppTypography.micro, textAlign: TextAlign.center);

  // ----------------------------------------------------------- présentations

  @override
  Widget build(BuildContext context) {
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return switch (widget.presentation) {
      _Presentation.enLigne => _enLigne(occupe),
      _Presentation.feuille => _feuille(occupe),
      _Presentation.etapes => _etapes(occupe),
    };
  }

  Widget _enLigne(bool occupe) {
    final l10n = context.l10n;
    return _Carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.productRequestTitle, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          _resume(),
          const Divider(height: AppSpacing.xl),
          ..._infos(),
          const SizedBox(height: AppSpacing.xs),
          ..._conditions(),
          const Divider(height: AppSpacing.lg),
          _total(),
          const SizedBox(height: AppSpacing.md),
          _boutonEnvoyer(occupe),
          const SizedBox(height: AppSpacing.xs),
          _note(),
        ],
      ),
    );
  }

  Widget _feuille(bool occupe) {
    final l10n = context.l10n;
    final barre = AppTypography.body.copyWith(fontSize: 17, color: AppColors.indigo);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 56,
            child: Row(
              children: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel, style: barre, maxLines: 1, overflow: TextOverflow.ellipsis)),
                Expanded(
                  child: Text(
                    l10n.productCreditTitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong.copyWith(fontSize: 17),
                  ),
                ),
                TextButton(
                  onPressed: occupe ? null : _envoyer,
                  child: Text(l10n.productSend, style: barre.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
              children: [
                _Carte(child: _resume()),
                const SizedBox(height: AppSpacing.lg),
                _Carte(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [Text(l10n.purchaseYourDetails, style: AppTypography.label), const SizedBox(height: AppSpacing.sm), ..._infos()],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _Carte(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [..._conditions(), const Divider(height: AppSpacing.lg), _total()])),
                const SizedBox(height: AppSpacing.md),
                _note(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _etapes(bool occupe) {
    final l10n = context.l10n;
    final contenu = switch (_etape) {
      0 => [_CartePlan(produit: _produit)],
      1 => _infos(),
      _ => [
          _Carte(child: _resume()),
          const SizedBox(height: AppSpacing.lg),
          ..._conditions(),
          const Divider(height: AppSpacing.lg),
          _total(),
          const SizedBox(height: AppSpacing.sm),
          _note(),
        ],
    };
    return PopScope(
      // Le retour système remonte d'une étape avant de fermer.
      canPop: _etape == 0,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte) setState(() => _etape--);
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        appBar: AppBar(
          backgroundColor: AppColors.canvas,
          leading: IconButton(
            tooltip: l10n.commonCancel,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          titleSpacing: 0,
          title: Text(l10n.productCreditTitle, style: AppTypography.screenTitle.copyWith(fontWeight: FontWeight.w600)),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
            child: _etape < 2
                ? AppButton(label: l10n.commonNext, icon: Icons.arrow_forward_rounded, iconEnFin: true, onPressed: _suivant)
                : _boutonEnvoyer(occupe),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _IndicateurEtapes(
              libelles: [l10n.productStepPlan, l10n.productStepInfo, l10n.productStepSend],
              etape: _etape,
              onRevenir: (i) => setState(() => _etape = i),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xl),
                children: contenu,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Plan — Infos — Envoi : les étapes passées se touchent pour y revenir.
class _IndicateurEtapes extends StatelessWidget {
  const _IndicateurEtapes({required this.libelles, required this.etape, required this.onRevenir});

  final List<String> libelles;
  final int etape;
  final ValueChanged<int> onRevenir;

  @override
  Widget build(BuildContext context) {
    Widget pas(int i) {
      final fait = i < etape;
      final courant = i == etape;
      final couleur = fait ? AppColors.success : (courant ? AppColors.indigo : AppColors.slate);
      final rond = AnimatedContainer(
        duration: AppMotion.fast,
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fait || courant ? couleur : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: couleur, width: 1.5),
        ),
        child: fait
            ? const Icon(Icons.check_rounded, size: 16, color: AppColors.surface)
            : Text('${i + 1}', style: AppTypography.micro.copyWith(color: courant ? AppColors.surface : couleur, fontWeight: FontWeight.w700)),
      );
      final contenu = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          rond,
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              libelles[i],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.label.copyWith(color: courant ? AppColors.ink : AppColors.slate, fontWeight: courant ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
        ],
      );
      return Semantics(
        selected: courant,
        button: fait,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.xs),
          onTap: fait ? () => onRevenir(i) : null,
          child: Padding(padding: const EdgeInsets.all(AppSpacing.xxs), child: contenu),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          // Chaque étape a sa part de largeur : un libellé trop long (texte
          // agrandi, petit écran) se coupe au lieu de déborder.
          for (var i = 0; i < libelles.length; i++) ...[
            if (i > 0)
              Container(
                width: AppSpacing.md,
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                color: i <= etape ? AppColors.success : AppColors.line,
              ),
            Expanded(child: Align(alignment: Alignment.centerLeft, child: pas(i))),
          ],
        ],
      ),
    );
  }
}
