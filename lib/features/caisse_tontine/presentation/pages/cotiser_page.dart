import 'dart:async';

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
import '../../../../domain/entities/caisse_tontine.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/bandeau_mode_paiement.dart';
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../../boutique/presentation/widgets/operateur_selector.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../espace_membre/application/espace_membre_providers.dart';
import '../../application/caisse_providers.dart';

enum _Etape { saisie, attente, lent, reussi, echoue }

/// Payer sa part du tour par Mobile Money, en trois temps visibles :
/// le numéro, la validation sur le téléphone (suivie en direct), la
/// cotisation validée d'office. Le serveur inscrit la cotisation dès que
/// l'opérateur confirme : l'accueil, l'échéancier et la cagnotte la
/// montrent aussitôt.
class CotiserPage extends ConsumerStatefulWidget {
  const CotiserPage({required this.nomId, super.key});

  final String nomId;

  /// Intervalle entre deux vérifications pendant la validation.
  static const intervalleSuivi = Duration(seconds: 3);

  /// Au-delà, on cesse de vérifier : la cotisation apparaîtra d'elle-même
  /// (réconciliation du serveur).
  static const dureeSuivi = Duration(minutes: 3);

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
  var _etape = _Etape.saisie;

  /// Ce qui a été payé, figé au lancement (la situation du tour change dès
  /// que la cotisation est inscrite).
  int _montantPaye = 0;
  int? _positionTour;
  NumeroCameroun? _numeroPaye;
  Timer? _suivi;
  DateTime? _debutSuivi;
  var _verification = false;

  @override
  void dispose() {
    _suivi?.cancel();
    _montant.dispose();
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _payer({required String tourId, required int position, required int reste}) async {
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
      _montantPaye = montant!;
      _positionTour = position;
      _numeroPaye = telephone;
      if (resultat.enAttente) {
        _suivre();
      } else {
        _reussi();
      }
    } catch (e) {
      if (!mounted) return;
      final code = e is DonneesInvalidesException ? e.details : null;
      setState(() {
        if (code != null) _cle = const Uuid().v4();
        _erreur = code == 'provider_not_configured' ? l10n.contribMobileMoneyUnavailable : messageErreurAuth(e);
        if (code == 'payment_declined') _etape = _Etape.echoue;
      });
    }
  }

  /// Le payeur valide sur son téléphone : on demande au serveur, toutes les
  /// quelques secondes, si l'opérateur a confirmé.
  void _suivre() {
    _suivi?.cancel();
    _debutSuivi = DateTime.now();
    setState(() => _etape = _Etape.attente);
    _suivi = Timer.periodic(CotiserPage.intervalleSuivi, (_) => _verifier());
  }

  Future<void> _verifier() async {
    if (_verification || !mounted) return;
    _verification = true;
    try {
      final statut = await ref.read(caisseTontineRepositoryProvider).suivrePaiement(_cle);
      if (!mounted) return;
      switch (statut) {
        case StatutSuiviPaiement.reussi:
          _reussi();
        case StatutSuiviPaiement.echoue:
          _suivi?.cancel();
          setState(() => _etape = _Etape.echoue);
        case StatutSuiviPaiement.enCours:
          if (DateTime.now().difference(_debutSuivi!) > CotiserPage.dureeSuivi) {
            _suivi?.cancel();
            setState(() => _etape = _Etape.lent);
          }
      }
    } catch (_) {
      // Réseau coupé un instant : on réessaie au prochain tour.
    } finally {
      _verification = false;
    }
  }

  void _reussi() {
    _suivi?.cancel();
    HapticFeedback.mediumImpact();
    // Les flux se mettent à jour d'eux-mêmes ; on force la relecture pour ne
    // rien laisser de périmé à l'écran.
    ref.invalidate(cotisationsProvider);
    ref.invalidate(cagnottesProvider);
    setState(() => _etape = _Etape.reussi);
  }

  void _recommencer() {
    setState(() {
      _cle = const Uuid().v4();
      _etape = _Etape.saisie;
      _erreur = null;
    });
  }

