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
import '../../../../domain/entities/declaration.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/operateur_mobile_money.dart';
import '../../../../domain/value_objects/numero_cameroun.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/tableau.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/labeled_field.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../boutique/presentation/widgets/numero_field.dart';
import '../../../boutique/presentation/widgets/operateur_selector.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../../tontine/presentation/widgets/accueil_carnet.dart' show beneficiaireDuTour;
import '../../application/caisse_providers.dart';
import '../../../../shared/widgets/feuille_adaptative.dart';
import '../../../../shared/widgets/chargeur_tontine.dart';

/// Cagnotte de la tontine : ce qui a été cotisé dans l'application pour
/// chaque tour, et son versement au bénéficiaire. Un membre du bureau
/// prépare le versement ; un SECOND membre du bureau (ou le bénéficiaire
/// lui-même) l'approuve, et l'argent part sur le numéro du bénéficiaire.
///
/// * iOS : bandeau « Mon numéro de versement » (feuille), carte nuit du tour,
///   versements, étapes de la double validation.
/// * Android : carte nuit, formulaire du numéro dans la page, versements.
/// * Bureau : à gauche la carte nuit, les quatre étapes et les versements ;
///   à droite le formulaire du numéro.
class CagnottePage extends ConsumerWidget {
  const CagnottePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final cagnottes = ref.watch(cagnottesProvider);
    final versements = ref.watch(versementsTontineProvider).value ?? const <VersementTontine>[];
    final tours = ref.watch(toursProvider).value ?? const <Tour>[];
    final noms = ref.watch(nomsProvider).value ?? const <Nom>[];
    final listeMembres = ref.watch(membresProvider).value ?? const <Membre>[];
    final membres = {for (final m in listeMembres) m.id: m};
    final tourActuel = ref.watch(tourActuelProvider);
    final admin = ref.watch(isAdminProvider);
    final enAttente = ref.watch(declarationsEnAttenteProvider);

    final List<Widget> tourWidgets = cagnottes.when(
      loading: () => const [ChargeurCentre()],
      error: (e, _) => [Text(messageErreurAuth(e), style: AppTypography.secondary.copyWith(color: AppColors.danger))],
      data: (parTour) {
        CagnotteTour de(Tour t) => parTour[t.id] ?? CagnotteTour(tourId: t.id, collecte: 0, verse: 0, enAttente: 0);
        final autres = [
          for (final t in tours)
            if (t.id != tourActuel?.id && (de(t).disponible > 0 || de(t).enAttente > 0)) t,
        ]..sort((a, b) => a.position.compareTo(b.position));
        if (tourActuel == null && autres.isEmpty) {
          return [EmptyState(compact: true, icon: Icons.savings_outlined, message: l10n.potEmpty)];
        }
        int declare(Tour t) => enAttente.where((d) => d.tourId == t.id).fold(0, (s, Declaration d) => s + d.montantDeclare);
        return [
          if (tourActuel != null)
            _CarteTour(
              tour: tourActuel,
              beneficiaire: beneficiaireDuTour(tourActuel, noms, listeMembres, l10n),
              cagnotte: de(tourActuel),
              declare: declare(tourActuel),
              enCours: true,
              admin: admin,
            ),
          if (autres.isNotEmpty)
            ListeGroupee(
              titre: l10n.potOtherTurns,
              enfants: [
                for (final t in autres)
                  _LigneAutreTour(
                    tour: t,
                    beneficiaire: beneficiaireDuTour(t, noms, listeMembres, l10n),
                    cagnotte: de(t),
                    admin: admin,
                  ),
              ],
            ),
        ];
      },
    );

