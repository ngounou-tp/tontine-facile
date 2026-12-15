import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../core/utils/amount_formatter.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../domain/enums/mode_parts.dart';
import '../../../../domain/enums/regle_penalite.dart';
import '../../../../domain/value_objects/regle_periodicite.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../application/modification_tontine_controller.dart';
import '../../application/tontine_providers.dart';
import '../widgets/mode_parts_selector.dart';
import '../widgets/penalite_field.dart';
import '../widgets/periodicite_field.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/carnet.dart';

/// Formulaire de modification de la tontine courante : tous les champs
/// restent modifiables tant qu'aucun tour n'a démarré ([toursProvider]).
/// Dès que le premier tour est en cours, la tontine entière passe en
/// lecture seule — modifier quoi que ce soit (montant, nombre de noms,
/// pénalité, fréquence, répartition des parts) invaliderait les montants
/// dus et les tours déjà calculés.
class ModifierTontinePage extends ConsumerStatefulWidget {
  const ModifierTontinePage({super.key});

  @override
  ConsumerState<ModifierTontinePage> createState() => _ModifierTontinePageState();
}

class _ModifierTontinePageState extends ConsumerState<ModifierTontinePage> {
  final _nom = TextEditingController();
  final _montant = TextEditingController();
  final _nombreDeNoms = TextEditingController();
  var _reglePenalite = ReglePenalite.aucune;
  int? _valeurPenalite;
  var _delaiGraceJours = 0;
  var _periodicite = ReglePeriodicite.tousLesNJours(7);
  var _modeParts = ModeParts.montantFixe;
  var _initialise = false;

