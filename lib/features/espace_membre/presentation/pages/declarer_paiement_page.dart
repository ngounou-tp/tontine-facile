import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../cotisations/application/declaration_controller.dart';
import '../../../cotisations/presentation/widgets/preuve_picker.dart';
import '../../../membres/application/membres_providers.dart';
import '../../../tontine/application/tontine_providers.dart';
import '../../../tontine/presentation/widgets/accueil_carnet.dart' show beneficiaireDuTour;
import '../../application/espace_membre_providers.dart';

/// « Déclarer un versement » : le membre dit ce qu'il a payé, quand, et
/// joint la capture du SMS. Rien ne compte tant qu'un membre du bureau n'a
/// pas validé ([DeclarationController]).
///
/// * iOS : barre « Annuler · Déclarer un versement · Envoyer », comme une
///   feuille de saisie.
/// * Android (et ordinateur) : dialogue plein écran, croix à gauche, bouton
///   « Envoyer la déclaration » collé en bas.
class DeclarerPaiementPage extends ConsumerStatefulWidget {
  const DeclarerPaiementPage({required this.nomId, super.key});

  final String nomId;

  @override
  ConsumerState<DeclarerPaiementPage> createState() => _DeclarerPaiementPageState();
}

class _DeclarerPaiementPageState extends ConsumerState<DeclarerPaiementPage> {
  final _montant = TextEditingController();
  var _datePaiement = DateTime.now();
  Uint8List? _preuve;

  /// Erreur liée au montant : affichée sous le champ montant.
  String? _erreur;

  /// Erreur liée à la preuve ou à l'envoi : affichée sous la preuve, et non
  /// sous le montant (qui laisserait croire que c'est lui le problème).
  String? _erreurEnvoi;
  var _initialise = false;

  @override
  void dispose() {
    _montant.dispose();
    super.dispose();
  }

