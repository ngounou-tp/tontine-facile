import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../l10n/l10n.dart';
import '../layout/disposition.dart';
import 'app_button.dart';
import 'brand_backdrop.dart' show TonDeMarque;
import 'choix_deroulant.dart';
import 'fond_orbites.dart';

/// Une étape d'un [AssistantCreation].
class EtapeAssistant {
  const EtapeAssistant({required this.titre, required this.valide, this.sousTitre, this.icone});

  final String titre;
  final String? sousTitre;
  final IconData? icone;

  /// Les champs de l'étape sont corrects.
  final bool valide;
}

/// État d'une étape, tel que l'affiche la liste des étapes.
enum _Statut { courante, terminee, aCompleter, aRemplir }

/// Cadre des formulaires de création en plusieurs étapes (tontine,
/// boutique…), le même sur toutes les plateformes dans son principe :
///
/// * **On circule librement** : « Suivant », « Précédent » et chaque étape de
///   la liste mènent où l'on veut, sans bloquer. Une étape quittée avec des
///   erreurs est marquée « À compléter » et ses erreurs s'affichent.
/// * **On n'envoie qu'un formulaire complet** : le bouton d'envoi (dernière
///   étape) reste inactif tant qu'une étape est incorrecte, et une ligne dit
///   lesquelles — chacune se touche pour y aller.
///
/// * Ordinateur et web (≥ 1 024 px) : la liste des étapes à gauche (et un
///   aperçu en direct sous elle), le formulaire dans une carte centrée, ses
///   actions sous la carte. Rien n'est caché ni étiré.
/// * Téléphone et tablette : un ruban d'étapes en haut, le formulaire, la
///   barre d'actions collée en bas, sous le pouce.
class AssistantCreation extends StatelessWidget {
  const AssistantCreation({
    required this.titre,
    required this.etapes,
    required this.etape,
    required this.visitees,
    required this.onAllerA,
    required this.onQuitter,
    required this.contenu,
    required this.libelleEnvoi,
    required this.onEnvoyer,
    this.iconeEnvoi,
    this.occupe = false,
    this.actionSecondaire,
    this.apercu,
    super.key,
  });

  /// Titre du formulaire (« Créer une tontine »).
  final String titre;
  final List<EtapeAssistant> etapes;

  /// Étape affichée, à partir de 0.
  final int etape;

  /// Étapes déjà quittées : leurs erreurs se montrent.
  final Set<int> visitees;
  final ValueChanged<int> onAllerA;

  /// Quitter le formulaire (retour depuis la première étape).
  final VoidCallback onQuitter;

  /// Champs de l'étape affichée.
  final Widget contenu;
  final String libelleEnvoi;
  final IconData? iconeEnvoi;
  final VoidCallback onEnvoyer;
  final bool occupe;

  /// Action discrète de l'étape (« Ajouter plus tard »).
  final Widget? actionSecondaire;

  /// Aperçu en direct, sous la liste des étapes (grand écran).
  final Widget? apercu;

  /// Clé de la zone de défilement du formulaire (tests).
  static const cleFormulaire = ValueKey('assistant-formulaire');

  bool get _derniere => etape == etapes.length - 1;

  /// Étapes à corriger avant d'envoyer (hors la dernière, le récapitulatif).
  List<int> get _incompletes => [
        for (var i = 0; i < etapes.length; i++)
          if (!etapes[i].valide) i,
      ];

  _Statut _statut(int i) {
    if (i == etape) return _Statut.courante;
    if (visitees.contains(i)) return etapes[i].valide ? _Statut.terminee : _Statut.aCompleter;
    return _Statut.aRemplir;
  }

  void _aller(int i) {
    if (i == etape || i < 0 || i >= etapes.length) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    onAllerA(i);
  }

  void _precedent() => etape == 0 ? onQuitter() : _aller(etape - 1);

  @override
  Widget build(BuildContext context) {
    final grand = context.disposition.aPlusieursColonnes;
    final contenuAnime = _Transition(cle: etape, child: contenu);
    return PopScope(
      // Le retour système recule d'une étape avant de quitter.
      canPop: false,
      onPopInvokedWithResult: (aQuitte, _) {
        if (!aQuitte && !occupe) _precedent();
      },
      child: Scaffold(
        backgroundColor: AppColors.canvas,
        body: grand ? _grandEcran(context, contenuAnime) : _telephone(context, contenuAnime),
      ),
    );
  }

  // ------------------------------------------------------------ grand écran

