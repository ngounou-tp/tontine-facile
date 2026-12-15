import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../domain/enums/mode_parts.dart';
import '../../../../domain/enums/regle_penalite.dart';
import '../../../../domain/value_objects/regle_periodicite.dart';
import '../../../../shared/widgets/assistant.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../application/creation_tontine_controller.dart';
import '../widgets/mode_parts_selector.dart';
import '../widgets/penalite_field.dart';
import '../widgets/periodicite_field.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';

List<String> _titresEtapes(AppLocalizations l10n) => [
      l10n.createStepGroup,
      l10n.createStepFrequency,
      l10n.createStepPenalty,
      l10n.createStepShares,
      l10n.createStepConfirm,
    ];

const _nombreEtapes = 5;

/// Assistant de création de tontine, en 5 étapes : nom du groupe, montant et
/// première échéance ; périodicité ; pénalité et délai de grâce ; mode de
/// répartition des parts ; confirmation.
///
/// On circule librement d'une étape à l'autre ([AssistantCreation]) ; la
/// tontine ne se crée qu'une fois toutes les étapes correctes.
///
/// À la création, [CreationTontineController.creerTontine] délègue à
/// `InscriptionService.creerTontinePourAdmin`, qui crée la tontine, le
/// membre de l'administratrice, son invitation auto-réclamée et son profil
/// — voir ce service pour l'orchestration Firestore complète.
class CreerTontinePage extends ConsumerStatefulWidget {
  const CreerTontinePage({super.key});

  @override
  ConsumerState<CreerTontinePage> createState() => _CreerTontinePageState();
}

class _CreerTontinePageState extends ConsumerState<CreerTontinePage> {
  var _etape = 0;

  /// Étapes déjà quittées : leurs erreurs s'affichent.
  final _visitees = <int>{};
  var _periodiciteValide = true;

  final _nomGroupe = TextEditingController();
  final _nomAdmin = TextEditingController();
  final _montant = TextEditingController();
  final _nombreDeNoms = TextEditingController();
  DateTime? _datePremiereEcheance;

  ReglePeriodicite _periodicite = ReglePeriodicite.tousLesNJours(7);

  ReglePenalite _reglePenalite = ReglePenalite.aucune;
  int? _valeurPenalite;
  var _delaiGraceJours = 0;

  ModeParts _modeParts = ModeParts.montantFixe;

  @override
  void initState() {
    super.initState();
    // La validité des étapes suit la saisie.
    for (final champ in [_nomGroupe, _nomAdmin, _montant, _nombreDeNoms]) {
      champ.addListener(_rafraichir);
    }
  }

  void _rafraichir() => setState(() {});

  @override
  void dispose() {
    _nomGroupe.dispose();
    _nomAdmin.dispose();
    _montant.dispose();
    _nombreDeNoms.dispose();
    super.dispose();
  }

  bool get _erreursGroupe => _visitees.contains(0);
  String? get _erreurNomGroupe => _nomGroupe.text.trim().length < 2 ? context.l10n.createErrorGroupName : null;
  String? get _erreurNomAdmin => _nomAdmin.text.trim().isEmpty ? context.l10n.createErrorFullName : null;
  String? get _erreurMontant {
    final montant = int.tryParse(_montant.text);
    return montant == null || montant <= 0 ? context.l10n.createErrorAmount : null;
  }

  String? get _erreurNombreDeNoms {
    final n = int.tryParse(_nombreDeNoms.text);
    return n == null || n <= 0 ? context.l10n.createErrorNamesCount : null;
  }

  String? get _erreurDate => _datePremiereEcheance == null ? context.l10n.createErrorFirstDueDate : null;

  String? _erreurEtapeGroupe() {
    if (_nomGroupe.text.trim().length < 2) {
      return context.l10n.createErrorGroupName;
    }
    if (_nomAdmin.text.trim().isEmpty) {
      return context.l10n.createErrorFullName;
    }
    final montant = int.tryParse(_montant.text);
    if (montant == null || montant <= 0) {
      return context.l10n.createErrorAmount;
    }
    final nombreDeNoms = int.tryParse(_nombreDeNoms.text);
    if (nombreDeNoms == null || nombreDeNoms <= 0) {
      return context.l10n.createErrorNamesCount;
    }
    if (_datePremiereEcheance == null) {
      return context.l10n.createErrorFirstDueDate;
    }
    return null;
  }

