import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../domain/entities/boutique.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/assistant.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/boutique_providers.dart';
import '../widgets/boutique_carte.dart';
import '../widgets/categorie_grid.dart';
import '../widgets/numero_field.dart';
import '../widgets/operateur_selector.dart';

/// Villes proposées d'un geste ; toute autre ville se tape librement.
const _villesFrequentes = ['Douala', 'Yaoundé', 'Bafoussam', 'Bamenda', 'Garoua', 'Kribi', 'Limbé'];

const _longueurMaxDescription = 280;

enum _Etape { identite, contact, versement, verification }

/// Ouverture d'une boutique, en 4 étapes courtes : identité (nom et
/// catégorie, avec aperçu en direct), contact, compte de versement
/// (facultatif) et vérification. Se termine sur un écran de succès qui
/// mène à la boutique.
///
/// Une seule question par étape, des valeurs par défaut intelligentes
/// (numéro et titulaire du versement repris du contact, opérateur deviné
/// d'après le numéro) et des erreurs affichées sous le champ concerné,
/// seulement après une première tentative.
class CreerBoutiquePage extends ConsumerStatefulWidget {
  const CreerBoutiquePage({super.key});

  @override
  ConsumerState<CreerBoutiquePage> createState() => _CreerBoutiquePageState();
}

class _CreerBoutiquePageState extends ConsumerState<CreerBoutiquePage> {
  var _etape = _Etape.identite;

  /// Étapes déjà quittées : leurs erreurs s'affichent. On circule librement
  /// ([AssistantCreation]) ; la boutique ne s'ouvre qu'une fois tout correct.
  final _tentees = <_Etape>{};

  final _nom = TextEditingController();
  final _ville = TextEditingController();
  final _telephone = TextEditingController();
  final _proprietaire = TextEditingController();
  final _description = TextEditingController();
  final _quartier = TextEditingController();
  final _numeroVersement = TextEditingController();
  final _titulaire = TextEditingController();

  /// Catégories vendues, la principale d'abord.
  final _categories = <CategorieBoutique>[];
  CategorieBoutique? get _categorie => _categories.firstOrNull;
  OperateurMobileMoney? _operateur;

  /// Vrai dès que l'opérateur est choisi à la main : la détection par
  /// préfixe ne le remplace plus.
  var _operateurManuel = false;
  var _versementPlusTard = false;

  /// Identifiant du groupe une fois la boutique ouverte : affiche le succès.
  String? _ouverte;

  @override
  void initState() {
    super.initState();
    for (final champ in [_nom, _ville, _telephone, _proprietaire, _description, _titulaire]) {
      champ.addListener(_rafraichir);
    }
  }

  void _rafraichir() => setState(() {});

  @override
  void dispose() {
    for (final champ in [_nom, _ville, _telephone, _proprietaire, _description, _numeroVersement, _titulaire, _quartier]) {
      champ.dispose();
    }
    super.dispose();
  }

  // --- Validation ----------------------------------------------------------

  NumeroCameroun? get _numeroContact => NumeroCameroun.lire(_telephone.text);
  NumeroCameroun? get _numeroPaiement => NumeroCameroun.lire(_numeroVersement.text);

  String? _erreur(_Etape etape, String? message) => _tentees.contains(etape) ? message : null;

  String? get _erreurNom => _nom.text.trim().length < 2 ? context.l10n.shopErrorName : null;
  String? get _erreurCategorie => _categorie == null ? context.l10n.shopErrorCategory : null;
  String? get _erreurVille => _ville.text.trim().length < 2 ? context.l10n.shopErrorTown : null;
  String? get _erreurTelephone => _numeroContact == null ? context.l10n.shopErrorPhone : null;
  String? get _erreurProprietaire => _proprietaire.text.trim().isEmpty ? context.l10n.createErrorFullName : null;
  String? get _erreurOperateur => _operateur == null ? context.l10n.shopErrorOperator : null;
  String? get _erreurNumeroVersement => _numeroPaiement == null ? context.l10n.shopErrorPhone : null;
  String? get _erreurTitulaire => _titulaire.text.trim().length < 2 ? context.l10n.shopErrorHolder : null;

  bool _etapeValide(_Etape etape) => switch (etape) {
    _Etape.identite => _erreurNom == null && _erreurCategorie == null,
    _Etape.contact => _erreurVille == null && _erreurTelephone == null && _erreurProprietaire == null,
    // Facultatif : complet, ou remis à plus tard.
    _Etape.versement => _versementPlusTard || _versementComplet,
    _Etape.verification => true,
  };