  @override
  void dispose() {
    _nom.dispose();
    _montant.dispose();
    _nombreDeNoms.dispose();
    super.dispose();
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  String? _erreur(int nomsExistants) {
    if (_nom.text.trim().length < 2) {
      return context.l10n.createErrorGroupName;
    }
    final montant = int.tryParse(_montant.text);
    if (montant == null || montant <= 0) {
      return context.l10n.createErrorAmount;
    }
    final nombreDeNoms = int.tryParse(_nombreDeNoms.text);
    if (nombreDeNoms == null || nombreDeNoms <= 0) {
      return context.l10n.createErrorNamesCount;
    }
    if (nombreDeNoms < nomsExistants) {
      return context.l10n.editErrorNamesBelowExisting(nomsExistants);
    }
    if (_reglePenalite != ReglePenalite.aucune &&
        (_valeurPenalite == null || _valeurPenalite! <= 0)) {
      return context.l10n.createErrorPenaltyValue;
    }
    if (_delaiGraceJours < 0 || _delaiGraceJours > 30) {
      return context.l10n.createErrorGraceDays;
    }
    return null;
  }

  Future<void> _enregistrer(Tontine tontine, int nomsExistants) async {
    final erreur = _erreur(nomsExistants);
    if (erreur != null) {
      _message(erreur);
      return;
    }
    final misAJour = Tontine(
      id: tontine.id,
      nom: _nom.text.trim(),
      adminUid: tontine.adminUid,
      montantParNom: int.parse(_montant.text),
      nombreDeNoms: int.parse(_nombreDeNoms.text),
      datePremiereEcheance: tontine.datePremiereEcheance,
      periodicite: _periodicite,
      reglePenalite: _reglePenalite,
      delaiGraceJours: _delaiGraceJours,
      valeurPenalite: _reglePenalite == ReglePenalite.aucune ? null : _valeurPenalite,
      modeParts: _modeParts,
    );
    try {
      await ref.read(modificationTontineControllerProvider.notifier).modifierTontine(misAJour);
      if (mounted) {
        ref.read(flashMessageProvider.notifier).set(L10n.current.editSuccess);
        context.go(AppRouter.reglagesPath);
      }
    } catch (error) {
      if (mounted) _message(messageErreurAuth(error));
    }
  }

  @override
  void initState() {
    super.initState();
    // L'aperçu suit la saisie.
    for (final c in [_montant, _nombreDeNoms]) {
      c.addListener(() => setState(() {}));
    }
  }

  void _changerNombre(int delta) {
    final actuel = int.tryParse(_nombreDeNoms.text) ?? 0;
    final suivant = (actuel + delta).clamp(1, 999);
    _nombreDeNoms.text = '$suivant';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    final tontineAsync = ref.watch(tontineProvider);
    final noms = ref.watch(nomsProvider).value ?? const [];
    final tours = ref.watch(toursProvider).value ?? const [];
    final tontineDemarree = tours.isNotEmpty;
    final isAdmin = ref.watch(isAdminProvider);
    final lectureSeule = tontineDemarree || !isAdmin;
    final busy = ref.watch(modificationTontineControllerProvider).isLoading;
    final titre = isAdmin ? l10n.editTitleAdmin : l10n.editTitleMember;

    PageCarnet simple(Widget enfant) => PageCarnet(
          titre: titre,
          retour: bureau ? null : l10n.navSettings,
          retourVers: AppRouter.reglagesPath,
          enfants: [enfant],
        );
    if (tontineAsync.hasError) {
      return simple(ErrorView(message: l10n.errorLoadTontine, onRetry: () => ref.invalidate(tontineProvider)));
    }
    if (!tontineAsync.hasValue) return simple(const LoadingView());
    final tontine = tontineAsync.value;
    if (tontine == null) return simple(ErrorView(message: l10n.errorNoTontine));

    if (!_initialise) {
      _nom.text = tontine.nom;
      _montant.text = '${tontine.montantParNom}';
      _nombreDeNoms.text = '${tontine.nombreDeNoms}';
      _reglePenalite = tontine.reglePenalite;
      _valeurPenalite = tontine.valeurPenalite;
      _delaiGraceJours = tontine.delaiGraceJours;
      _periodicite = tontine.periodicite;
      _modeParts = tontine.modeParts;
      _initialise = true;
    }

    final apercu = lectureSeule
        ? _Apercu(montant: tontine.montantParNom, nombre: tontine.nombreDeNoms, periodicite: tontine.periodicite)
        : _Apercu(
            montant: int.tryParse(_montant.text) ?? 0,
            nombre: int.tryParse(_nombreDeNoms.text) ?? 0,
            periodicite: _periodicite,
          );
    VoidCallback? enregistrer = busy ? null : () => _enregistrer(tontine, noms.length);

    final formulaire = lectureSeule
        ? <Widget>[
            _ResumeFige(
              tontine: tontine,
              libellePeriodicite: periodiciteLabel(tontine.periodicite, l10n),
              figeeParDemarrage: tontineDemarree,
            ),
          ]
        : <Widget>[
            _Section(
              titre: l10n.tontineSectionIdentity,
              enfants: [
                TextFormField(
                  controller: _nom,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.fieldGroupName, hintText: l10n.fieldGroupNameHint),
                ),
              ],
            ),
            _Section(
              titre: l10n.tontineSectionContribution,
              enfants: [
                TextFormField(
                  controller: _montant,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    label: _LibelleInfo(l10n.fieldAmountPerName, l10n.tontineAmountHelp),
                    suffixText: AppConstants.currency,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _nombreDeNoms,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(label: _LibelleInfo(l10n.fieldNamesCount, l10n.tontineNamesHelp)),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.outlined(
                      tooltip: l10n.tontineFewerName,
                      onPressed: () => _changerNombre(-1),
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    IconButton.outlined(
                      tooltip: l10n.tontineMoreName,
                      onPressed: () => _changerNombre(1),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ],
            ),
            _Section(
              titre: l10n.tontineSectionFrequency,
              enfants: [
                PeriodiciteField(
                  initialValue: _periodicite,
                  onChanged: (valeur) => setState(() => _periodicite = valeur),
                ),
              ],
            ),
            _Section(
              titre: l10n.tontineSectionPenalty,
              enfants: [
                PenaliteField(
                  initialValue: (
                    regle: _reglePenalite,
                    valeurPenalite: _valeurPenalite,
                    delaiGraceJours: _delaiGraceJours,
                  ),
                  onChanged: (valeur) {
                    _reglePenalite = valeur.regle;
                    _valeurPenalite = valeur.valeurPenalite;
                    _delaiGraceJours = valeur.delaiGraceJours;
                  },
                ),
              ],
            ),
            _Section(
              titre: l10n.createStepShares,
              enfants: [
                ModePartsSelector(
                  value: _modeParts,
                  onChanged: (valeur) => setState(() => _modeParts = valeur),
                ),
              ],
            ),
          ];

    if (bureau) {
      return PageCarnet(
        titre: titre,
        surtitre: l10n.navSettings,
        titreInfo: l10n.tontineSettingsIntro,
        retourVers: AppRouter.reglagesPath,
        actions: [
          ActionCarnet(libelle: l10n.commonCancel, icone: Icons.close_rounded, onTap: () => context.go(AppRouter.reglagesPath)),
          if (!lectureSeule) ActionCarnet(libelle: l10n.editSave, icone: Icons.check_rounded, principale: true, onTap: enregistrer),
        ],
        enfants: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: formulaire)),
              const SizedBox(width: AppSpacing.lg),
              Expanded(flex: 2, child: Padding(padding: const EdgeInsets.only(top: AppSpacing.md), child: apercu)),
            ],
          ),
        ],
      );
    }

    return PageCarnet(
      titre: titre,
      retour: l10n.navSettings,
      retourVers: AppRouter.reglagesPath,
      basDePage: lectureSeule ? null : BoutonCarnet(libelle: l10n.editSave, icone: Icons.check_rounded, onPressed: enregistrer),
      enfants: [apercu, ...formulaire],
    );
  }
}

