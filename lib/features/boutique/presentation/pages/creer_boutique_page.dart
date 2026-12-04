import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../domain/entities/boutique.dart';
import '../../../../domain/enums/categorie_boutique.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/step_header.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/boutique_providers.dart';
import '../widgets/boutique_carte.dart';
import '../widgets/categorie_grid.dart';
import '../widgets/numero_field.dart';
import '../widgets/operateur_selector.dart';
import '../../../../shared/widgets/aurora.dart';

/// Villes proposées d'un geste ; toute autre ville se tape librement.
const _villesFrequentes = ['Douala', 'Yaoundé', 'Bafoussam', 'Bamenda', 'Garoua', 'Kribi', 'Limbé'];

const _nombreEtapes = 4;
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

  /// +1 en avançant, -1 en revenant : le contenu glisse dans le sens du
  /// parcours.
  var _sens = 1;

  /// Étapes où l'on a déjà tenté de continuer : leurs erreurs s'affichent.
  final _tentees = <_Etape>{};

  final _nom = TextEditingController();
  final _ville = TextEditingController();
  final _telephone = TextEditingController();
  final _proprietaire = TextEditingController();
  final _description = TextEditingController();
  final _numeroVersement = TextEditingController();
  final _titulaire = TextEditingController();

  CategorieBoutique? _categorie;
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
    for (final champ in [_nom, _ville, _telephone, _proprietaire, _description, _numeroVersement, _titulaire]) {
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
    _Etape.versement => _erreurOperateur == null && _erreurNumeroVersement == null && _erreurTitulaire == null,
    _Etape.verification => true,
  };

  // --- Navigation ----------------------------------------------------------

  void _allerA(_Etape etape) {
    FocusScope.of(context).unfocus();
    setState(() {
      _sens = etape.index >= _etape.index ? 1 : -1;
      _etape = etape;
    });
  }

  Future<void> _continuer() async {
    if (_etape == _Etape.verification) {
      await _ouvrir();
      return;
    }
    if (!_etapeValide(_etape)) {
      setState(() => _tentees.add(_etape));
      HapticFeedback.selectionClick();
      return;
    }
    if (_etape == _Etape.contact) _preparerVersement();
    if (_etape == _Etape.versement) _versementPlusTard = false;
    _allerA(_Etape.values[_etape.index + 1]);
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
    _versementPlusTard = true;
    _allerA(_Etape.verification);
  }

  void _retour() {
    if (_etape == _Etape.identite) {
      context.go(ref.read(sessionProvider).value?.profil == null ? AppRouter.choixPath : AppRouter.groupesPath);
      return;
    }
    // Depuis la vérification, « retour » ramène là où l'on était vraiment :
    // l'étape versement a pu être passée.
    _allerA(_Etape.values[_etape.index - 1]);
  }

  // --- Ouverture -----------------------------------------------------------

  Boutique _boutique() {
    final versement = _versementPlusTard || _operateur == null || _numeroPaiement == null
        ? null
        : CompteVersement(operateur: _operateur!, numero: _numeroPaiement!, titulaire: _titulaire.text.trim());
    final description = _description.text.trim();
    return Boutique(
      id: '',
      nom: _nom.text.trim(),
      categorie: _categorie!,
      ville: _ville.text.trim(),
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte && !occupe) _retour();
      },
      child: Scaffold(
        appBar: AppBar(
          flexibleSpace: const AuroraEnTete(),
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: _etape == _Etape.identite ? l10n.commonBack : l10n.createPreviousStep,
            onPressed: occupe ? null : _retour,
          ),
          title: Text(l10n.shopCreateTitle),
        ),
        body: SafeArea(
          child: Column(
            children: [
              _Centre(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
                  // Seule la jauge reste fixe : le titre défile avec l'étape,
                  // pour laisser la place au formulaire sur un petit écran.
                  child: StepProgress(etape: _etape.index, total: _nombreEtapes),
                ),
              ),
              Expanded(child: _contenuAnime()),
              _BarreActions(
                principal: AppButton(
                  label: _etape == _Etape.verification ? l10n.shopSubmit : l10n.commonNext,
                  icon: _etape == _Etape.verification ? Icons.storefront_outlined : null,
                  variant: AppButtonVariant.accent,
                  busy: occupe,
                  onPressed: _continuer,
                ),
                secondaire: _etape == _Etape.versement
                    ? AppButton(label: l10n.shopPayoutSkip, variant: AppButtonVariant.tertiary, onPressed: _plusTard)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contenuAnime() {
    final reduire = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduire ? Duration.zero : AppMotion.medium,
      switchInCurve: AppMotion.easeOut,
      switchOutCurve: AppMotion.easeOut,
      transitionBuilder: (enfant, animation) {
        final entrant = enfant.key == ValueKey(_etape);
        // L'étape qui arrive vient du côté où l'on va ; celle qui part s'efface
        // vers le côté d'où l'on vient. Petit décalage : on suit, on ne voyage pas.
        final depart = Offset(0.06 * _sens * (entrant ? 1 : -1), 0);
        return FadeTransition(
          opacity: animation,
          child: reduire
              ? enfant
              : SlideTransition(
                  position: Tween(begin: depart, end: Offset.zero).animate(animation),
                  child: enfant,
                ),
        );
      },
      layoutBuilder: (courant, precedents) =>
          Stack(fit: StackFit.expand, children: [...precedents, ?courant]),
      child: KeyedSubtree(
        key: ValueKey(_etape),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
          child: _Centre(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_titreEtape(), const SizedBox(height: AppSpacing.lg), _contenuEtape()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _titreEtape() {
    final l10n = context.l10n;
    final (titre, sousTitre) = switch (_etape) {
      _Etape.identite => (l10n.shopStepIdentity, l10n.shopStepIdentitySubtitle),
      _Etape.contact => (l10n.shopStepContact, l10n.shopStepContactSubtitle),
      _Etape.versement => (l10n.shopStepPayout, l10n.shopStepPayoutSubtitle),
      _Etape.verification => (l10n.shopStepReview, l10n.shopStepReviewSubtitle),
    };
    return StepTitle(etape: _etape.index, total: _nombreEtapes, titre: titre, sousTitre: sousTitre);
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
        BoutiqueCarte(nom: _nom.text, categorie: _categorie, ville: _ville.text),
        const SizedBox(height: AppSpacing.lg),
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
        Text(l10n.shopFieldCategory, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        CategorieGrid(
          valeur: _categorie,
          onChanged: (categorie) {
            HapticFeedback.selectionClick();
            setState(() => _categorie = categorie);
          },
        ),
        FieldError(message: _erreur(_Etape.identite, _erreurCategorie)),
      ],
    );
  }

  Widget _etapeContact() {
    final l10n = context.l10n;
    return Column(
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
        const SizedBox(height: AppSpacing.lg),
        LabeledField(
          label: l10n.shopFieldContactPhone,
          help: l10n.shopFieldContactPhoneHelp,
          child: NumeroField(controller: _telephone, errorText: _erreur(_Etape.contact, _erreurTelephone)),
        ),
        const SizedBox(height: AppSpacing.lg),
        LabeledField(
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
        ),
        const SizedBox(height: AppSpacing.lg),
        LabeledField(
          label: l10n.shopFieldDescription,
          child: TextField(
            controller: _description,
            minLines: 2,
            maxLines: 4,
            maxLength: _longueurMaxDescription,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l10n.shopFieldDescriptionHint),
          ),
        ),
      ],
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
              label: Text(l10n.shopUseContactPhone),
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
    final boutique = _boutique();
    final versement = boutique.versement;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeSlideIn(
          index: 0,
          child: BoutiqueCarte(
            nom: boutique.nom,
            categorie: boutique.categorie,
            ville: boutique.ville,
            telephone: boutique.telephoneContact,
            etiquette: l10n.roleOwner,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FadeSlideIn(
          index: 1,
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Column(
              children: [
                _LigneRecap(
                  libelle: l10n.shopFieldName,
                  valeur: '${boutique.nom} · ${boutique.categorie.label(l10n)}',
                  onModifier: () => _allerA(_Etape.identite),
                ),
                const Divider(),
                _LigneRecap(
                  libelle: l10n.shopHomeContact,
                  valeur: '${boutique.ville}\n+237 ${boutique.telephoneContact.affiche}',
                  onModifier: () => _allerA(_Etape.contact),
                ),
                const Divider(),
                _LigneRecap(
                  libelle: l10n.roleOwner,
                  valeur: _proprietaire.text.trim(),
                  onModifier: () => _allerA(_Etape.contact),
                ),
                const Divider(),
                _LigneRecap(
                  libelle: l10n.payoutTitle,
                  valeur: versement == null
                      ? l10n.shopReviewPayoutLater
                      : '${versement.operateur.label(l10n)}\n${versement.numero.masque} · ${versement.titulaire}',
                  attention: versement == null,
                  pastille: versement?.operateur,
                  onModifier: () => _allerA(_Etape.versement),
                ),
              ],
            ),
          ),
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
  const _BarreActions({required this.principal, this.secondaire});

  final Widget principal;
  final Widget? secondaire;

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
            children: [principal, ?secondaire],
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
              color: choisie ? AppColors.indigo : AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: choisie ? AppColors.indigo : AppColors.line),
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
  final String valeur;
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
                        valeur,
                        style: attention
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
            child: Text(context.l10n.commonEdit),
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
