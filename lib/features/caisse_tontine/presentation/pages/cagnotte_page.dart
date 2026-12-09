import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../data/repositories/caisse_tontine_repository.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/caisse_tontine.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/aurora.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../../boutique/presentation/widgets/operateur_selector.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../application/caisse_providers.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';

/// Cagnotte de la tontine : ce qui a été cotisé dans l'application pour
/// chaque tour, et son versement au bénéficiaire. Un membre du bureau
/// prépare le versement ; un SECOND membre du bureau (ou le bénéficiaire
/// lui-même) l'approuve, et l'argent part sur le numéro du bénéficiaire.
class CagnottePage extends ConsumerWidget {
  const CagnottePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cagnottes = ref.watch(cagnottesProvider);
    final versements = ref.watch(versementsTontineProvider).value ?? const <VersementTontine>[];
    final tours = ref.watch(toursProvider).value ?? const <Tour>[];
    final noms = {for (final n in ref.watch(nomsProvider).value ?? const <Nom>[]) n.id: n};
    final membres = {for (final m in ref.watch(membresProvider).value ?? const <Membre>[]) m.id: m};
    final tourActuel = ref.watch(tourActuelProvider);
    final admin = ref.watch(isAdminProvider);

    return Scaffold(
      appBar: AppBar(flexibleSpace: const AuroraEnTete(), title: Text(l10n.potTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(cagnottesProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
            children: [
              const _MonNumero(),
              const SizedBox(height: AppSpacing.lg),
              ...cagnottes.when(
                loading: () => [const Center(child: Padding(padding: EdgeInsets.all(AppSpacing.lg), child: CircularProgressIndicator()))],
                error: (e, _) => [Text(messageErreurAuth(e), style: AppTypography.secondary.copyWith(color: AppColors.danger))],
                data: (parTour) {
                  // Le tour en cours d'abord, puis ceux qui ont encore de
                  // l'argent à verser.
                  final affiches = [
                    for (final t in tours)
                      if (t.id == tourActuel?.id || (parTour[t.id]?.disponible ?? 0) > 0 || (parTour[t.id]?.enAttente ?? 0) > 0) t,
                  ]..sort((a, b) => (a.id == tourActuel?.id ? 0 : 1).compareTo(b.id == tourActuel?.id ? 0 : 1));
                  if (affiches.isEmpty) {
                    return [EmptyState(compact: true, icon: Icons.savings_outlined, message: l10n.potEmpty)];
                  }
                  return [
                    for (final tour in affiches) ...[
                      _CarteTour(
                        tour: tour,
                        nom: noms[tour.nomId],
                        cagnotte: parTour[tour.id] ?? CagnotteTour(tourId: tour.id, collecte: 0, verse: 0, enAttente: 0),
                        enCours: tour.id == tourActuel?.id,
                        admin: admin,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ];
                },
              ),
              const SizedBox(height: AppSpacing.md),
              SectionHeader(title: l10n.potPayouts),
              if (versements.isEmpty)
                Text(l10n.potNoPayout, style: AppTypography.secondary)
              else
                AppCard(
                  child: Column(
                    children: [
                      for (final (i, v) in versements.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        _LigneVersement(versement: v, beneficiaire: membres[v.beneficiaireMembreId], admin: admin),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined, size: 18, color: AppColors.slate),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: Text(l10n.potTwoApprovalsRule, style: AppTypography.micro)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CarteTour extends ConsumerWidget {
  const _CarteTour({required this.tour, required this.nom, required this.cagnotte, required this.enCours, required this.admin});

  final Tour tour;
  final Nom? nom;
  final CagnotteTour cagnotte;
  final bool enCours;
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionCaisseProvider).isLoading;
    final chiffres = AppTypography.secondary.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.potTurn(tour.position, nom?.libelle ?? '—'), style: AppTypography.bodyStrong),
                    Text(formatDate(tour.datePrevue), style: AppTypography.micro),
                  ],
                ),
              ),
              if (enCours) AppPill(label: l10n.potCurrentTurn, tone: AppTone.info),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(formatAmount(cagnotte.disponible), style: AppTypography.amountXl),
          Text(l10n.potAvailable, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(l10n.potCollected(formatAmount(cagnotte.collecte)), style: chiffres),
              if (cagnotte.verse > 0) Text(l10n.potPaidOut(formatAmount(cagnotte.verse)), style: chiffres),
              if (cagnotte.enAttente > 0) Text(l10n.potPending(formatAmount(cagnotte.enAttente)), style: chiffres),
            ],
          ),
          if (admin && cagnotte.disponible > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.potPreparePayout,
              icon: Icons.send_to_mobile_outlined,
              busy: occupe,
              onPressed: occupe
                  ? null
                  : () async {
                      final ok = await confirmer(
                        context,
                        titre: l10n.potPrepareTitle,
                        message: l10n.potPrepareMessage(formatAmount(cagnotte.disponible), nom?.libelle ?? ''),
                        libelleConfirmation: l10n.potPreparePayout,
                      );
                      if (!ok || !context.mounted) return;
                      await _executer(context, ref, (depot) => depot.preparerVersement(tour.id), l10n.potPrepared);
                    },
            ),
          ],
        ],
      ),
    );
  }
}