  bool get _versementComplet => _erreurOperateur == null && _erreurNumeroVersement == null && _erreurTitulaire == null;

  // --- Navigation ----------------------------------------------------------

  void _allerA(_Etape etape) {
    if (etape == _etape) return;
    setState(() {
      _tentees.add(_etape);
      // En quittant le contact : le versement reprend son numéro et son nom.
      if (_etape == _Etape.contact) _preparerVersement();
      // Un versement complet l'emporte sur « plus tard ».
      if (_etape == _Etape.versement && _versementComplet) _versementPlusTard = false;
      _etape = etape;
    });
  }

  /// Le plus souvent, le commerçant encaisse sur le numéro de sa boutique
  /// et à son propre nom : on le propose, il n'a qu'à confirmer.
  void _preparerVersement() {
    if (_numeroVersement.text.isEmpty && _numeroContact != null) {
      _numeroVersement.text = NumeroCamerounFormatter.grouper(_numeroContact!.chiffres);
      _detecterOperateur();
    }
    if (_titulaire.text.isEmpty) _titulaire.text = _proprietaire.text.trim();
  }

  void _detecterOperateur() {
    if (_operateurManuel) return;
    final probable = _numeroPaiement?.operateurProbable;
    if (probable != null && probable != _operateur) setState(() => _operateur = probable);
  }

  void _plusTard() {
    _allerA(_Etape.verification);
    // Après la navigation : quitter le versement (pré-rempli, donc complet)
    // annulerait sinon le choix « plus tard ».
    setState(() => _versementPlusTard = true);
  }

  void _quitter() => context.go(ref.read(sessionProvider).value?.profil == null ? AppRouter.choixPath : AppRouter.groupesPath);

  // --- Ouverture -----------------------------------------------------------

  Boutique _boutique() {
    final versement = _versementPlusTard || _operateur == null || _numeroPaiement == null
        ? null
        : CompteVersement(operateur: _operateur!, numero: _numeroPaiement!, titulaire: _titulaire.text.trim());
    final description = _description.text.trim();
    final quartier = _quartier.text.trim();
    return Boutique(
      id: '',
      nom: _nom.text.trim(),
      categorie: _categorie!,
      autresCategories: _categories.skip(1).toList(),
      ville: _ville.text.trim(),
      quartier: quartier.isEmpty ? null : quartier,
      telephoneContact: _numeroContact!,
      description: description.isEmpty ? null : description,
      versement: versement,
    );
  }