  Widget _grandEcran(BuildContext context, Widget contenuAnime) {
    final l10n = context.l10n;
    final e = etapes[etape];
    // Fenêtre basse (portable) : marges resserrées, pour que l'étape tienne
    // sans défiler.
    final serre = MediaQuery.sizeOf(context).height < 950;
    return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Les étapes, et l'aperçu de ce qu'on est en train de créer, sur la
          // nuit de la marque : un dégradé discret, ses orbites à peine
          // tracées.
          SizedBox(
            width: 340,
            child: FondOrbites.sombre(
              centre: const Alignment(-1.3, 1.2),
              avecTours: false,
              child: TonDeMarque(
                clair: false,
                child: SafeArea(
                  right: false,
                  child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: occupe ? null : onQuitter,
                      style: TextButton.styleFrom(foregroundColor: AppColors.onInkMuted, padding: EdgeInsets.zero),
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: Text(l10n.commonBack, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  SizedBox(height: serre ? AppSpacing.sm : AppSpacing.md),
                  Text(
                    titre,
                    style: AppTypography.pageTitle.copyWith(fontSize: 26, height: 1.2, letterSpacing: -0.6, color: AppColors.surface),
                  ),
                  SizedBox(height: serre ? AppSpacing.lg : AppSpacing.xl),
                  Text(l10n.wizardSteps.toUpperCase(), style: AppTypography.overline.copyWith(letterSpacing: 0.6, color: AppColors.onInkMuted)),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < etapes.length; i++)
                    _LigneEtape(
                      numero: i + 1,
                      etape: etapes[i],
                      statut: _statut(i),
                      derniere: i == etapes.length - 1,
                      onTap: occupe ? null : () => _aller(i),
                    ),
                  if (apercu != null) ...[SizedBox(height: serre ? AppSpacing.lg : AppSpacing.xl), apercu!],
                ],
              ),
                  ),
                ),
              ),
            ),
          ),
          // Le formulaire : une carte centrée ; ses actions restent en bas de
          // l'écran, visibles sans défiler.
          Expanded(
            child: SafeArea(
              left: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
            child: SingleChildScrollView(
              key: cleFormulaire,
              padding: EdgeInsets.fromLTRB(AppSpacing.xxl, serre ? AppSpacing.lg : AppSpacing.xl + AppSpacing.md, AppSpacing.xxl, AppSpacing.md),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.createStepOf(etape + 1, etapes.length), style: AppTypography.label.copyWith(color: AppColors.slate)),
                      const SizedBox(height: AppSpacing.xxs),
                      Semantics(
                        header: true,
                        child: Text(e.titre, style: AppTypography.pageTitle.copyWith(fontSize: serre ? 28 : 32, height: 1.15, letterSpacing: -0.8)),
                      ),
                      if (e.sousTitre != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(e.sousTitre!, style: AppTypography.body.copyWith(color: AppColors.slate, fontSize: serre ? 15 : 16)),
                      ],
                      SizedBox(height: serre ? AppSpacing.md : AppSpacing.lg),
                      Container(
                        padding: EdgeInsets.all(serre ? AppSpacing.lg : AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppSpacing.sheetRadius - AppSpacing.xs),
                          border: Border.all(color: AppColors.line.withValues(alpha: 0.8)),
                          boxShadow: AppShadows.soft,
                        ),
                        child: contenuAnime,
                      ),
                    ],
                  ),
                ),
              ),
            ),
                  ),
                  // Barre d'actions fixe : la note de ce qui manque, puis
                  // Précédent / Suivant ou l'envoi.
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.canvas,
                      border: Border(top: BorderSide(color: AppColors.line)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: serre ? AppSpacing.sm : AppSpacing.md),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 640),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                      if (_derniere && _incompletes.isNotEmpty) ...[
                        _NoteIncomplete(etapes: etapes, incompletes: _incompletes, onAllerA: _aller),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: occupe ? null : _precedent,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.ink,
                              minimumSize: const Size(0, 52),
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                              side: const BorderSide(color: AppColors.line),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded, size: 18),
                            label: Text(etape == 0 ? l10n.commonBack : l10n.wizardPrevious, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                          const Spacer(),
                          if (actionSecondaire != null) ...[actionSecondaire!, const SizedBox(width: AppSpacing.sm)],
                          SizedBox(width: 240, child: _boutonPrincipal(context)),
                        ],
                      ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
    );
  }

  // --------------------------------------------------------------- téléphone

  Widget _telephone(BuildContext context, Widget contenuAnime) {
    final l10n = context.l10n;
    final e = etapes[etape];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxs, AppSpacing.xxs, AppSpacing.md, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: etape == 0 ? l10n.commonBack : l10n.createPreviousStep,
                  onPressed: occupe ? null : _precedent,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(titre, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.screenTitle.copyWith(fontWeight: FontWeight.w700)),
                ),
                Text('${etape + 1}/${etapes.length}', style: AppTypography.label.copyWith(color: AppColors.slate)),
              ],
            ),
          ),
        ),
        _RubanEtapes(etapes: etapes, statut: _statut, onTap: occupe ? null : _aller),
        Expanded(
          child: SingleChildScrollView(
            key: cleFormulaire,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(e.titre, style: AppTypography.pageTitle.copyWith(fontSize: 26, height: 1.2, letterSpacing: -0.6)),
                    ),
                    if (e.sousTitre != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(e.sousTitre!, style: AppTypography.secondary.copyWith(fontSize: 15)),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    contenuAnime,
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
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_derniere && _incompletes.isNotEmpty) ...[
                        _NoteIncomplete(etapes: etapes, incompletes: _incompletes, onAllerA: _aller),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Row(
                        children: [
                          if (etape > 0) ...[
                            SizedBox(
                              width: 56,
                              height: 56,
                              child: OutlinedButton(
                                onPressed: occupe ? null : _precedent,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.ink,
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(color: AppColors.line),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.md)),
                                ),
                                child: Semantics(label: l10n.wizardPrevious, child: const Icon(Icons.arrow_back_rounded)),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Expanded(child: _boutonPrincipal(context)),
                        ],
                      ),
                      ?actionSecondaire,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// « Suivant », puis à la dernière étape l'envoi — actif seulement si le
  /// formulaire entier est correct.
  Widget _boutonPrincipal(BuildContext context) {
    final l10n = context.l10n;
    if (!_derniere) {
      return AppButton(
        label: l10n.commonNext,
        icon: Icons.arrow_forward_rounded,
        iconEnFin: true,
        // Safran, comme l'envoi : une seule couleur d'action, pas de bleu vif.
        variant: AppButtonVariant.accent,
        onPressed: occupe ? null : () => _aller(etape + 1),
      );
    }
    return AppButton(
      label: libelleEnvoi,
      icon: iconeEnvoi,
      variant: AppButtonVariant.accent,
      busy: occupe,
      onPressed: occupe || _incompletes.isNotEmpty ? null : onEnvoyer,
    );
  }
}

/// Le contenu d'une étape arrive en fondu, avec un léger glissement.
class _Transition extends StatelessWidget {
  const _Transition({required this.cle, required this.child});

  final int cle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduire = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduire ? Duration.zero : AppMotion.medium,
      switchInCurve: AppMotion.easeOut,
      switchOutCurve: AppMotion.easeOut,
      layoutBuilder: (courant, precedents) => Stack(alignment: Alignment.topCenter, children: [...precedents, ?courant]),
      transitionBuilder: (enfant, animation) => FadeTransition(
        opacity: animation,
        child: reduire
            ? enfant
            : SlideTransition(
                position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(animation),
                child: enfant,
              ),
      ),
      child: KeyedSubtree(key: ValueKey(cle), child: child),
    );
  }
}

