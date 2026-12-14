import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/documents/documents_pdf.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/changement.dart';
import '../../../../domain/entities/cotisation.dart';
import '../../../../domain/entities/declaration.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_declaration.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../marche/presentation/widgets/marche_widgets.dart' show partagerDocument;
import '../../../membres/application/membres_providers.dart';
import '../../../tontine/application/tontine_providers.dart';
import '../../../tontine/presentation/widgets/accueil_carnet.dart' show beneficiaireDuTour;
import '../../application/echeancier_providers.dart';
import '../../application/reorganisation_controller.dart';
import '../widgets/motif_reorganisation_dialog.dart';
import '../widgets/tour_card.dart';
import '../widgets/tour_progress.dart';

enum _Onglet { aVenir, historique }

/// Onglet Échéancier : l'ordre des remises.
///
/// * iOS : segmenté « À venir / Historique », carte de progression avec sa
///   frise, cartes de tours (celui en cours en nuit) ; « Modifier » fait
///   apparaître les poignées de réorganisation.
/// * Android : puces de filtre, mêmes cartes, appui long pour glisser.
/// * Bureau : progression étiquetée (T1 … T6), tableau complet des tours,
///   « Réorganiser l'ordre » (poignées) et « Exporter PDF ».
///
/// Un tour remis ne bouge plus : seuls les tours à venir se réordonnent
/// (voir `ReorganisationController`), chaque déplacement demande un motif.
class EcheancierPage extends ConsumerStatefulWidget {
  const EcheancierPage({super.key});

  @override
  ConsumerState<EcheancierPage> createState() => _EcheancierPageState();
}

class _EcheancierPageState extends ConsumerState<EcheancierPage> {
  _Onglet _onglet = _Onglet.aVenir;
  bool _edition = false;