  Future<void> _ouvrir() async {
    try {
      final groupeId = await ref
          .read(creationBoutiqueControllerProvider.notifier)
          .creer(nomCompletProprietaire: _proprietaire.text.trim(), boutiqueSansId: _boutique());
      await _attendreSession(groupeId);
      if (!mounted) return;
      HapticFeedback.selectionClick();
      setState(() => _ouverte = groupeId);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  /// La session (suivie en direct) peut ne pas encore afficher la nouvelle
  /// boutique : sans cette attente, le routeur renverrait vers l'ancien
  /// groupe. Limite de 10 s pour ne jamais bloquer.
  Future<void> _attendreSession(String groupeId) async {
    bool affichee() => ref.read(sessionProvider).value?.profil?.groupeId == groupeId;
    if (affichee()) return;
    final fin = Completer<void>();
    final abonnement = ref.listenManual(sessionProvider, (_, _) {
      if (affichee() && !fin.isCompleted) fin.complete();
    });
    try {
      await fin.future.timeout(const Duration(seconds: 10), onTimeout: () {});
    } finally {
      abonnement.close();
    }
  }

  // --- Interface -----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = ref.watch(creationBoutiqueControllerProvider).isLoading;

    if (_ouverte != null) {
      return _SuccesOuverture(
        nom: _nom.text.trim(),
        categorie: _categorie,
        ville: _ville.text.trim(),
        telephone: _numeroContact,
        onContinuer: () => context.go(AppRouter.boutiquePath),
      );
    }

    return AssistantCreation(
      titre: l10n.shopCreateTitle,
      etapes: [
        EtapeAssistant(titre: l10n.shopStepIdentity, sousTitre: l10n.shopStepIdentitySubtitle, valide: _etapeValide(_Etape.identite)),
        EtapeAssistant(titre: l10n.shopStepContact, sousTitre: l10n.shopStepContactSubtitle, valide: _etapeValide(_Etape.contact)),
        EtapeAssistant(titre: l10n.shopStepPayout, sousTitre: l10n.shopStepPayoutSubtitle, valide: _etapeValide(_Etape.versement)),
        EtapeAssistant(titre: l10n.shopStepReview, sousTitre: l10n.shopStepReviewSubtitle, valide: true),
      ],
      etape: _etape.index,
      visitees: {for (final e in _tentees) e.index},
      onAllerA: (i) => _allerA(_Etape.values[i]),
      onQuitter: _quitter,
      contenu: _contenuEtape(),
      libelleEnvoi: l10n.shopSubmit,
      iconeEnvoi: Icons.storefront_outlined,
      onEnvoyer: _ouvrir,
      occupe: occupe,
      actionSecondaire: _etape == _Etape.versement
          ? AppButton(label: l10n.shopPayoutSkip, variant: AppButtonVariant.tertiary, onPressed: occupe ? null : _plusTard)
          : null,
      // La carte de la boutique, en direct, à côté du formulaire.
      apercu: BoutiqueCarte(nom: _nom.text, categorie: _categorie, ville: _ville.text, telephone: _numeroContact, contour: true),
    );
  }

  Widget _contenuEtape() => switch (_etape) {
    _Etape.identite => _etapeIdentite(),
    _Etape.contact => _etapeContact(),
    _Etape.versement => _etapeVersement(),
    _Etape.verification => _etapeVerification(),
  };

  Widget _etapeIdentite() {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: l10n.shopFieldName,
          child: TextField(
            controller: _nom,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: 80,
            buildCounter: _sansCompteur,
            decoration: InputDecoration(
              hintText: l10n.shopFieldNameHint,
              errorText: _erreur(_Etape.identite, _erreurNom),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Flexible(child: Text(l10n.shopFieldCategory, style: AppTypography.label)),
            const SizedBox(width: AppSpacing.xxs + 2),
            InfoBulle(l10n.shopCategoriesHelp, taille: 16),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        CategorieGrid.multiple(
          choisies: _categories,
          onChanged: (categorie) {
            HapticFeedback.selectionClick();
            // Choisir une catégorie ferme le clavier : la grille se voit en entier.
            FocusScope.of(context).unfocus();
            setState(() => _categories.contains(categorie) ? _categories.remove(categorie) : _categories.add(categorie));
          },
        ),
        FieldError(message: _erreur(_Etape.identite, _erreurCategorie)),
      ],
    );
  }

  Widget _etapeContact() {
    final l10n = context.l10n;
    final ville = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: l10n.shopFieldTown,
          child: TextField(
            controller: _ville,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.addressCity],
            decoration: InputDecoration(
              hintText: l10n.shopFieldTownHint,
              errorText: _erreur(_Etape.contact, _erreurVille),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final ville in _villesFrequentes)
              _PastilleChoix(
                label: ville,
                choisie: _ville.text.trim() == ville,
                onTap: () {
                  HapticFeedback.selectionClick();
                  _ville.text = ville;
                },
              ),
          ],
        ),
      ],
    );
    final quartier = LabeledField(
      label: l10n.shopFieldNeighborhood,
      child: TextField(
        controller: _quartier,
        maxLength: 60,
        buildCounter: _sansCompteur,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(hintText: l10n.shopFieldNeighborhoodHint),
      ),
    );
    final telephone = LabeledField(
      label: l10n.shopFieldContactPhone,
      help: l10n.shopFieldContactPhoneHelp,
      child: NumeroField(controller: _telephone, errorText: _erreur(_Etape.contact, _erreurTelephone)),
    );
    final proprietaire = LabeledField(
      label: l10n.fieldYourFullName,
      child: TextField(
        controller: _proprietaire,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
        decoration: InputDecoration(
          hintText: l10n.fieldFullNameHint,
          errorText: _erreur(_Etape.contact, _erreurProprietaire),
        ),
      ),
    );
    final description = LabeledField(
      label: l10n.shopFieldDescription,
      child: TextField(
        controller: _description,
        minLines: 2,
        maxLines: 4,
        maxLength: _longueurMaxDescription,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l10n.shopFieldDescriptionHint),
      ),
    );
    // Carte large (ordinateur) : les champs vont par deux, l'étape tient
    // sans défiler. Étroite : l'un sous l'autre.
    return LayoutBuilder(
      builder: (context, contraintes) {
        Widget paire(Widget a, Widget b) => contraintes.maxWidth >= 480
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Expanded(child: a), const SizedBox(width: AppSpacing.md), Expanded(child: b)],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [a, const SizedBox(height: AppSpacing.md), b]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            paire(ville, quartier),
            const SizedBox(height: AppSpacing.md),
            paire(telephone, proprietaire),
            const SizedBox(height: AppSpacing.md),
            description,
          ],
        );
      },
    );
  }

  Widget _etapeVersement() {
    final l10n = context.l10n;
    final detecte = _numeroPaiement?.operateurProbable;
    final contact = _numeroContact;
    final autreQueContact = contact != null && _numeroPaiement?.chiffres != contact.chiffres;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        FieldError(message: _erreur(_Etape.versement, _erreurOperateur)),
        const SizedBox(height: AppSpacing.lg),
        LabeledField(
          label: l10n.shopFieldPayoutPhone,
          child: NumeroField(
            controller: _numeroVersement,
            errorText: _erreur(_Etape.versement, _erreurNumeroVersement),
            onChanged: (_) {
              setState(() {});
              _detecterOperateur();
            },
          ),
        ),
        _IndiceOperateur(
          message: detecte != null && detecte == _operateur && !_operateurManuel
              ? l10n.shopOperatorDetected(detecte.label(l10n))
              : null,
        ),
        if (autreQueContact)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                _numeroVersement.text = NumeroCamerounFormatter.grouper(contact.chiffres);
                setState(() {});
                _detecterOperateur();
              },
              icon: const Icon(Icons.call_outlined, size: 18),
              label: Text(l10n.shopUseContactPhone, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        LabeledField(
          label: l10n.shopFieldHolder,
          help: l10n.shopFieldHolderHelp,
          child: TextField(
            controller: _titulaire,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(errorText: _erreur(_Etape.versement, _erreurTitulaire)),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _NoteSecurite(texte: l10n.shopPayoutSecurity),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.shopPayoutSkipHint, style: AppTypography.secondary, textAlign: TextAlign.center),
      ],
    );
  }

  Widget _etapeVerification() {
    final l10n = context.l10n;
    final telephone = _numeroContact;
    final complet = _versementComplet && !_versementPlusTard;
    String? si(bool ok, String valeur) => ok ? valeur : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Au téléphone, l'aperçu de la boutique se montre ici (sur grand
        // écran, il est déjà à côté du formulaire).
        if (!context.disposition.aPlusieursColonnes) ...[
          FadeSlideIn(
            index: 0,
            child: BoutiqueCarte(nom: _nom.text, categorie: _categorie, ville: _ville.text, telephone: telephone, etiquette: l10n.roleOwner),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        _LigneRecap(
          libelle: l10n.shopFieldName,
          valeur: si(_etapeValide(_Etape.identite), '${_nom.text.trim()}\n${_categories.map((c) => c.label(l10n)).join(' · ')}'),
          onModifier: () => _allerA(_Etape.identite),
        ),
        const Divider(),
        _LigneRecap(
          libelle: l10n.shopHomeContact,
          valeur: si(
            _erreurVille == null && telephone != null,
            '${[if (_quartier.text.trim().isNotEmpty) _quartier.text.trim(), _ville.text.trim()].join(' · ')}\n+237 ${telephone?.affiche ?? ''}',
          ),
          onModifier: () => _allerA(_Etape.contact),
        ),
        const Divider(),
        _LigneRecap(
          libelle: l10n.roleOwner,
          valeur: si(_erreurProprietaire == null, _proprietaire.text.trim()),
          onModifier: () => _allerA(_Etape.contact),
        ),
        const Divider(),
        _LigneRecap(
          libelle: l10n.payoutTitle,
          valeur: complet
              ? '${_operateur!.label(l10n)}\n${_numeroPaiement!.masque} · ${_titulaire.text.trim()}'
              : (_versementPlusTard ? l10n.shopReviewPayoutLater : null),
          attention: _versementPlusTard,
          pastille: complet ? _operateur : null,
          onModifier: () => _allerA(_Etape.versement),
        ),
      ],
    );
  }

  static Widget? _sansCompteur(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;
}

