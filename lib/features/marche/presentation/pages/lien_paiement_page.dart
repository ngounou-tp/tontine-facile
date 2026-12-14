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
import '../../../../domain/entities/marche.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../../boutique/presentation/widgets/bandeau_mode_paiement.dart';
import '../../../boutique/presentation/widgets/operateur_selector.dart';
import '../../application/marche_providers.dart';
import '../widgets/marche_widgets.dart';
import 'payer_achat_page.dart' show ChoixMontants;

/// Lien de paiement envoyé par la boutique (WhatsApp) : le client, avec ou
/// sans compte, voit son plan, accepte une vente, répond à un nouveau plan
/// et paie par Mobile Money. Une seule question : « combien je dois, et
/// comment je paie ? ».
class LienPaiementPage extends ConsumerWidget {
  const LienPaiementPage({required this.jeton, super.key});

  final String jeton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lienAsync = ref.watch(commandeLienProvider(jeton));
    final connecte = ref.watch(authStateProvider.select((etat) => etat.value != null));

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const AuroraEnTete(),
        automaticallyImplyLeading: false,
        title: Text(AppConstants.appName),
        actions: [
          IconButton(
            tooltip: l10n.commonRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(commandeLienProvider(jeton)),
          ),
        ],
      ),
      body: SafeArea(
        child: lienAsync.when(
          loading: () => const LoadingView(),
          error: (erreur, _) => ErrorView(
            message: erreur is DonneesInvalidesException && erreur.details == 'order_not_found'
                ? l10n.linkNotFound
                : messageErreurAuth(erreur),
            onRetry: () => ref.invalidate(commandeLienProvider(jeton)),
          ),
          data: (lien) {
            final action = <Widget>[
              if (lien.aAccepter)
                _Acceptation(jeton: jeton, lien: lien)
              else if (lien.statut == StatutCommande.enCours) ...[
                if (lien.reechelonnement case final proposition?) ...[
                  CarteReechelonnement(
                    proposition: proposition,
                    reste: lien.reste,
                    onRepondre: (accepter) async {
                      final ok = await lancerAction(
                        context,
                        ref,
                        (depot) => depot.repondreReechelonnementLien(jeton, proposition.id, accepter: accepter),
                        succes: accepter ? l10n.rescheduleAccepted : l10n.rescheduleRefused,
                      );
                      if (ok) ref.invalidate(commandeLienProvider(jeton));
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (lien.payable > 0)
                  _Paiement(jeton: jeton, lien: lien)
                else
                  _Message(
                    icone: Icons.hourglass_top_rounded,
                    texte: lien.enCoursFournisseur > 0 ? l10n.purchaseProviderPendingHint : l10n.purchaseAllDeclared,
                  ),
              ] else
                _Message(icone: Icons.info_outline_rounded, texte: _etat(l10n, lien.statut)),
            ];
            final details = <Widget>[
              if (lien.plan.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.purchasePlanSection),
                AppCard(child: PlanPaiement(plan: lien.plan)),
              ],
              if (!lien.aAccepter) ...[
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: l10n.planTermsTitle),
                AppCard(child: CarteConditions(conditions: lien.conditions, accepteesLe: lien.conditionsAccepteesLe)),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                child: LigneContact(titre: l10n.purchaseShopContact, nom: lien.nomBoutique, telephone: lien.telephoneBoutique),
              ),
            ];
            return RefreshIndicator(
              onRefresh: () => ref.refresh(commandeLienProvider(jeton).future),
              child: LayoutBuilder(
                builder: (context, contraintes) {
                  // Téléphone : une colonne, l'action juste sous le montant.
                  if (contraintes.maxWidth < _largeurCaisse) {
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
                      children: [
                        _EnTete(lien: lien),
                        const SizedBox(height: AppSpacing.md),
                        ...action,
                        ...details,
                        const SizedBox(height: AppSpacing.md),
                        _Suivre(jeton: jeton, connecte: connecte),
                      ],
                    );
                  }
                  // Grand écran : une caisse, comme Stripe Checkout. Le
                  // récapitulatif se lit à gauche ; l'action (accepter,
                  // payer) reste à droite, à portée de souris, avec son
                  // propre défilement.
                  return Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppLayout.contentMax - 120),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xl, AppSpacing.lg, AppSpacing.xl),
                              children: [_EnTete(lien: lien), ...details],
                            ),
                          ),
                          SizedBox(
                            width: AppLayout.panelWidth + 40,
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xl, AppSpacing.xl, AppSpacing.xl),
                              children: [
                                ...action,
                                const SizedBox(height: AppSpacing.lg),
                                _Suivre(jeton: jeton, connecte: connecte),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  /// En dessous, une colonne ; au-dessus, deux (récapitulatif, caisse).
  static const _largeurCaisse = 900.0;

  static String _etat(AppLocalizations l10n, StatutCommande statut) => switch (statut) {
        StatutCommande.soldee => l10n.linkPaidOff,
        StatutCommande.livree => l10n.purchaseDeliveredTitle,
        StatutCommande.litige => l10n.purchaseDisputeTitle,
        StatutCommande.enAttente => l10n.purchasePendingTitle,
        _ => l10n.linkClosed,
      };
}

class _EnTete extends StatelessWidget {
  const _EnTete({required this.lien});

  final CommandeLien lien;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.linkGreeting(lien.nomClient), style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lien.nomProduit, style: AppTypography.sectionTitle),
                    Text(lien.nomBoutique, style: AppTypography.secondary),
                  ],
                ),
              ),
              StatutCommandePill(statut: lien.statut),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(formatAmount(lien.aAccepter ? lien.total : lien.reste), style: AppTypography.amountXl),
          Text(
            lien.aAccepter
                ? lien.periodicite.plan(l10n, lien.echeances, formatAmount(lien.montantEcheance))
                : l10n.linkRemaining,
            style: AppTypography.secondary.copyWith(color: AppColors.indigo),
          ),
          if (!lien.aAccepter) ...[
            const SizedBox(height: AppSpacing.md),
            ProgressionAchat(paye: lien.paye, du: lien.du, litige: lien.statut == StatutCommande.litige),
          ],
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icone, required this.texte});

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.indigoSoft,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: Row(
          children: [
            Icon(icone, color: AppColors.indigo),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(texte, style: AppTypography.body)),
          ],
        ),
      );
}