/// Pastille d'une étape : numéro, coche (terminée), point d'exclamation (à
/// compléter). Encre pour l'étape courante — pas de bleu vif.
class _Pastille extends StatelessWidget {
  const _Pastille({required this.numero, required this.statut, this.taille = 28, this.sombre = false});

  final int numero;
  final _Statut statut;
  final double taille;

  /// Sur la nuit (panneau des étapes, grand écran).
  final bool sombre;

  @override
  Widget build(BuildContext context) {
    final (fond, bord, encre) = sombre
        ? switch (statut) {
            _Statut.courante => (AppColors.surface, AppColors.surface, AppColors.ink),
            _Statut.terminee => (AppColors.success, AppColors.success, AppColors.surface),
            _Statut.aCompleter => (Colors.transparent, _dangerSurNuit, _dangerSurNuit),
            _Statut.aRemplir => (Colors.transparent, Colors.white.withValues(alpha: 0.28), AppColors.onInkMuted),
          }
        : switch (statut) {
            _Statut.courante => (AppColors.ink, AppColors.ink, AppColors.surface),
            _Statut.terminee => (AppColors.success, AppColors.success, AppColors.surface),
            _Statut.aCompleter => (AppColors.surface, AppColors.danger, AppColors.danger),
            _Statut.aRemplir => (AppColors.surface, AppColors.line, AppColors.slate),
          };
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.easeOut,
      width: taille,
      height: taille,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fond, shape: BoxShape.circle, border: Border.all(color: bord, width: 1.5)),
      child: switch (statut) {
        _Statut.terminee => Icon(Icons.check_rounded, size: taille * 0.6, color: encre),
        _Statut.aCompleter => Icon(Icons.priority_high_rounded, size: taille * 0.55, color: encre),
        _ => Text('$numero', style: AppTypography.label.copyWith(color: encre, fontWeight: FontWeight.w700, fontSize: taille * 0.45)),
      },
    );
  }
}