  Future<void> _deplacer(Tontine tontine, List<Tour> tours, List<Tour> aVenir, int depuis, int vers) async {
    // `onReorderItem` fournit déjà l'index d'arrivée corrigé.
    if (depuis == vers) return;
    final motif = await demanderMotifReorganisation(context);
    if (motif == null || !mounted) return;
    final adminUid = ref.read(sessionProvider).value?.utilisateur.uid;
    if (adminUid == null) return;
    try {
      await ref.read(reorganisationControllerProvider.notifier).deplacer(
            tontineId: tontine.id,
            tontine: tontine,
            tours: tours,
            anciennePosition: aVenir[depuis].position,
            nouvellePosition: aVenir[vers].position,
            motif: motif,
            auteurUid: adminUid,
          );
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final tontine = ref.watch(tontineProvider).value;
    final toursAsync = ref.watch(toursProvider);
    final nomsAsync = ref.watch(nomsProvider);
    final membresAsync = ref.watch(membresProvider);
    final changements = ref.watch(changementsProvider).value ?? const <Changement>[];
    final isAdmin = ref.watch(isAdminProvider);
    final occupe = ref.watch(reorganisationControllerProvider).isLoading;

    if (toursAsync.hasError || nomsAsync.hasError || membresAsync.hasError) {
      return PageCarnet(
        titre: l10n.navSchedule,
        enfants: [
          ErrorView(
            message: l10n.scheduleLoadError,
            onRetry: () {
              ref.invalidate(toursProvider);
              ref.invalidate(nomsProvider);
              ref.invalidate(membresProvider);
            },
          ),
        ],
      );
    }
    if (toursAsync.isLoading && !toursAsync.hasValue) {
      return PageCarnet(titre: l10n.navSchedule, enfants: const [LoadingView()]);
    }

    final tours = [...toursAsync.value ?? const <Tour>[]]..sort((a, b) => a.position.compareTo(b.position));
    final noms = nomsAsync.value ?? const <Nom>[];
    final membres = membresAsync.value ?? const <Membre>[];
    if (tours.isEmpty) {
      return PageCarnet(
        titre: l10n.navSchedule,
        enfants: [
          const SizedBox(height: AppSpacing.xl),
          EmptyState(
            title: l10n.scheduleNoCalendarYet,
            message: l10n.tourScheduleToPrepareMessage,
            icon: Icons.calendar_month_outlined,
            actionLabel: isAdmin ? l10n.tourGoToMembers : null,
            onAction: isAdmin ? () => context.go(AppRouter.membresPath) : null,
          ),
        ],
      );
    }

    final aVenir = tours.where((t) => t.statut != StatutTour.remis).toList(growable: false);
    final historique = tours.where((t) => t.statut == StatutTour.remis).toList(growable: false);
    String beneficiaire(Tour t) => beneficiaireDuTour(t, noms, membres, l10n);
    List<Changement> changementsDe(Tour t) => changements.where((c) => c.tourId == t.id).toList(growable: false);
    void ouvrir(Tour t) => context.go('${AppRouter.cotisationsPath}/${t.id}');
    final reordonnable = isAdmin && tontine != null && aVenir.length > 1;
    void deplacer(int depuis, int vers) => _deplacer(tontine!, tours, aVenir, depuis, vers);
    final prochaine = aVenir.firstOrNull;

    if (style == StyleAppli.bureau) {
      final edition = _edition && reordonnable;
      return PageCarnet(
        titre: l10n.navSchedule,
        surtitre: l10n.scheduleSurtitle(tontine?.nom ?? '', tours.length),
        actions: [
          if (reordonnable)
            ActionCarnet(
              libelle: edition ? l10n.scheduleEditDone : l10n.scheduleReorder,
              icone: edition ? Icons.check_rounded : Icons.swap_vert_rounded,
              onTap: () => setState(() => _edition = !_edition),
            ),
          ActionCarnet(
            libelle: l10n.scheduleExportPdf,
            icone: Icons.picture_as_pdf_outlined,
            principale: true,
            onTap: () => partagerDocument(
              context,
              () => DocumentsPdf.echeancier(
                groupe: tontine?.nom ?? '',
                progression: l10n.scheduleProgressLine(historique.length, tours.length, (historique.length * 100 / tours.length).round()),
                tours: [for (final t in tours) (t.position, beneficiaire(t), t.datePrevue, libelleStatutTour(t.statut, l10n))],
              ),
              'echeancier.pdf',
            ),
          ),
        ],
        enfants: [
          ProgressionTours(tours: tours),
          const SizedBox(height: AppSpacing.lg),
          AbsorbPointer(
            absorbing: occupe,
            child: _TableauTours(
              historique: historique,
              aVenir: aVenir,
              nombreNoms: noms.length,
              beneficiaire: beneficiaire,
              changementsDe: changementsDe,
              edition: edition,
              onReorder: deplacer,
              onOuvrir: ouvrir,
            ),
          ),
          if (edition) ...[
            const SizedBox(height: AppSpacing.md),
            _Astuce(texte: l10n.scheduleHintDesktop),
          ],
        ],
      );
    }

    final ios = style == StyleAppli.ios;
    final edition = ios && _edition && reordonnable && _onglet == _Onglet.aVenir;

    Widget carte(Tour t, {Widget? poignee}) => CarteTourEcheancier(
          tour: t,
          beneficiaire: beneficiaire(t),
          changements: changementsDe(t),
          poignee: poignee,
          onTap: edition || t.statut == StatutTour.aVenir || t.statut == StatutTour.reporte ? null : () => ouvrir(t),
        );

    final List<Widget> liste;
    if (_onglet == _Onglet.historique) {
      liste = historique.isEmpty
          ? [
              const SizedBox(height: AppSpacing.lg),
              EmptyState(icon: Icons.history, message: l10n.scheduleNoTurnPaid),
            ]
          : [
              for (final t in historique.reversed)
                Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: carte(t)),
            ];
    } else if (reordonnable) {
      liste = [
        AbsorbPointer(
          absorbing: occupe,
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: aVenir.length,
            onReorderItem: deplacer,
            proxyDecorator: (child, _, _) => Material(color: Colors.transparent, elevation: 6, borderRadius: BorderRadius.circular(20), child: child),
            itemBuilder: (context, i) {
              final t = aVenir[i];
              final element = Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: carte(
                  t,
                  poignee: edition
                      ? ReorderableDragStartListener(
                          index: i,
                          child: const Icon(Icons.drag_handle_rounded, color: AppColors.slate),
                        )
                      : null,
                ),
              );
              // Android : appui long n'importe où sur la carte.
              return KeyedSubtree(
                key: ValueKey(t.id),
                child: ios ? element : ReorderableDelayedDragStartListener(index: i, child: element),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        _Astuce(texte: ios ? l10n.scheduleHintIos : l10n.scheduleHintAndroid),
      ];
    } else {
      liste = [
        for (final t in aVenir) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: carte(t)),
      ];
    }

    return PageCarnet(
      titre: l10n.navSchedule,
      actions: [
        if (ios && reordonnable && _onglet == _Onglet.aVenir)
          ActionCarnet(
            libelle: edition ? l10n.scheduleEditDone : l10n.scheduleEdit,
            icone: Icons.swap_vert_rounded,
            principale: edition,
            onTap: () => setState(() => _edition = !_edition),
          ),
      ],
      enfants: [
        SegmentCarnet<_Onglet>(
          valeurs: _Onglet.values,
          choisie: _onglet,
          libelle: (o) => switch (o) {
            _Onglet.aVenir => l10n.scheduleTabUpcoming(aVenir.length),
            _Onglet.historique => l10n.scheduleTabHistory(historique.length),
          },
          onChanged: (o) => setState(() {
            _onglet = o;
            _edition = false;
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        ProgressionTours(
          tours: tours,
          prochaine: prochaine,
          beneficiaireProchaine: prochaine == null ? null : beneficiaire(prochaine),
        ),
        const SizedBox(height: AppSpacing.md),
        ...liste,
      ],
    );
  }
}

class _Astuce extends StatelessWidget {
  const _Astuce({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Text(texte, style: AppTypography.secondary.copyWith(fontSize: 14), textAlign: context.styleAppli == StyleAppli.bureau ? TextAlign.start : TextAlign.center),
      );
}

/// Tableau du bureau : tours remis (verrouillés) puis tours à venir,
/// réordonnables par leur poignée en mode « Réorganiser ».
class _TableauTours extends ConsumerWidget {
  const _TableauTours({
    required this.historique,
    required this.aVenir,
    required this.nombreNoms,
    required this.beneficiaire,
    required this.changementsDe,
    required this.edition,
    required this.onReorder,
    required this.onOuvrir,
  });

  final List<Tour> historique;
  final List<Tour> aVenir;
  final int nombreNoms;
  final String Function(Tour) beneficiaire;
  final List<Changement> Function(Tour) changementsDe;
  final bool edition;
  final void Function(int depuis, int vers) onReorder;
  final void Function(Tour) onOuvrir;

  static const _largeurTour = 64.0;
  static const _largeurStatut = 120.0;
  static const _largeurOrdre = 56.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final cotisations = ref.watch(cotisationsProvider).value ?? const <Cotisation>[];
    final declarations = ref.watch(declarationsProvider).value ?? const <Declaration>[];

    String cotisationsDe(Tour t) {
      if (t.statut == StatutTour.remis) return l10n.scheduleClosed;
      if (t.statut != StatutTour.enCours) return '—';
      final declares = {
        for (final c in cotisations)
          if (c.tourId == t.id) c.nomId,
        for (final d in declarations)
          if (d.tourId == t.id && d.statut != StatutDeclaration.contestee) d.nomId,
      };
      return l10n.scheduleDeclaredOf(declares.length, nombreNoms);
    }

    final entete = AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700);
    Widget colonne(String texte, {int flex = 0, double? largeur}) {
      final t = Text(texte.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: entete);
      return largeur != null ? SizedBox(width: largeur, child: t) : Expanded(flex: flex, child: t);
    }

    Widget ligne(Tour t, {Widget? poignee}) {
      final enCours = t.statut == StatutTour.enCours;
      final nom = beneficiaire(t);
      final changements = changementsDe(t);
      return Material(
        color: enCours ? AppColors.accentPale.withValues(alpha: 0.45) : Colors.transparent,
        child: InkWell(
          onTap: edition ? null : () => onOuvrir(t),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(width: _largeurTour, child: Align(alignment: Alignment.centerLeft, child: RangEcheancier(tour: t, taille: 36))),
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      if (t.statut != StatutTour.remis) ...[
                        Rond(texte: Monogram.initiales(nom), couleur: enCours ? AppColors.ink : AppColors.indigo, plein: enCours, taille: 32),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Flexible(
                        child: Text(nom, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong.copyWith(fontWeight: enCours ? FontWeight.w700 : FontWeight.w600)),
                      ),
                      if (changements.isNotEmpty)
                        IconButton(
                          tooltip: l10n.turnChangesSeeHistory(changements.length),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => ouvrirHistoriqueTour(context, beneficiaire: nom, changements: changements),
                          icon: const Icon(Icons.history_rounded, size: 18, color: AppColors.slate),
                        ),
                    ],
                  ),
                ),
                Expanded(flex: 2, child: Text(formatDate(t.datePrevue), style: AppTypography.body)),
                Expanded(flex: 2, child: Text(cotisationsDe(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary)),
                SizedBox(
                  width: _largeurStatut,
                  child: Align(alignment: Alignment.centerLeft, child: AppPill(label: libelleStatutTour(t.statut, l10n), tone: tonStatutTour(t.statut))),
                ),
                SizedBox(
                  width: _largeurOrdre,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: poignee ??
                        Icon(
                          t.statut == StatutTour.remis ? Icons.lock_outline_rounded : Icons.drag_indicator_rounded,
                          size: 18,
                          color: AppColors.line,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    const separateur = Divider(height: 1, color: AppColors.line);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(color: AppColors.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.field,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  colonne(l10n.scheduleColTurn, largeur: _largeurTour),
                  colonne(l10n.scheduleColBeneficiary, flex: 3),
                  colonne(l10n.scheduleColDate, flex: 2),
                  colonne(l10n.scheduleColContributions, flex: 2),
                  colonne(l10n.scheduleColStatus, largeur: _largeurStatut),
                  SizedBox(
                    width: _largeurOrdre,
                    child: Text(l10n.scheduleColOrder.toUpperCase(), textAlign: TextAlign.right, style: entete),
                  ),
                ],
              ),
            ),
            separateur,
            for (final t in historique) ...[ligne(t), separateur],
            if (edition)
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: aVenir.length,
                onReorderItem: onReorder,
                proxyDecorator: (child, _, _) => Material(color: AppColors.surface, elevation: 6, child: child),
                itemBuilder: (context, i) => Column(
                  key: ValueKey(aVenir[i].id),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ligne(
                      aVenir[i],
                      poignee: ReorderableDragStartListener(
                        index: i,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Icon(Icons.drag_indicator_rounded, color: AppColors.slate),
                        ),
                      ),
                    ),
                    if (i < aVenir.length - 1) separateur,
                  ],
                ),
              )
            else
              for (var i = 0; i < aVenir.length; i++) ...[
                ligne(aVenir[i]),
                if (i < aVenir.length - 1) separateur,
              ],
          ],
        ),
      ),
    );
  }
}