/// Vente proposée par la boutique : conditions, accord, acceptation.
class _Acceptation extends ConsumerStatefulWidget {
  const _Acceptation({required this.jeton, required this.lien});

  final String jeton;
  final CommandeLien lien;

  @override
  ConsumerState<_Acceptation> createState() => _AcceptationState();
}

class _AcceptationState extends ConsumerState<_Acceptation> {
  var _accepte = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.saleProposedMessage, style: AppTypography.body),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.planTermsTitle),
        AppCard(child: CarteConditions(conditions: widget.lien.conditions)),
        const SizedBox(height: AppSpacing.xs),
        CheckboxListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _accepte,
          onChanged: (v) => setState(() => _accepte = v ?? false),
          title: Text(l10n.purchaseAcceptTerms, style: AppTypography.body),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.saleAccept,
          icon: Icons.check_rounded,
          busy: occupe,
          onPressed: occupe || !_accepte
              ? null
              : () async {
                  final ok = await lancerAction(
                    context,
                    ref,
                    (depot) => depot.accepterLien(widget.jeton),
                    succes: l10n.saleAccepted,
                  );
                  if (ok) {
                    HapticFeedback.mediumImpact();
                    ref.invalidate(commandeLienProvider(widget.jeton));
                  }
                },
        ),
      ],
    );
  }
}

/// Paiement par Mobile Money depuis le lien.
class _Paiement extends ConsumerStatefulWidget {
  const _Paiement({required this.jeton, required this.lien});

  final String jeton;
  final CommandeLien lien;

  @override
  ConsumerState<_Paiement> createState() => _PaiementState();
}