/// Rouge lisible sur la nuit : le rouge d'alerte, éclairci.
final _dangerSurNuit = Color.lerp(AppColors.danger, Colors.white, 0.4)!;

/// Ligne de la liste des étapes (grand écran, sur la nuit) : pastille,
/// titre, état ; un filet relie les pastilles.
class _LigneEtape extends StatefulWidget {
  const _LigneEtape({required this.numero, required this.etape, required this.statut, required this.derniere, this.onTap});

  final int numero;
  final EtapeAssistant etape;
  final _Statut statut;
  final bool derniere;
  final VoidCallback? onTap;

  @override
  State<_LigneEtape> createState() => _LigneEtapeState();
}

class _LigneEtapeState extends State<_LigneEtape> {
  var _survol = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final courante = widget.statut == _Statut.courante;
    final (etat, couleurEtat) = switch (widget.statut) {
      _Statut.courante => (null, AppColors.onInkMuted),
      _Statut.terminee => (l10n.wizardStepDone, Color.lerp(AppColors.success, Colors.white, 0.35)!),
      _Statut.aCompleter => (l10n.wizardStepToComplete, _dangerSurNuit),
      _Statut.aRemplir => (l10n.wizardStepTodo, AppColors.onInkMuted),
    };
    return Semantics(
      button: true,
      selected: courante,
      label: '${widget.numero}. ${widget.etape.titre}${etat == null ? '' : ' — $etat'}',
      child: MouseRegion(
        cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _survol = true),
        onExit: (_) => setState(() => _survol = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: ExcludeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 28,
                    child: Column(
                      children: [
                        _Pastille(numero: widget.numero, statut: widget.statut, sombre: true),
                        if (!widget.derniere)
                          Expanded(
                            child: Container(
                              width: 1.5,
                              margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                              color: widget.statut == _Statut.terminee
                                  ? AppColors.success.withValues(alpha: 0.6)
                                  : Colors.white.withValues(alpha: 0.14),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      curve: AppMotion.easeOut,
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: courante
                            ? Colors.white.withValues(alpha: 0.09)
                            : (_survol ? Colors.white.withValues(alpha: 0.05) : Colors.transparent),
                        borderRadius: BorderRadius.circular(AppSpacing.sm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.etape.titre,
                            style: AppTypography.body.copyWith(
                              fontWeight: courante ? FontWeight.w700 : FontWeight.w500,
                              color: courante ? AppColors.surface : AppColors.surface.withValues(alpha: 0.86),
                            ),
                          ),
                          if (etat != null) Text(etat, style: AppTypography.micro.copyWith(color: couleurEtat, fontWeight: FontWeight.w600)),
                          if (courante && widget.etape.sousTitre != null)
                            Text(widget.etape.sousTitre!, style: AppTypography.secondary.copyWith(fontSize: 13, color: AppColors.onInkMuted)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ruban d'étapes du téléphone : une pastille par étape, touchable, reliées
/// par un filet ; défile si elles ne tiennent pas.
class _RubanEtapes extends StatelessWidget {
  const _RubanEtapes({required this.etapes, required this.statut, required this.onTap});

  final List<EtapeAssistant> etapes;
  final _Statut Function(int) statut;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
      child: Row(
        children: [
          for (var i = 0; i < etapes.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 1.5,
                  margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                  color: statut(i - 1) == _Statut.terminee ? AppColors.success.withValues(alpha: 0.5) : AppColors.line,
                ),
              ),
            Semantics(
              button: true,
              selected: statut(i) == _Statut.courante,
              label: '${i + 1}. ${etapes[i].titre}',
              child: InkResponse(
                radius: 24,
                onTap: onTap == null ? null : () => onTap!(i),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxs),
                  child: ExcludeSemantics(child: _Pastille(numero: i + 1, statut: statut(i), taille: 30)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// « Pour continuer, complétez : Le groupe, La pénalité » — chaque étape se
/// touche pour y aller.
class _NoteIncomplete extends StatelessWidget {
  const _NoteIncomplete({required this.etapes, required this.incompletes, required this.onAllerA});

  final List<EtapeAssistant> etapes;
  final List<int> incompletes;
  final ValueChanged<int> onAllerA;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.error_outline_rounded, size: 18, color: AppColors.danger),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                Text(l10n.wizardIncompleteLead, style: AppTypography.secondary.copyWith(color: AppColors.ink)),
                for (final i in incompletes)
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => onAllerA(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: 2),
                      child: Text(
                        etapes[i].titre,
                        style: AppTypography.secondary.copyWith(
                          color: AppColors.danger,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.danger.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Choix en cartes, toutes visibles (pas de liste déroulante qui cache les
/// options) : une ou deux colonnes selon la place. Le choix courant porte un
/// filet encre et une coche — pas d'aplat bleu.
class ChoixCartes<T> extends StatelessWidget {
  const ChoixCartes({required this.options, required this.valeur, required this.onChanged, this.colonnes = 2, super.key});

  final List<({T valeur, String titre, String? texte, IconData? icone})> options;
  final T valeur;
  final ValueChanged<T> onChanged;

  /// Colonnes au plus ; moins si la largeur ne le permet pas. Des options
  /// sans explication restent côte à côte même au téléphone (tuiles
  /// compactes, icône au-dessus du titre) au lieu de s'empiler.
  final int colonnes;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, contraintes) {
        const espace = AppSpacing.sm;
        final avecTexte = options.any((o) => o.texte != null);
        final largeurMin = avecTexte ? 200.0 : 96.0;
        final possibles = ((contraintes.maxWidth + espace) / (largeurMin + espace)).floor().clamp(1, colonnes);
        final n = possibles;
        final largeur = (contraintes.maxWidth - espace * (n - 1)) / n;
        // Trop étroit pour des tuiles lisibles (libellés coupés au milieu
        // d'un mot) : un menu déroulant, à la largeur du champ.
        if (!avecTexte && ((n > 1 && largeur < 140) || (n == 1 && options.length > 2))) {
          return ChoixDeroulant<T>(options: options, valeur: valeur, onChanged: onChanged);
        }
        final compacte = !avecTexte && largeur < 170;
        return Wrap(
          spacing: espace,
          runSpacing: espace,
          children: [
            for (final o in options)
              SizedBox(
                width: largeur,
                child: _CarteChoix(
                  compacte: compacte,
                  titre: o.titre,
                  texte: o.texte,
                  icone: o.icone,
                  choisie: o.valeur == valeur,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(o.valeur);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CarteChoix extends StatelessWidget {
  const _CarteChoix({required this.titre, required this.choisie, required this.onTap, this.texte, this.icone, this.compacte = false});

  /// Tuile étroite (trois côte à côte au téléphone) : icône au-dessus,
  /// titre centré, coche en coin.
  final bool compacte;
  final String titre;
  final String? texte;
  final IconData? icone;
  final bool choisie;
  final VoidCallback onTap;

  Widget _compacte() => SizedBox(
        height: 84,
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icone != null) ...[
                      Icon(icone, size: 22, color: choisie ? AppColors.ink : AppColors.slate),
                      const SizedBox(height: AppSpacing.xxs + 2),
                    ],
                    Text(
                      titre,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(color: AppColors.ink, fontWeight: choisie ? FontWeight.w700 : FontWeight.w500, height: 1.2),
                    ),
                  ],
                ),
              ),
            ),
            if (choisie)
              const Positioned(
                top: 6,
                right: 6,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: AppColors.ink,
                  child: Icon(Icons.check_rounded, size: 11, color: AppColors.surface),
                ),
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: choisie,
      child: Material(
        color: choisie ? AppColors.canvas : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          side: BorderSide(color: choisie ? AppColors.ink : AppColors.line, width: choisie ? 1.6 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          onTap: onTap,
          child: compacte ? _compacte() : Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + AppSpacing.xxs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icone != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(icone, size: 20, color: choisie ? AppColors.ink : AppColors.slate),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titre, style: AppTypography.body.copyWith(fontWeight: FontWeight.w600)),
                      if (texte != null) ...[
                        const SizedBox(height: 2),
                        Text(texte!, style: AppTypography.secondary.copyWith(fontSize: 13)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.easeOut,
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: choisie ? AppColors.ink : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: choisie ? AppColors.ink : AppColors.line, width: 1.5),
                  ),
                  child: choisie ? const Icon(Icons.check_rounded, size: 14, color: AppColors.surface) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