  void _fermer() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRouter.espaceMembrePath);
    }
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _datePaiement,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _datePaiement = date);
  }

  Future<void> _soumettre(String tontineId, SituationNomTourActuel situation, Tour tour) async {
    final l10n = context.l10n;
    final montant = int.tryParse(_montant.text);
    if (montant == null || montant <= 0) {
      setState(() => _erreur = l10n.declareInvalidAmount);
      return;
    }
    if (montant > situation.montantDu - situation.montantVerse) {
      setState(() => _erreur = l10n.declareAmountExceedsRemaining);
      return;
    }
    if (_preuve == null) {
      setState(() {
        _erreur = null;
        _erreurEnvoi = l10n.declareProofRequired;
      });
      return;
    }
    setState(() {
      _erreur = null;
      _erreurEnvoi = null;
    });

    try {
      await ref.read(declarationControllerProvider.notifier).declarerPaiement(
            tontineId: tontineId,
            tour: tour,
            nom: situation.nom,
            membreId: ref.read(membreCourantProvider)!.id,
            montantDeclare: montant,
            datePaiement: _datePaiement,
            preuveBytes: _preuve!,
          );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      ref.read(flashMessageProvider.notifier).set(l10n.declareSent);
      _fermer();
    } catch (error) {
      if (mounted) setState(() => _erreurEnvoi = messageErreurAuth(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tour = ref.watch(tourActuelProvider);
    final situations = ref.watch(mesSituationsTourActuelProvider);
    final busy = ref.watch(declarationControllerProvider).isLoading;
    final tontineId = ref.watch(currentTontineIdProvider);
    final groupe = ref.watch(tontineProvider).value?.nom;
    final noms = ref.watch(nomsProvider).value ?? const <Nom>[];
    final membres = ref.watch(membresProvider).value ?? const <Membre>[];
    final situation = situations.where((s) => s.nom.id == widget.nomId).firstOrNull;

    final pret = tour != null && situation != null && tontineId != null;
    final VoidCallback? envoyer = pret && !busy ? () => _soumettre(tontineId, situation, tour) : null;

    final Widget corps;
    if (!pret) {
      corps = situations.isEmpty && tour == null ? const LoadingView() : ErrorView(message: l10n.declareNotAllowed);
    } else {
      if (!_initialise) {
        _montant.text = '${situation.montantDu - situation.montantVerse}';
        _initialise = true;
      }
      corps = ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
        children: [
          _montantCarte(situation),
          ListeGroupee(
            retrait: AppSpacing.md,
            enfants: [
              if (groupe != null) _ligne(l10n.declareGroup, groupe),
              _ligne(l10n.declareTurn, l10n.declareTurnValue(tour.position, beneficiaireDuTour(tour, noms, membres, l10n))),
              // Un membre qui tient plusieurs noms doit savoir lequel il déclare.
              if (situations.length > 1) _ligne(l10n.declareNameRow, situation.nom.libelle),
              LigneCarnet(
                titre: l10n.contribPaymentDate,
                fin: Text(formatDate(_datePaiement), textAlign: TextAlign.end, style: AppTypography.body.copyWith(color: AppColors.indigo)),
                onTap: _choisirDate,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PreuvePicker(
            value: _preuve,
            obligatoire: true,
            onChanged: (valeur) => setState(() {
              _preuve = valeur;
              if (valeur != null) _erreurEnvoi = null;
            }),
          ),
          AnimatedSize(
            duration: AppMotion.medium,
            curve: AppMotion.easeOut,
            child: _erreurEnvoi == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline, size: 18, color: AppColors.danger),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: Text(_erreurEnvoi!, style: AppTypography.secondary.copyWith(color: AppColors.danger))),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.verified_user_outlined, size: 18, color: AppColors.slate),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.declareValidationNote, style: AppTypography.secondary)),
            ],
          ),
        ],
      );
    }

    final lecture = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: corps),
    );

    if (context.styleAppli == StyleAppli.ios) {
      final barre = AppTypography.body.copyWith(fontSize: 17, color: AppColors.indigo);
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    TextButton(onPressed: _fermer, child: Text(l10n.commonCancel, style: barre, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Expanded(
                      child: Text(
                        l10n.declarePaymentTitle,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyStrong.copyWith(fontSize: 17),
                      ),
                    ),
                    TextButton(
                      onPressed: envoyer,
                      child: Text(l10n.declareSendShort, style: barre.copyWith(fontWeight: FontWeight.w700, color: envoyer == null ? AppColors.slate : null), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.line),
              Expanded(child: lecture),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(tooltip: l10n.commonCancel, icon: const Icon(Icons.close_rounded), onPressed: _fermer),
        titleSpacing: 0,
        title: Text(l10n.declarePaymentTitle, style: AppTypography.screenTitle.copyWith(fontWeight: FontWeight.w600)),
      ),
      bottomNavigationBar: pret
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
                child: Align(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: AppButton(label: l10n.declareSubmit, variant: AppButtonVariant.accent, busy: busy, onPressed: envoyer),
                  ),
                ),
              ),
            )
          : null,
      body: lecture,
    );
  }

  Widget _ligne(String titre, String valeur) => LigneCarnet(
        titre: titre,
        fin: Text(valeur, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: AppTypography.secondary.copyWith(fontSize: 15)),
      );

  /// Le montant, gros : c'est la seule chose à vérifier d'un coup d'œil.
  Widget _montantCarte(SituationNomTourActuel situation) {
    final l10n = context.l10n;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.contribAmountPaid, style: AppTypography.label),
            TextFormField(
              controller: _montant,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.amountXl,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                suffixText: AppConstants.currency,
                suffixStyle: AppTypography.bodyStrong.copyWith(color: AppColors.slate),
                errorText: _erreur,
              ),
              onChanged: (_) {
                if (_erreur != null) setState(() => _erreur = null);
              },
            ),
            Text(
              l10n.declareRemaining(formatAmount(situation.montantDu - situation.montantVerse)),
              style: AppTypography.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