/// Contenu centré et borné en largeur (tablette, web) : une ligne de
/// formulaire ne s'étire jamais sur tout l'écran.
class _Centre extends StatelessWidget {
  const _Centre({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: child),
    );
  }
}

/// Barre d'actions collée en bas, séparée du contenu par un filet : le
/// bouton principal reste au même endroit d'une étape à l'autre, sous le
/// pouce.
class _BarreActions extends StatelessWidget {
  const _BarreActions({required this.principal});

  final Widget principal;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
        child: _Centre(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [principal],
          ),
        ),
      ),
    );
  }
}

class _PastilleChoix extends StatelessWidget {
  const _PastilleChoix({required this.label, required this.choisie, required this.onTap});

  final String label;
  final bool choisie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duree = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.fast;
    return Semantics(
      button: true,
      selected: choisie,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: duree,
            curve: AppMotion.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
            decoration: BoxDecoration(
              color: choisie ? AppColors.ink : AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: choisie ? AppColors.ink : AppColors.line),
            ),
            child: Text(
              label,
              style: AppTypography.secondary.copyWith(
                color: choisie ? AppColors.surface : AppColors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « MTN MoMo reconnu d'après le numéro » : confirme le choix fait pour
/// l'utilisateur, en vert discret, sans lui demander d'agir.
class _IndiceOperateur extends StatelessWidget {
  const _IndiceOperateur({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final duree = MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.fast;
    return AnimatedSize(
      duration: duree,
      curve: AppMotion.easeOut,
      alignment: Alignment.topLeft,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                  const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: Text(message!, style: AppTypography.micro.copyWith(color: AppColors.success)),
                  ),
                ],
              ),
            ),
    );
  }
}