  void _fermer() => context.canPop() ? context.pop() : context.go(AppRouter.espaceMembrePath);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final corps = switch (_etape) {
      _Etape.saisie => _saisie(context),
      _Etape.attente => _Attente(
          operateur: _operateur,
          montant: _montantPaye,
          numero: _numeroPaye,
          onFermer: _fermer,
        ),
      _Etape.lent => _Issue(
          icone: Icons.schedule_rounded,
          couleur: AppColors.warningInk,
          fond: AppColors.accentSoft,
          titre: l10n.paySlowTitle,
          texte: l10n.paySlowBody,
          principal: (l10n.payCheckAgain, _suivre),
          secondaire: (l10n.payDone, _fermer),
        ),
      _Etape.reussi => _Issue(
          icone: Icons.check_rounded,
          couleur: AppColors.surface,
          fond: AppColors.success,
          titre: l10n.paySuccessTitle,
          montant: _montantPaye,
          texte: l10n.paySuccessBody(_positionTour ?? 0),
          principal: (l10n.payDone, _fermer),
        ),
      _Etape.echoue => _Issue(
          icone: Icons.close_rounded,
          couleur: AppColors.surface,
          fond: AppColors.danger,
          titre: l10n.payFailedTitle,
          texte: l10n.payFailedBody,
          principal: (l10n.payRetry, _recommencer),
          secondaire: (l10n.payDeclareInstead, () => context.push('${AppRouter.espaceMembrePath}/declarer/${widget.nomId}')),
        ),
    };
    // Revenir en arrière pendant la validation ne perd rien : le serveur
    // suit le paiement et inscrit la cotisation dès la confirmation.
    return Scaffold(
      appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.contribPayMobileMoney)),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: AppMotion.medium,
          switchInCurve: AppMotion.easeOut,
          switchOutCurve: AppMotion.easeOut,
          child: KeyedSubtree(key: ValueKey(_etape), child: corps),
        ),
      ),
    );
  }

  Widget _saisie(BuildContext context) {
    final l10n = context.l10n;
    final tour = ref.watch(tourActuelProvider);
    final situation = ref.watch(mesSituationsTourActuelProvider).where((s) => s.nom.id == widget.nomId).firstOrNull;
    final occupe = ref.watch(actionCaisseProvider).isLoading;
    if (tour == null || situation == null) return ErrorView(message: l10n.contribNothingToPay);
    final reste = situation.montantDu - situation.montantVerse;
    if (reste <= 0) return ErrorView(message: l10n.contribNothingToPay);
    if (!_initialise) {
      _initialise = true;
      _montant.text = '$reste';
    }
    final montant = int.tryParse(_montant.text) ?? 0;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xl),
          children: [
            _Part(
              titre: l10n.payHeroLabel(tour.position),
              nom: situation.nom.libelle,
              reste: reste,
              detail: situation.montantVerse > 0 ? l10n.payAlreadyPaid(formatAmount(situation.montantVerse), formatAmount(situation.montantDu)) : null,
            ),
            const SizedBox(height: AppSpacing.md),
            _Etapes(etapes: [l10n.payStepNumber, l10n.payStepApprove, l10n.payStepDone]),
            const SizedBox(height: AppSpacing.lg),
            LabeledField(
              label: l10n.purchaseAmount,
              child: TextField(
                controller: _montant,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTypography.amountXl.copyWith(fontSize: 26),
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
              label: montant > 0 ? l10n.payButton(formatAmount(montant)) : l10n.purchasePayNow,
              icon: Icons.lock_outline_rounded,
              busy: occupe,
              onPressed: occupe ? null : () => _payer(tourId: tour.id, position: tour.position, reste: reste),
            ),
            const SizedBox(height: AppSpacing.xs),
            Center(
              child: TextButton(
                onPressed: () => context.push('${AppRouter.espaceMembrePath}/declarer/${widget.nomId}'),
                child: Text(l10n.payDeclareInstead, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La part à payer : le chiffre le plus gros de l'écran.
class _Part extends StatelessWidget {
  const _Part({required this.titre, required this.nom, required this.reste, this.detail});

  final String titre;
  final String nom;
  final int reste;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + AppSpacing.xxs),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppSpacing.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: AppTypography.label.copyWith(color: AppColors.onInkMuted)),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(formatAmount(reste), style: AppTypography.amountXl.copyWith(color: AppColors.surface)),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            detail == null ? nom : '$nom · $detail',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.secondary.copyWith(color: AppColors.onInkMuted),
          ),
        ],
      ),
    );
  }
}