class _LigneVersement extends ConsumerWidget {
  const _LigneVersement({required this.versement, required this.beneficiaire, required this.admin});

  final VersementTontine versement;
  final Membre? beneficiaire;
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final v = versement;
    final uid = ref.watch(authStateProvider.select((e) => e.value?.uid));
    final occupe = ref.watch(actionCaisseProvider).isLoading;
    final approuvable = uid != null && v.approuvablePar(uid: uid, gestionnaire: admin, uidBeneficiaire: beneficiaire?.uid);
    final numero = NumeroCameroun.lire(v.telephone)?.affiche ?? v.telephone;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatAmount(v.montant), style: AppTypography.amountInline),
                    Text(
                      '${beneficiaire?.nomComplet ?? '—'} · ${v.operateur.label(l10n)} $numero',
                      style: AppTypography.secondary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(formatDate(v.decideLe ?? v.creeLe), style: AppTypography.micro),
                  ],
                ),
              ),
              AppPill(
                label: switch (v.statut) {
                  StatutVersementTontine.enAttente => l10n.potPayoutPending,
                  StatutVersementTontine.verse => l10n.potPayoutDone,
                  StatutVersementTontine.annule => l10n.potPayoutCancelled,
                },
                tone: switch (v.statut) {
                  StatutVersementTontine.enAttente => AppTone.warning,
                  StatutVersementTontine.verse => AppTone.success,
                  StatutVersementTontine.annule => AppTone.neutral,
                },
              ),
            ],
          ),
          if (v.statut == StatutVersementTontine.enAttente && (approuvable || admin)) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (admin)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: occupe
                          ? null
                          : () => _executer(context, ref, (depot) => depot.annulerVersement(v.id), l10n.potPayoutCancelledDone),
                      style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                if (admin && approuvable) const SizedBox(width: AppSpacing.sm),
                if (approuvable)
                  Expanded(
                    child: FilledButton(
                      onPressed: occupe
                          ? null
                          : () async {
                              final ok = await confirmer(
                                context,
                                titre: l10n.potApproveTitle,
                                message: l10n.potApproveMessage(formatAmount(v.montant), beneficiaire?.nomComplet ?? '', numero),
                                libelleConfirmation: l10n.potApprove,
                              );
                              if (!ok || !context.mounted) return;
                              final fait = await _executer(context, ref, (depot) => depot.approuverVersement(v.id), l10n.potApproved);
                              if (fait) HapticFeedback.mediumImpact();
                            },
                      style: FilledButton.styleFrom(backgroundColor: AppColors.success, shape: const StadiumBorder()),
                      child: Text(l10n.potApprove),
                    ),
                  ),
              ],
            ),
            if (!approuvable)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Text(l10n.potWaitingSecondApproval, style: AppTypography.micro),
              ),
          ],
        ],
      ),
    );
  }
}