class _PaiementState extends ConsumerState<_Paiement> {
  late final _montant = TextEditingController(text: '${_suggere()}');
  final _telephone = TextEditingController();
  OperateurMobileMoney? _operateur;
  String? _erreur;

  /// Une clé par tentative : un double appui ne débite pas deux fois.
  var _cle = const Uuid().v4();

  int _suggere() {
    final prochaine = widget.lien.prochaineEcheance?.reste;
    return (prochaine ?? widget.lien.payable).clamp(1, widget.lien.payable);
  }

  @override
  void dispose() {
    _montant.dispose();
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _payer() async {
    final l10n = context.l10n;
    final montant = int.tryParse(_montant.text);
    final telephone = NumeroCameroun.lire(_telephone.text);
    final max = widget.lien.payable;
    final erreur = montant == null || montant <= 0 || montant > max
        ? l10n.purchaseAmountTooHigh(formatAmount(max))
        : telephone == null
            ? l10n.errorInvalidPhone
            : _operateur == null
                ? l10n.purchaseOperatorRequired
                : null;
    setState(() => _erreur = erreur);
    if (erreur != null) return;
    final messager = ScaffoldMessenger.of(context);
    try {
      final resultat = await ref.read(actionMarcheProvider.notifier).executer(
            (depot) => depot.payerParLien(
              jeton: widget.jeton,
              montant: montant!,
              operateur: _operateur!,
              telephone: telephone!,
              cleIdempotence: _cle,
            ),
          );
      HapticFeedback.mediumImpact();
      messager.showSnackBar(
        SnackBar(
          content: Text(
            resultat.enAttente ? l10n.paymentApproveOnPhone(formatAmount(montant!)) : l10n.purchasePaidInApp(formatAmount(montant!)),
          ),
        ),
      );
      _cle = const Uuid().v4();
      ref.invalidate(commandeLienProvider(widget.jeton));
    } catch (e) {
      if (!mounted) return;
      final code = e is DonneesInvalidesException ? e.details : null;
      setState(() {
        if (code != null) _cle = const Uuid().v4();
        _erreur = code == 'provider_not_configured' ? l10n.linkPayUnavailable : messageErreurAuth(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.linkPayTitle, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.sm),
          const BandeauSequestre(compact: true),
          const SizedBox(height: AppSpacing.md),
          LabeledField(
            label: l10n.purchaseAmount,
            child: TextField(
              controller: _montant,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.amountXl.copyWith(fontSize: 28),
              decoration: const InputDecoration(suffixText: AppConstants.currency),
              onChanged: (_) => setState(() => _erreur = null),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ChoixMontants(
            montant: int.tryParse(_montant.text),
            prochaine: widget.lien.prochaineEcheance?.reste,
            solde: widget.lien.payable,
            onChoisi: (v) => setState(() => _montant.text = '$v'),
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
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.purchasePayNow,
            icon: Icons.lock_outline_rounded,
            busy: occupe,
            onPressed: occupe ? null : _payer,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.purchasePayNowFootnote, style: AppTypography.micro, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

/// Avec un compte, l'achat rejoint « Mes achats » (rappels, reçus,
/// attestation) ; sans compte, on invite à en créer un.
class _Suivre extends ConsumerWidget {
  const _Suivre({required this.jeton, required this.connecte});

  final String jeton;
  final bool connecte;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!connecte) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.linkCreateAccountHint, style: AppTypography.secondary, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.linkCreateAccount,
            variant: AppButtonVariant.secondary,
            onPressed: () => context.go(AppRouter.inscriptionPath),
          ),
        ],
      );
    }
    return AppButton(
      label: l10n.linkFollowInApp,
      icon: Icons.bookmark_add_outlined,
      variant: AppButtonVariant.secondary,
      onPressed: () async {
        final id = await lancerActionValeur(context, ref, (depot) => depot.rattacherCommande(jeton));
        if (id != null && context.mounted) context.go(AppRouter.achatPath(id));
      },
    );
  }
}