class _NoteSecurite extends StatelessWidget {
  const _NoteSecurite({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.indigo.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline, size: 18, color: AppColors.indigo),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(texte, style: AppTypography.secondary.copyWith(color: AppColors.ink)),
          ),
        ],
      ),
    );
  }
}

class _LigneRecap extends StatelessWidget {
  const _LigneRecap({
    required this.libelle,
    required this.valeur,
    required this.onModifier,
    this.attention = false,
    this.pastille,
  });

  final String libelle;

  /// `null` : à compléter.
  final String? valeur;
  final VoidCallback onModifier;
  final bool attention;
  final OperateurMobileMoney? pastille;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(libelle, style: AppTypography.micro),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (pastille != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 6, right: AppSpacing.xs),
                        child: OperateurPastille(operateur: pastille!),
                      ),
                    ],
                    Expanded(
                      child: Text(
                        valeur ?? context.l10n.wizardMissing,
                        style: valeur == null
                            ? AppTypography.body.copyWith(color: AppColors.danger, fontWeight: FontWeight.w600)
                            : attention
                                ? AppTypography.body.copyWith(color: AppColors.warningInk)
                                : AppTypography.body,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onModifier,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 40),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            ),
            child: Text(context.l10n.commonEdit, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Écran de succès : un moment rare, donc le seul endroit du parcours qui
/// prend le temps d'une entrée en cascade (Things 3 : la complétion se
/// savoure).
class _SuccesOuverture extends StatelessWidget {
  const _SuccesOuverture({
    required this.nom,
    required this.categorie,
    required this.ville,
    required this.telephone,
    required this.onContinuer,
  });

  final String nom;
  final CategorieBoutique? categorie;
  final String ville;
  final NumeroCameroun? telephone;
  final VoidCallback onContinuer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte) onContinuer();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _Centre(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.xl),
                        FadeSlideIn(
                          index: 0,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check_rounded, color: AppColors.success, size: 36),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FadeSlideIn(index: 1, child: Text(l10n.shopSuccessTitle, style: AppTypography.pageTitle)),
                        const SizedBox(height: AppSpacing.xs),
                        FadeSlideIn(index: 2, child: Text(l10n.shopSuccessMessage(nom), style: AppTypography.body)),
                        const SizedBox(height: AppSpacing.xl),
                        FadeSlideIn(
                          index: 3,
                          child: BoutiqueCarte(
                            nom: nom,
                            categorie: categorie,
                            ville: ville,
                            telephone: telephone,
                            etiquette: l10n.roleOwner,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _BarreActions(
                principal: AppButton(
                  label: l10n.shopSuccessCta,
                  icon: Icons.arrow_forward,
                  variant: AppButtonVariant.accent,
                  onPressed: onContinuer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