/// Bloc du formulaire : un titre, des champs, sur une carte.
class _Section extends StatelessWidget {
  const _Section({required this.titre, required this.enfants});

  final String titre;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    final bureau = context.styleAppli == StyleAppli.bureau;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : 20),
          border: bureau ? Border.all(color: AppColors.line) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titre, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            ...enfants,
          ],
        ),
      ),
    );
  }
}

/// Ce que donnent les réglages, recalculé à chaque frappe : la cagnotte
/// d'un tour, la durée du cycle, ce que chaque nom verse au total.
class _Apercu extends StatelessWidget {
  const _Apercu({required this.montant, required this.nombre, required this.periodicite});

  final int montant;
  final int nombre;
  final ReglePeriodicite periodicite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cagnotte = montant * nombre;
    return CarteNuit(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.tontinePreviewTitle.toUpperCase(),
            style: AppTypography.micro.copyWith(color: AppColors.onInkMuted, letterSpacing: 0.8, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.tontinePotPerTurn, style: AppTypography.onBrand),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatAmount(cagnotte),
              style: AppTypography.amountXl.copyWith(color: AppColors.surface, fontSize: 36, fontWeight: FontWeight.w800, letterSpacing: -1),
            ),
          ),
          Text(l10n.tontinePotFormula(formatNumber(montant), nombre), style: AppTypography.onBrand),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: TuileNuit(
                  libelle: l10n.tontineCycleLength,
                  valeur: l10n.tontineCycleValue(nombre, periodiciteLabel(periodicite, l10n)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: TuileNuit(libelle: l10n.tontineTotalPerName, valeur: formatAmount(cagnotte))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Résumé en lecture seule de toute la tontine, affiché dès que le premier
/// tour est en cours (voir la doc de [ModifierTontinePage]) ou consulté par
/// un membre plutôt que l'administratrice — dans ce second cas, les champs
/// resteraient en théorie modifiables si le tour n'a pas démarré, mais seule
/// l'administratrice y est autorisée.
class _ResumeFige extends StatelessWidget {
  const _ResumeFige({
    required this.tontine,
    required this.libellePeriodicite,
    required this.figeeParDemarrage,
  });

  final Tontine tontine;
  final String libellePeriodicite;
  final bool figeeParDemarrage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    LigneCarnet ligne(String libelle, String valeur) => LigneCarnet(
          titre: libelle,
          fin: Text(valeur, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: AppTypography.bodyStrong),
          chevron: false,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.lock_outline, size: 18, color: AppColors.slate),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                figeeParDemarrage ? l10n.editFrozenStarted : l10n.editReadOnlyAdminOnly,
                style: AppTypography.secondary,
              ),
            ),
          ],
        ),
        ListeGroupee(
          retrait: AppSpacing.md,
          enfants: [
            ligne(l10n.fieldGroupName, tontine.nom),
            ligne(l10n.fieldAmountPerName, formatAmount(tontine.montantParNom)),
            ligne(l10n.fieldNamesCount, '${tontine.nombreDeNoms}'),
            ligne(l10n.recapPenalty, tontine.reglePenalite.label(l10n)),
            if (tontine.reglePenalite != ReglePenalite.aucune) ...[
              ligne(l10n.recapPenaltyValue, '${tontine.valeurPenalite}'),
              ligne(l10n.recapGraceDays, l10n.recapGraceDaysValue(tontine.delaiGraceJours)),
            ],
            ligne(l10n.fieldFrequency, libellePeriodicite),
            ligne(l10n.createStepShares, tontine.modeParts.label(l10n)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          figeeParDemarrage ? l10n.editFrozenExplanation : l10n.editAdminOnlyExplanation,
          style: AppTypography.secondary,
        ),
      ],
    );
  }
}


/// Libellé d'un champ avec son explication dans une ⓘ.
class _LibelleInfo extends StatelessWidget {
  const _LibelleInfo(this.libelle, this.aide);

  final String libelle;
  final String aide;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(libelle, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: AppSpacing.xxs),
          InfoBulle(aide, taille: 15),
        ],
      );
}