    final listeVersements = ListeGroupee(
      titre: l10n.potPayouts,
      retrait: style == StyleAppli.android ? 0 : AppSpacing.md,
      enfants: versements.isEmpty
          ? [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(l10n.potNoPayout, style: AppTypography.secondary.copyWith(fontSize: 15)),
              ),
            ]
          : [
              for (final v in versements) _LigneVersement(versement: v, beneficiaire: membres[v.beneficiaireMembreId], admin: admin),
            ],
    );

    Future<void> rafraichir() => ref.refresh(cagnottesProvider.future);

    if (style == StyleAppli.bureau) {
      return RefreshIndicator(
        onRefresh: rafraichir,
        child: PageCarnet(
          titre: l10n.potTitle,
          // La règle des versements (double validation) : dans l'ⓘ du titre.
          surtitre: l10n.potTwoApprovalsRule,
          enfants: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...tourWidgets,
                      // À décider : cartes avec leurs boutons ; l'historique en tableau.
                      if (versements.any((v) => v.statut == StatutVersementTontine.enAttente))
                        ListeGroupee(
                          titre: l10n.potToApprove(versements.where((v) => v.statut == StatutVersementTontine.enAttente).length),
                          enfants: [
                            for (final v in versements.where((v) => v.statut == StatutVersementTontine.enAttente))
                              _LigneVersement(versement: v, beneficiaire: membres[v.beneficiaireMembreId], admin: admin),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                const Expanded(flex: 2, child: _CarteMonNumero()),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.potPayouts, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            TableauDonnees<VersementTontine>(
              lignes: versements.where((v) => v.statut != StatutVersementTontine.enAttente).toList()
                ..sort((a, b) => (b.decideLe ?? b.creeLe).compareTo(a.decideLe ?? a.creeLe)),
              taillePage: 8,
              vide: Text(l10n.potNoPayout, style: AppTypography.secondary.copyWith(fontSize: 15)),
              colonnes: [
                ColonneTableau(
                  libelle: l10n.potColBeneficiary,
                  flex: 4,
                  tri: (a, b) => (membres[a.beneficiaireMembreId]?.nomComplet ?? '').compareTo(membres[b.beneficiaireMembreId]?.nomComplet ?? ''),
                  cellule: (v) {
                    final nom = membres[v.beneficiaireMembreId]?.nomComplet ?? '—';
                    final position = tours.where((t) => t.id == v.tourId).firstOrNull?.position;
                    return CelluleTitre(
                      titre: nom,
                      sousTitre: position == null ? null : '${l10n.declColTurn} $position',
                      initiales: initialesDe(nom),
                      couleur: AppColors.success,
                    );
                  },
                ),
                ColonneTableau(
                  libelle: l10n.ordersColTotal,
                  flex: 3,
                  alignement: Alignment.centerRight,
                  marge: const EdgeInsets.only(right: AppSpacing.lg),
                  tri: (a, b) => a.montant.compareTo(b.montant),
                  cellule: (v) => Text(formatAmount(v.montant), style: AppTypography.amountInline.copyWith(fontSize: 14.5)),
                ),
                ColonneTableau(
                  libelle: l10n.potColNumber,
                  masquerSous: 780,
                  flex: 4,
                  cellule: (v) => Text(
                    '${v.operateur.label(l10n)} ${NumeroCameroun.lire(v.telephone)?.affiche ?? v.telephone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(fontSize: 14),
                  ),
                ),
                ColonneTableau(
                  libelle: l10n.potColDate,
                  masquerSous: 620,
                  flex: 3,
                  tri: (a, b) => (a.decideLe ?? a.creeLe).compareTo(b.decideLe ?? b.creeLe),
                  cellule: (v) => Text(formatDate(v.decideLe ?? v.creeLe), style: AppTypography.body.copyWith(fontSize: 14)),
                ),
                ColonneTableau(
                  libelle: l10n.ordersColStatus,
                  largeur: 110,
                  cellule: (v) => AppPill(
                    label: v.statut == StatutVersementTontine.verse ? l10n.potPayoutDone : l10n.potPayoutCancelled,
                    tone: v.statut == StatutVersementTontine.verse ? AppTone.success : AppTone.neutral,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final ios = style == StyleAppli.ios;
    return RefreshIndicator(
      onRefresh: rafraichir,
      child: PageCarnet(
        titre: l10n.potTitle,
        enfants: [
          if (ios) ...[const _BandeauMonNumero(), const SizedBox(height: AppSpacing.md)],
          ...tourWidgets,
          if (!ios) ...[const SizedBox(height: AppSpacing.md), const _CarteMonNumero()],
          listeVersements,
          if (ios)
            const _EtapesVersement()
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xxs, AppSpacing.md, AppSpacing.xxs, 0),
              child: Text(l10n.potTwoApprovalsRule, style: AppTypography.secondary.copyWith(fontSize: 14)),
            ),
        ],
      ),
    );
  }
}

/// Le tour dont la cagnotte se remplit : carte nuit, montant disponible en
/// grand, tuiles « Cotisé » et « Déclaré, en attente ».
class _CarteTour extends ConsumerWidget {
  const _CarteTour({
    required this.tour,
    required this.beneficiaire,
    required this.cagnotte,
    required this.declare,
    required this.enCours,
    required this.admin,
  });

  final Tour tour;
  final String beneficiaire;
  final CagnotteTour cagnotte;

  /// Déclarations en attente de validation pour ce tour.
  final int declare;
  final bool enCours;
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    final occupe = ref.watch(actionCaisseProvider).isLoading;
    final preparer = admin && cagnotte.disponible > 0
        ? () async {
            final ok = await confirmer(
              context,
              titre: l10n.potPrepareTitle,
              message: l10n.potPrepareMessage(formatAmount(cagnotte.disponible), beneficiaire),
              libelleConfirmation: l10n.potPreparePayout,
            );
            if (!ok || !context.mounted) return;
            await _executer(context, ref, (depot) => depot.preparerVersement(tour.id), l10n.potPrepared);
          }
        : null;

    return CarteNuit(
      padding: EdgeInsets.all(bureau ? AppSpacing.xl : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  bureau ? '${l10n.potTurn(tour.position, beneficiaire)} · ${formatDate(tour.datePrevue)}' : l10n.potTurn(tour.position, beneficiaire),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.onBrand.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (enCours)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                  decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(AppSpacing.xs)),
                  child: Text(l10n.potCurrentTurn, style: AppTypography.micro.copyWith(color: AppColors.accent, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatAmount(cagnotte.disponible),
              style: AppTypography.amountXl.copyWith(color: AppColors.surface, fontSize: bureau ? 48 : 40, fontWeight: FontWeight.w800, letterSpacing: -1.2),
            ),
          ),
          Text(
            bureau ? l10n.potAvailable : l10n.potAvailableOn(formatDate(tour.datePrevue)),
            style: AppTypography.onBrand.copyWith(color: AppColors.onInkMuted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: TuileNuit(libelle: l10n.potCollectedLabel, valeur: formatAmount(cagnotte.collecte))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: cagnotte.verse > 0
                    ? TuileNuit(libelle: l10n.potPaidOutLabel, valeur: formatAmount(cagnotte.verse))
                    : TuileNuit(libelle: l10n.potDeclaredLabel, valeur: formatAmount(declare), couleurValeur: declare > 0 ? AppColors.accent : null),
              ),
            ],
          ),
          if (preparer != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: bureau ? Alignment.centerLeft : Alignment.center,
              child: SizedBox(
                width: bureau ? null : double.infinity,
                child: FilledButton.icon(
                  onPressed: occupe ? null : preparer,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                    textStyle: AppTypography.bodyStrong.copyWith(fontWeight: FontWeight.w700),
                  ),
                  icon: const Icon(Icons.send_to_mobile_outlined, size: 20),
                  label: Text(l10n.potPreparePayout, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Un autre tour dont l'argent n'est pas encore versé.
class _LigneAutreTour extends ConsumerWidget {
  const _LigneAutreTour({required this.tour, required this.beneficiaire, required this.cagnotte, required this.admin});

  final Tour tour;
  final String beneficiaire;
  final CagnotteTour cagnotte;
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionCaisseProvider).isLoading;
    return LigneCarnet(
      tete: Rond(texte: '${tour.position}', contour: true),
      titre: beneficiaire,
      sousTitre: cagnotte.enAttente > 0 ? l10n.potPending(formatAmount(cagnotte.enAttente)) : formatDate(tour.datePrevue),
      chevron: false,
      fin: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatAmount(cagnotte.disponible), style: AppTypography.amountInline.copyWith(fontWeight: FontWeight.w800)),
          if (admin && cagnotte.disponible > 0)
            TextButton(
              onPressed: occupe
                  ? null
                  : () async {
                      final ok = await confirmer(
                        context,
                        titre: l10n.potPrepareTitle,
                        message: l10n.potPrepareMessage(formatAmount(cagnotte.disponible), beneficiaire),
                        libelleConfirmation: l10n.potPreparePayout,
                      );
                      if (!ok || !context.mounted) return;
                      await _executer(context, ref, (depot) => depot.preparerVersement(tour.id), l10n.potPrepared);
                    },
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: Text(l10n.potPreparePayout, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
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
    final nom = beneficiaire?.nomComplet ?? '—';
    final aDecider = v.statut == StatutVersementTontine.enAttente && (approuvable || admin);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LigneCarnet(
          tete: Rond(texte: Monogram.initiales(nom), couleur: AppColors.success),
          titre: nom,
          sousTitre: '${v.operateur.label(l10n)} $numero · ${formatDate(v.decideLe ?? v.creeLe)}',
          chevron: false,
          fin: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(formatAmount(v.montant), style: AppTypography.amountInline.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: AppSpacing.xxs),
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
        ),
        if (aDecider)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (admin)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: occupe ? null : () => _executer(context, ref, (depot) => depot.annulerVersement(v.id), l10n.potPayoutCancelledDone),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.ink,
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                          ),
                          child: Text(l10n.commonCancel, maxLines: 1, overflow: TextOverflow.ellipsis),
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
                                    message: l10n.potApproveMessage(formatAmount(v.montant), nom, numero),
                                    libelleConfirmation: l10n.potApprove,
                                  );
                                  if (!ok || !context.mounted) return;
                                  final fait = await _executer(context, ref, (depot) => depot.approuverVersement(v.id), l10n.potApproved);
                                  if (fait) HapticFeedback.mediumImpact();
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.success,
                            minimumSize: const Size(0, 44),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
                          ),
                          child: Text(l10n.potApprove, maxLines: 1, overflow: TextOverflow.ellipsis),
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
            ),
          ),
      ],
    );
  }
}

/// Étapes du versement. Téléphone : liste numérotée « Double validation ».
/// Bureau : quatre colonnes « Comment l'argent est versé ».
class _EtapesVersement extends StatelessWidget {
  const _EtapesVersement();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (context.styleAppli == StyleAppli.bureau) {
      final etapes = [
        (l10n.potStep1Title, l10n.potStep1Text),
        (l10n.potStep2Title, l10n.potStep2Text),
        (l10n.potStep3Title, l10n.potStep3Text),
        (l10n.potStep4Title, l10n.potStep4Text),
      ];
      return Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.potHowTitle, style: AppTypography.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, (titre, texte)) in etapes.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Rond(texte: '${i + 1}', couleur: i == etapes.length - 1 ? AppColors.success : AppColors.ink, plein: true, taille: 32),
                        const SizedBox(height: AppSpacing.sm),
                        Text(titre, style: AppTypography.bodyStrong),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(texte, style: AppTypography.secondary.copyWith(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    }
    return ListeGroupee(
      titre: l10n.potDoubleValidation,
      retrait: 64,
      enfants: [
        for (final (i, texte) in [l10n.potStep2Text, l10n.potStep3Text, l10n.potStep4Text].indexed)
          LigneCarnet(
            tete: Rond(texte: '${i + 1}', couleur: i == 2 ? AppColors.success : AppColors.indigo, taille: 32),
            titre: texte,
          ),
      ],
    );
  }
}

/// iOS : bandeau safran pâle tant que le numéro manque ; il ouvre la feuille.
class _BandeauMonNumero extends ConsumerWidget {
  const _BandeauMonNumero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final numero = ref.watch(monNumeroVersementProvider).value;
    final manque = numero == null;
    return Material(
      color: manque ? AppColors.accentSoft : AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => modifierNumeroVersement(context, ref, numero),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: manque ? AppColors.accentPale : AppColors.sand, borderRadius: BorderRadius.circular(AppSpacing.sm)),
                child: Icon(Icons.phone_iphone_rounded, color: manque ? AppColors.warningInk : AppColors.indigo),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.potMyNumber, style: AppTypography.bodyStrong.copyWith(fontSize: 17)),
                    Text(
                      manque ? l10n.potMyNumberMissing : '${numero.operateur.label(l10n)} · ${NumeroCameroun.lire(numero.telephone)?.affiche ?? numero.telephone}',
                      style: AppTypography.secondary.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
            ],
          ),
        ),
      ),
    );
  }
}