/// Numéro sur lequel le compte connecté reçoit sa cagnotte.
class _MonNumero extends ConsumerWidget {
  const _MonNumero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final numero = ref.watch(monNumeroVersementProvider).value;
    return AppCard(
      onTap: () => _modifier(context, ref, numero),
      child: Row(
        children: [
          const Icon(Icons.phone_android_rounded, color: AppColors.indigo),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.potMyNumber, style: AppTypography.bodyStrong),
                Text(
                  numero == null
                      ? l10n.potMyNumberMissing
                      : '${numero.operateur.label(l10n)} · ${NumeroCameroun.lire(numero.telephone)?.affiche ?? numero.telephone}',
                  style: AppTypography.secondary,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
        ],
      ),
    );
  }

  Future<void> _modifier(BuildContext context, WidgetRef ref, NumeroVersement? actuel) async {
    final groupeId = ref.read(sessionProvider).value?.profil?.groupeId;
    if (groupeId == null) return;
    final l10n = context.l10n;
    final choix = await montrerFeuille<(NumeroVersement?,)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FeuilleNumero(actuel: actuel),
    );
    if (choix == null || !context.mounted) return;
    final fait = await _executer(context, ref, (depot) => depot.definirMonNumero(groupeId, choix.$1), l10n.potMyNumberSaved);
    if (fait) ref.invalidate(monNumeroVersementProvider);
  }
}

class _FeuilleNumero extends StatefulWidget {
  const _FeuilleNumero({required this.actuel});

  final NumeroVersement? actuel;

  @override
  State<_FeuilleNumero> createState() => _FeuilleNumeroState();
}

class _FeuilleNumeroState extends State<_FeuilleNumero> {
  late final _telephone = TextEditingController(text: widget.actuel?.telephone ?? '');
  late OperateurMobileMoney? _operateur = widget.actuel?.operateur;
  String? _erreur;

  @override
  void dispose() {
    _telephone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.potMyNumber, style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.xs),
              Text(l10n.potMyNumberHint, style: AppTypography.secondary),
              const SizedBox(height: AppSpacing.md),
              LabeledField(
                label: l10n.purchasePhone,
                child: NumeroField(
                  controller: _telephone,
                  errorText: _erreur,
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
              OperateurSelector(valeur: _operateur, onChanged: (v) => setState(() => _operateur = v)),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.commonSave,
                onPressed: () {
                  final numero = NumeroCameroun.lire(_telephone.text);
                  if (numero == null || _operateur == null) {
                    setState(() => _erreur = numero == null ? l10n.errorInvalidPhone : l10n.purchaseOperatorRequired);
                    return;
                  }
                  Navigator.of(context).pop((NumeroVersement(operateur: _operateur!, telephone: numero.chiffres),));
                },
              ),
              if (widget.actuel != null)
                TextButton(
                  onPressed: () => Navigator.of(context).pop((null,)),
                  child: Text(l10n.potMyNumberRemove),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> _executer<T>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function(CaisseTontineRepository depot) action,
  String succes,
) async {
  final messager = ScaffoldMessenger.of(context);
  try {
    await ref.read(actionCaisseProvider.notifier).executer(action);
    messager.showSnackBar(SnackBar(content: Text(succes)));
    return true;
  } catch (e) {
    messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(e))));
    return false;
  }
}

/// Accès à la cagnotte depuis l'accueil ou l'espace membre : ce qui est
/// disponible pour le tour en cours, et les versements à valider.
class EntreeCagnotte extends ConsumerWidget {
  const EntreeCagnotte({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tour = ref.watch(tourActuelProvider);
    final cagnotte = tour == null ? null : ref.watch(cagnottesProvider).value?[tour.id];
    final aValider = (ref.watch(versementsTontineProvider).value ?? const <VersementTontine>[])
        .where((v) => v.statut == StatutVersementTontine.enAttente)
        .length;
    return AppCard(
      onTap: () => GoRouter.of(context).push(AppRouter.cagnottePath),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.savings_outlined, color: AppColors.warningInk),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.potTitle, style: AppTypography.bodyStrong),
                Text(
                  aValider > 0
                      ? l10n.potToApprove(aValider)
                      : l10n.potAvailableShort(formatAmount(cagnotte?.disponible ?? 0)),
                  style: AppTypography.secondary.copyWith(color: aValider > 0 ? AppColors.warningInk : null),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
        ],
      ),
    );
  }
}