  String? _erreurEtapePenalite() {
    if (_reglePenalite != ReglePenalite.aucune &&
        (_valeurPenalite == null || _valeurPenalite! <= 0)) {
      return context.l10n.createErrorPenaltyValue;
    }
    if (_delaiGraceJours < 0 || _delaiGraceJours > 30) {
      return context.l10n.createErrorGraceDays;
    }
    return null;
  }

  Future<void> _choisirDate() async {
    final maintenant = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _datePremiereEcheance ?? maintenant,
      firstDate: maintenant,
      lastDate: maintenant.add(const Duration(days: 365 * 2)),
    );
    if (date != null) setState(() => _datePremiereEcheance = date);
  }

  void _allerA(int etape) => setState(() {
        _visitees.add(_etape);
        _etape = etape;
      });

  void _quitter() => context.go(
        ref.read(sessionProvider).value?.profil == null ? AppRouter.choixPath : AppRouter.groupesPath,
      );

  Future<void> _creer() async {
    try {
      final tontineSansId = Tontine(
        id: 'ignore',
        nom: _nomGroupe.text.trim(),
        adminUid: 'ignore',
        montantParNom: int.parse(_montant.text),
        nombreDeNoms: int.parse(_nombreDeNoms.text),
        datePremiereEcheance: _datePremiereEcheance!,
        periodicite: _periodicite,
        reglePenalite: _reglePenalite,
        delaiGraceJours: _delaiGraceJours,
        valeurPenalite: _reglePenalite == ReglePenalite.aucune ? null : _valeurPenalite,
        modeParts: _modeParts,
      );

      final groupeId = await ref.read(creationTontineControllerProvider.notifier).creerTontine(
            nomCompletAdmin: _nomAdmin.text.trim(),
            tontineSansId: tontineSansId,
          );
      // La tontine vient d'être créée et choisie, mais la session et la
      // tontine courantes (suivies en direct) peuvent ne pas l'avoir encore
      // répercuté : naviguer tout de suite afficherait l'ancien groupe, ou
      // ferait rebondir le routeur sur /bienvenue (voir `AppRouter.redirect`).
      if (ref.read(currentTontineProvider).value?.id != groupeId) {
        await _attendreTontine(groupeId);
      }
      if (mounted) {
        ref.read(flashMessageProvider.notifier).set(L10n.current.createSuccess);
        context.go(AppRouter.membresPath);
      }
    } catch (error) {
      if (mounted) _message(messageErreurAuth(error));
    }
  }

  /// Attend que [currentTontineProvider] désigne la tontine [groupeId]
  /// (avec une limite raisonnable pour ne jamais bloquer indéfiniment si la
  /// propagation échoue).
  Future<void> _attendreTontine(String groupeId) async {
    final completeur = Completer<void>();
    final abonnement = ref.listenManual(currentTontineProvider, (_, next) {
      if (next.value?.id == groupeId && !completeur.isCompleted) {
        completeur.complete();
      }
    });
    try {
      await completeur.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () {},
      );
    } finally {
      abonnement.close();
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(creationTontineControllerProvider).isLoading;
    final l10n = context.l10n;
    final titres = _titresEtapes(l10n);
    final sousTitres = [
      l10n.createStepGroupSubtitle,
      l10n.createStepFrequencySubtitle,
      l10n.createStepPenaltySubtitle,
      l10n.createStepSharesSubtitle,
      l10n.createStepConfirmSubtitle,
    ];
    final valides = [_erreurEtapeGroupe() == null, _periodiciteValide, _erreurEtapePenalite() == null, true, true];
    return AssistantCreation(
      titre: l10n.createTitle,
      etapes: [
        for (var i = 0; i < _nombreEtapes; i++) EtapeAssistant(titre: titres[i], sousTitre: sousTitres[i], valide: valides[i]),
      ],
      etape: _etape,
      visitees: _visitees,
      onAllerA: _allerA,
      onQuitter: _quitter,
      contenu: _contenuEtape(),
      libelleEnvoi: l10n.createSubmit,
      iconeEnvoi: Icons.check_rounded,
      onEnvoyer: _creer,
      occupe: busy,
      apercu: _Apercu(
        nom: _nomGroupe.text.trim(),
        montant: int.tryParse(_montant.text),
        noms: int.tryParse(_nombreDeNoms.text),
        periodicite: periodiciteLabel(_periodicite, l10n),
      ),
    );
  }

  Widget _contenuEtape() {
    return switch (_etape) {
      0 => _etapeGroupe(),
      1 => PeriodiciteField(
          initialValue: _periodicite,
          onChanged: (regle) => setState(() => _periodicite = regle),
          onValide: (valide) => setState(() => _periodiciteValide = valide),
        ),
      2 => PenaliteField(
          initialValue: (
            regle: _reglePenalite,
            valeurPenalite: _valeurPenalite,
            delaiGraceJours: _delaiGraceJours,
          ),
          afficherErreurs: _visitees.contains(2),
          onChanged: (valeur) => setState(() {
            _reglePenalite = valeur.regle;
            _valeurPenalite = valeur.valeurPenalite;
            _delaiGraceJours = valeur.delaiGraceJours;
          }),
        ),
      3 => ModePartsSelector(
          value: _modeParts,
          onChanged: (mode) => setState(() => _modeParts = mode),
        ),
      _ => _etapeConfirmation(),
    };
  }

  Widget _etapeGroupe() {
    final l10n = context.l10n;
    String? erreur(String? message) => _erreursGroupe ? message : null;
    final erreurDate = erreur(_erreurDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(
          label: l10n.fieldGroupName,
          child: TextFormField(
            controller: _nomGroupe,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: l10n.fieldGroupNameHint, errorText: erreur(_erreurNomGroupe)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LabeledField(
          label: l10n.fieldYourFullName,
          child: TextFormField(
            controller: _nomAdmin,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(hintText: l10n.fieldFullNameHint, errorText: erreur(_erreurNomAdmin)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Montant et nombre de noms côte à côte quand la place le permet.
        LayoutBuilder(
          builder: (context, contraintes) {
            final montant = LabeledField(
              label: l10n.fieldAmountPerName,
              child: TextFormField(
                controller: _montant,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: l10n.fieldAmountHint,
                  suffixText: AppConstants.currency,
                  errorText: erreur(_erreurMontant),
                ),
              ),
            );
            final noms = LabeledField(
              label: l10n.fieldNamesCount,
              help: l10n.fieldNamesCountHelp,
              child: TextFormField(
                controller: _nombreDeNoms,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(hintText: '20', errorText: erreur(_erreurNombreDeNoms)),
              ),
            );
            if (contraintes.maxWidth < 480) {
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [montant, const SizedBox(height: AppSpacing.md), noms]);
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Expanded(child: montant), const SizedBox(width: AppSpacing.md), Expanded(child: noms)],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        LabeledField(
          label: l10n.fieldFirstDueDate,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
            onTap: _choisirDate,
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: erreurDate == null ? AppColors.line : AppColors.danger),
                borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, color: AppColors.slate, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _datePremiereEcheance == null ? l10n.fieldChooseDate : formatDate(_datePremiereEcheance!),
                      style: _datePremiereEcheance == null ? AppTypography.body.copyWith(color: AppColors.slate) : AppTypography.body,
                    ),
                  ),
                  const Icon(Icons.expand_more, color: AppColors.slate),
                ],
              ),
            ),
          ),
        ),
        FieldError(message: erreurDate),
      ],
    );
  }

  Widget _etapeConfirmation() {
    final l10n = context.l10n;
    final montant = int.tryParse(_montant.text);
    String? ou(bool ok, String valeur) => ok ? valeur : null;
    final lignes = <(String, String?, int)>[
      (l10n.recapGroup, ou(_erreurNomGroupe == null, _nomGroupe.text.trim()), 0),
      (l10n.recapAdmin, ou(_erreurNomAdmin == null, _nomAdmin.text.trim()), 0),
      (l10n.fieldAmountPerName, montant == null || montant <= 0 ? null : formatAmount(montant), 0),
      (l10n.fieldNamesCount, ou(_erreurNombreDeNoms == null, _nombreDeNoms.text), 0),
      (l10n.recapFirstDueDate, _datePremiereEcheance == null ? null : formatDate(_datePremiereEcheance!), 0),
      (l10n.fieldFrequency, ou(_periodiciteValide, periodiciteLabel(_periodicite, l10n)), 1),
      (l10n.recapPenalty, _reglePenalite.label(l10n), 2),
      if (_reglePenalite != ReglePenalite.aucune)
        (l10n.recapPenaltyValue, _valeurPenalite == null || _valeurPenalite! <= 0 ? null : '$_valeurPenalite', 2),
      (l10n.recapGraceDays, l10n.recapGraceDaysValue(_delaiGraceJours), 2),
      (l10n.createStepShares, _modeParts.label(l10n), 3),
    ];
    // Deux colonnes quand la carte est large : le récapitulatif tient sans
    // défiler.
    return LayoutBuilder(
      builder: (context, contraintes) {
        final colonnes = contraintes.maxWidth >= 520 ? 2 : 1;
        const espace = AppSpacing.lg;
        final largeur = (contraintes.maxWidth - espace * (colonnes - 1)) / colonnes;
        return Wrap(
          spacing: espace,
          children: [
            for (final (libelle, valeur, etape) in lignes)
              SizedBox(
                width: largeur,
                child: DecoratedBox(
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                  child: _LigneRecap(libelle: libelle, valeur: valeur, onModifier: () => _allerA(etape)),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Une ligne du récapitulatif : libellé, valeur (ou « À compléter »),
/// « Modifier » qui ramène à l'étape.
class _LigneRecap extends StatelessWidget {
  const _LigneRecap({required this.libelle, required this.valeur, required this.onModifier});

  final String libelle;
  final String? valeur;
  final VoidCallback onModifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Libellé au-dessus, valeur dessous : se lit aussi en deux colonnes.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(libelle, style: AppTypography.secondary.copyWith(fontSize: 13)),
                Text(
                  valeur ?? l10n.wizardMissing,
                  style: valeur == null
                      ? AppTypography.body.copyWith(color: AppColors.danger, fontWeight: FontWeight.w600)
                      : AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onModifier,
            style: TextButton.styleFrom(minimumSize: const Size(48, 40), padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs)),
            child: Text(l10n.commonEdit, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// Aperçu en direct (grand écran, sous les étapes) : la tontine telle
/// qu'elle se dessine — son nom, la cagnotte d'un tour, le rythme.
class _Apercu extends StatelessWidget {
  const _Apercu({required this.nom, required this.montant, required this.noms, required this.periodicite});

  final String nom;
  final int? montant;
  final int? noms;
  final String periodicite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cagnotte = montant != null && noms != null && montant! > 0 && noms! > 0 ? montant! * noms! : null;
    // Posé sur la nuit du panneau des étapes : verre clair, encre blanche.
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nom.isEmpty ? l10n.fieldGroupNameHint : nom, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: AppTypography.sectionTitle.copyWith(color: nom.isEmpty ? AppColors.onInkMuted : AppColors.surface)),
          const SizedBox(height: AppSpacing.xxs),
          Text(periodicite, style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted)),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.potTitle, style: AppTypography.micro.copyWith(color: AppColors.onInkMuted)),
          Text(cagnotte == null ? '—' : formatAmount(cagnotte), style: AppTypography.amount.copyWith(fontWeight: FontWeight.w800, color: AppColors.accent)),
          if (montant != null && noms != null && montant! > 0 && noms! > 0)
            Text('${noms!} × ${formatAmount(montant!)}', style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted)),
        ],
      ),
    );
  }
}