/// Android et bureau : le formulaire du numéro, dans la page.
class _CarteMonNumero extends ConsumerWidget {
  const _CarteMonNumero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final numero = ref.watch(monNumeroVersementProvider);
    final bureau = context.styleAppli == StyleAppli.bureau;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : AppSpacing.lg),
        border: bureau ? Border.all(color: AppColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.potMyNumber, style: AppTypography.sectionTitle),
          Text(l10n.potMyNumberWhere, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.md),
          if (numero.isLoading && !numero.hasValue)
            const ChargeurCentre(marge: 0)
          else
            _FormulaireNumero(
              // Une clé par numéro : le formulaire repart du numéro enregistré.
              key: ValueKey(numero.value?.telephone),
              actuel: numero.value,
              libelle: l10n.potSaveNumber,
              onValider: (choix) => _enregistrerNumero(context, ref, choix),
            ),
        ],
      ),
    );
  }
}

/// Feuille « Mon numéro de versement » (cagnotte, réglages).
Future<void> modifierNumeroVersement(BuildContext context, WidgetRef ref, NumeroVersement? actuel) async {
  final choix = await montrerFeuille<(NumeroVersement?,)>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.potMyNumber, style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.xs),
              Text(context.l10n.potMyNumberHint, style: AppTypography.secondary),
              const SizedBox(height: AppSpacing.md),
              _FormulaireNumero(
                actuel: actuel,
                libelle: context.l10n.commonSave,
                onValider: (choix) => Navigator.of(context).pop((choix,)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  if (choix == null || !context.mounted) return;
  await _enregistrerNumero(context, ref, choix.$1);
}

Future<void> _enregistrerNumero(BuildContext context, WidgetRef ref, NumeroVersement? choix) async {
  final groupeId = ref.read(sessionProvider).value?.profil?.groupeId;
  if (groupeId == null) return;
  final fait = await _executer(context, ref, (depot) => depot.definirMonNumero(groupeId, choix), context.l10n.potMyNumberSaved);
  if (fait) ref.invalidate(monNumeroVersementProvider);
}

/// Opérateur et numéro. [onValider] reçoit `null` pour retirer le numéro.
class _FormulaireNumero extends StatefulWidget {
  const _FormulaireNumero({required this.actuel, required this.libelle, required this.onValider, super.key});

  final NumeroVersement? actuel;
  final String libelle;
  final ValueChanged<NumeroVersement?> onValider;

  @override
  State<_FormulaireNumero> createState() => _FormulaireNumeroState();
}

class _FormulaireNumeroState extends State<_FormulaireNumero> {
  late final _telephone = TextEditingController(text: widget.actuel?.telephone ?? '');
  late OperateurMobileMoney? _operateur = widget.actuel?.operateur;
  String? _erreur;

  @override
  void dispose() {
    _telephone.dispose();
    super.dispose();
  }

  void _valider() {
    final l10n = context.l10n;
    final numero = NumeroCameroun.lire(_telephone.text);
    if (numero == null || _operateur == null) {
      setState(() => _erreur = numero == null ? l10n.errorInvalidPhone : l10n.purchaseOperatorRequired);
      return;
    }
    widget.onValider(NumeroVersement(operateur: _operateur!, telephone: numero.chiffres));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OperateurSelector(valeur: _operateur, onChanged: (v) => setState(() => _operateur = v)),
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
        const SizedBox(height: AppSpacing.lg),
        BoutonCarnet(libelle: widget.libelle, couleur: AppColors.ink, onPressed: _valider),
        if (widget.actuel != null)
          TextButton(
            onPressed: () => widget.onValider(null),
            child: Text(l10n.potMyNumberRemove, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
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
    final bureau = context.styleAppli == StyleAppli.bureau;
    final tour = ref.watch(tourActuelProvider);
    final cagnotte = tour == null ? null : ref.watch(cagnottesProvider).value?[tour.id];
    final numeroManquant = ref.watch(monNumeroVersementProvider).hasValue && ref.watch(monNumeroVersementProvider).value == null;
    final aValider = (ref.watch(versementsTontineProvider).value ?? const <VersementTontine>[])
        .where((v) => v.statut == StatutVersementTontine.enAttente)
        .length;
    final rayon = BorderRadius.circular(bureau ? AppSpacing.cardRadius : 28);
    return Material(
      color: AppColors.surface,
      borderRadius: rayon,
      child: InkWell(
        borderRadius: rayon,
        onTap: () => GoRouter.of(context).go(AppRouter.cagnottePath),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(borderRadius: rayon, border: bureau ? Border.all(color: AppColors.line) : null),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(l10n.potTitle, style: AppTypography.sectionTitle)),
                  if (aValider > 0) AppPill(label: l10n.potToApprove(aValider), tone: AppTone.warning),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                formatAmount(cagnotte?.disponible ?? 0),
                style: AppTypography.amountXl.copyWith(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.8),
              ),
              Text(
                '${l10n.potAvailable} · ${l10n.potCollected(formatAmount(cagnotte?.collecte ?? 0)).toLowerCase()}',
                style: AppTypography.secondary,
              ),
              if (numeroManquant) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(AppSpacing.sm)),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.warningInk),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(child: Text(l10n.potMyNumberMissing, style: AppTypography.secondary.copyWith(color: AppColors.warningInk))),
                    ],
                  ),
                ),
              ],
              if (bureau) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.potTwoApprovalsRule, style: AppTypography.micro),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