/// Les trois temps du paiement, numérotés : on sait ce qui va se passer.
class _Etapes extends StatelessWidget {
  const _Etapes({required this.etapes});

  final List<String> etapes;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < etapes.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: i == 0 ? AppColors.ink : AppColors.sand,
                  child: Text(
                    '${i + 1}',
                    style: AppTypography.label.copyWith(color: i == 0 ? AppColors.surface : AppColors.ink, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs + 2),
                Text(
                  etapes[i],
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: AppTypography.micro.copyWith(color: AppColors.ink, height: 1.25),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Validation sur le téléphone : ce que l'opérateur demande, et l'état
/// suivi en direct.
class _Attente extends StatelessWidget {
  const _Attente({required this.operateur, required this.montant, required this.numero, required this.onFermer});

  final OperateurMobileMoney? operateur;
  final int montant;
  final NumeroCameroun? numero;
  final VoidCallback onFermer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = operateur == OperateurMobileMoney.orange ? '#150*50#' : '*126#';
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.indigo, backgroundColor: AppColors.indigoSoft)),
                    Icon(Icons.phone_iphone_rounded, size: 44, color: AppColors.ink),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.payWaitTitle, textAlign: TextAlign.center, style: AppTypography.screenTitle),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.payWaitBody(
                  operateur?.label(l10n) ?? l10n.operatorMtn,
                  formatAmount(montant),
                  numero?.affiche ?? '',
                ),
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.slate),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xxs),
                decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.controlRadius)),
                child: Row(
                  children: [
                    const Icon(Icons.dialpad_rounded, color: AppColors.warningInk, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(l10n.payWaitHint(code), style: AppTypography.secondary.copyWith(color: AppColors.ink))),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.payWaitLive, style: AppTypography.label.copyWith(color: AppColors.indigo)),
              const SizedBox(height: AppSpacing.lg),
              TextButton(onPressed: onFermer, child: Text(l10n.payWaitClose, textAlign: TextAlign.center)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fin du parcours : réussi, refusé, ou toujours en attente.
class _Issue extends StatelessWidget {
  const _Issue({
    required this.icone,
    required this.couleur,
    required this.fond,
    required this.titre,
    required this.texte,
    required this.principal,
    this.secondaire,
    this.montant,
  });

  final IconData icone;
  final Color couleur;
  final Color fond;
  final String titre;
  final String texte;
  final int? montant;
  final (String, VoidCallback) principal;
  final (String, VoidCallback)? secondaire;

  @override
  Widget build(BuildContext context) {
    final reduit = MediaQuery.disableAnimationsOf(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Entrée de la pastille : un moment rare, une légère mise à
              // l'échelle depuis 0,9 (jamais depuis 0).
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduit ? 1 : 0.9, end: 1),
                  duration: AppMotion.medium,
                  curve: AppMotion.easeOut,
                  builder: (_, echelle, enfant) => Transform.scale(scale: echelle, child: enfant),
                  child: CircleAvatar(radius: 40, backgroundColor: fond, child: Icon(icone, size: 44, color: couleur)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(titre, textAlign: TextAlign.center, style: AppTypography.screenTitle),
              if (montant != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(formatAmount(montant!), textAlign: TextAlign.center, style: AppTypography.amountXl),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(texte, textAlign: TextAlign.center, style: AppTypography.body.copyWith(color: AppColors.slate)),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: principal.$1, onPressed: principal.$2),
              if (secondaire != null) ...[
                const SizedBox(height: AppSpacing.xs),
                TextButton(onPressed: secondaire!.$2, child: Text(secondaire!.$1, textAlign: TextAlign.center)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
