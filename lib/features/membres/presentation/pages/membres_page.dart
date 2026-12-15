import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../shared/widgets/tableau.dart' show InfoBulle;
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/partage.dart';
import '../../../../domain/entities/declaration.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../domain/rules/validation_parts.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../echeancier/application/echeancier_controller.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../tontine/application/tontine_providers.dart';
import '../../application/membres_providers.dart';
import '../widgets/nombre_de_noms_field.dart' show formatterNombreDeNoms;
import '../widgets/parts_editor.dart';

enum _Filtre { tous, aRelancer }

/// Membres de la tontine.
///
/// Avant l'échéancier : la préparation — noms attribués / attendus, liste des
/// noms, génération de l'échéancier, puis les membres.
///
/// Une fois l'échéancier généré, une question : « qui reçoit quand, et qui
/// n'a pas encore cotisé ? » — les membres rangés par tour (en cours, à
/// venir, déjà bénéficiaires), le filtre « À relancer », et au bureau un
/// tableau avec la cotisation du tour en cours.
class MembresPage extends ConsumerStatefulWidget {
  const MembresPage({super.key});

  @override
  ConsumerState<MembresPage> createState() => _MembresPageState();
}

class _MembresPageState extends ConsumerState<MembresPage> {
  _Filtre _filtre = _Filtre.tous;

  @override
  Widget build(BuildContext context) {
    FlashMessageListener.attach(ref, context);
    final l10n = context.l10n;
    final membresAsync = ref.watch(membresProvider);
    final nomsAsync = ref.watch(nomsProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final style = context.styleAppli;

    final ajouter = isAdmin
        ? ActionCarnet(
            libelle: style == StyleAppli.bureau ? l10n.addMemberTitle : l10n.homeQuickInvite,
            icone: Icons.person_add_alt_1_outlined,
            principale: true,
            onTap: () => context.go('${AppRouter.membresPath}/ajouter'),
          )
        : null;
    final tontine = ref.watch(tontineProvider).value;

    if (membresAsync.hasError || nomsAsync.hasError) {
      return PageCarnet(
        titre: l10n.membersTitle,
        enfants: [
          ErrorView(
            message: l10n.membersLoadError,
            onRetry: () {
              ref.invalidate(membresProvider);
              ref.invalidate(nomsProvider);
            },
          ),
        ],
      );
    }
    if (!membresAsync.hasValue || !nomsAsync.hasValue) {
      return PageCarnet(titre: l10n.membersTitle, enfants: const [LoadingView()]);
    }

    final membres = membresAsync.value!;
    final noms = nomsAsync.value!;
    final tours = [...ref.watch(toursProvider).value ?? const <Tour>[]]..sort((a, b) => a.position.compareTo(b.position));

    if (tours.isEmpty) {
      return PageCarnet(
        titre: l10n.membersTitle,
        surtitre: tontine?.nom,
        compteur: membres.length,
        actions: [?ajouter],
        enfants: [_Preparation(membres: membres, noms: noms, isAdmin: isAdmin, tontine: tontine)],
      );
    }
    return _ParTour(
      membres: membres,
      noms: noms,
      tours: tours,
      tontine: tontine,
      isAdmin: isAdmin,
      filtre: _filtre,
      onFiltre: (f) => setState(() => _filtre = f),
      ajouter: ajouter,
    );
  }
}

/// Une ligne « membre × tour » : qui reçoit, quand, et où en est sa
/// cotisation du tour en cours.
class _Entree {
  const _Entree({required this.membre, required this.tour, required this.statut, this.declaration});

  final Membre membre;
  final Tour? tour;
  final _StatutCotisation statut;
  final Declaration? declaration;
}

enum _StatutCotisation { payee, partielle, declaree, aRelancer, sansNom }

class _ParTour extends ConsumerWidget {
  const _ParTour({
    required this.membres,
    required this.noms,
    required this.tours,
    required this.tontine,
    required this.isAdmin,
    required this.filtre,
    required this.onFiltre,
    required this.ajouter,
  });

  final List<Membre> membres;
  final List<Nom> noms;
  final List<Tour> tours;
  final Tontine? tontine;
  final bool isAdmin;
  final _Filtre filtre;
  final ValueChanged<_Filtre> onFiltre;
  final ActionCarnet? ajouter;

  Future<void> _relancer(BuildContext context, Membre m, int tour) async {
    final l10n = context.l10n;
    final messager = ScaffoldMessenger.of(context);
    if (m.whatsapp == null) {
      messager.showSnackBar(SnackBar(content: Text(l10n.membersRemindNoWhatsapp)));
      return;
    }
    await ouvrirWhatsApp(
      telephone: m.whatsapp,
      message: l10n.membersRemindMessage(m.nomComplet.split(' ').first, tour, tontine?.nom ?? ''),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final tourActuel = ref.watch(tourActuelProvider);
    final etats = ref.watch(etatsNomsTourActuelProvider);
    final enAttente = ref.watch(declarationsEnAttenteProvider);

    List<Nom> nomsDe(Membre m) => noms.where((n) => n.parts.any((p) => p.membreId == m.id)).toList();
    _StatutCotisation statutDe(Membre m) {
      final siens = nomsDe(m);
      if (siens.isEmpty || tourActuel == null) return _StatutCotisation.sansNom;
      final etatsSiens = etats.where((e) => siens.any((n) => n.id == e.nom.id)).toList();
      if (etatsSiens.isNotEmpty && etatsSiens.every((e) => e.statut == StatutPaiementNom.paye)) return _StatutCotisation.payee;
      if (enAttente.any((d) => d.membreId == m.id && d.tourId == tourActuel.id)) return _StatutCotisation.declaree;
      if (etatsSiens.any((e) => e.statut == StatutPaiementNom.partiel)) return _StatutCotisation.partielle;
      return _StatutCotisation.aRelancer;
    }

    final actifs = membres.where((m) => m.actif).toList();
    final statuts = {for (final m in membres) m.id: statutDe(m)};
    final declarationDe = {
      for (final d in enAttente)
        if (d.tourId == tourActuel?.id) d.membreId: d,
    };

    // Une entrée par (tour, bénéficiaire) ; un membre sans nom en a une sans tour.
    final entrees = <_Entree>[
      for (final t in tours)
        for (final part in noms.where((n) => n.id == t.nomId).expand((n) => n.parts))
          for (final m in membres.where((m) => m.id == part.membreId))
            _Entree(membre: m, tour: t, statut: statuts[m.id]!, declaration: declarationDe[m.id]),
      for (final m in membres)
        if (nomsDe(m).isEmpty) _Entree(membre: m, tour: null, statut: _StatutCotisation.sansNom),
    ];
    final aRelancer = actifs.where((m) => statuts[m.id] == _StatutCotisation.aRelancer).toList();
    // Filtre « À relancer » : chaque membre une seule fois, à son premier tour
    // (une ancienne bénéficiaire doit toujours cotiser).
    final entreesARelancer = [
      for (final m in aRelancer) entrees.firstWhere((e) => e.membre.id == m.id),
    ];
    final avecNom = actifs.where((m) => statuts[m.id] != _StatutCotisation.sansNom).length;
    final ontDeclare = actifs.where((m) => statuts[m.id] == _StatutCotisation.payee || statuts[m.id] == _StatutCotisation.declaree).length;
    final remis = tours.where((t) => t.statut == StatutTour.remis).toList();
    final ontRecu = {for (final e in entrees.where((e) => e.tour?.statut == StatutTour.remis)) e.membre.id}.length;

    final segment = SegmentCarnet<_Filtre>(
      valeurs: _Filtre.values,
      choisie: filtre,
      libelle: (f) => switch (f) {
        _Filtre.tous => l10n.membersFilterAll(membres.length),
        _Filtre.aRelancer => l10n.membersFilterToRemind(aRelancer.length),
      },
      onChanged: onFiltre,
    );

    Widget pastille(_Entree e) {
      final peutRelancer = isAdmin && e.statut == _StatutCotisation.aRelancer && tourActuel != null && e.membre.actif;
      if (e.tour?.statut == StatutTour.remis && !peutRelancer) return AppPill(label: l10n.membersReceived, tone: AppTone.success);
      return switch (e.statut) {
        _StatutCotisation.payee => AppPill(label: l10n.membersContributionPaid, tone: AppTone.success),
        _StatutCotisation.declaree => AppPill(label: l10n.statusPending, tone: AppTone.warning),
        _StatutCotisation.partielle => AppPill(label: l10n.membersContributionPartial, tone: AppTone.warning),
        _StatutCotisation.aRelancer when peutRelancer => TextButton(
            onPressed: () => _relancer(context, e.membre, tourActuel.position),
            style: TextButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs)),
            child: Text(l10n.membersRemind, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        _ => const SizedBox.shrink(),
      };
    }

    String sousTitre(_Entree e) {
      final t = e.tour;
      if (t == null) return e.membre.whatsapp ?? e.membre.email ?? l10n.membersNoContact;
      if (t.statut == StatutTour.remis) return l10n.membersTurnReceived(t.position);
      final base = l10n.membersTurnLine(t.position, style == StyleAppli.ios && t.statut != StatutTour.enCours ? formatDate(t.datePrevue) : formatJourMois(t.datePrevue));
      return [
        base,
        if (t.statut == StatutTour.enCours) l10n.membersBeneficiaryWord,
        if (e.statut == _StatutCotisation.declaree) l10n.membersHasDeclared,
      ].join(' · ');
    }

    LigneCarnet ligne(_Entree e) {
      final t = e.tour;
      final enCours = t?.statut == StatutTour.enCours;
      return LigneCarnet(
        tete: t?.statut == StatutTour.remis
            ? Rond(texte: '${t!.position}', couleur: AppColors.success)
            : Rond(texte: Monogram.initiales(e.membre.nomComplet), couleur: enCours ? AppColors.accent : AppColors.indigo, plein: enCours),
        titre: e.membre.nomComplet,
        titreAttenue: !e.membre.actif,
        sousTitre: sousTitre(e),
        fin: pastille(e),
        onTap: () => context.go('${AppRouter.membresPath}/${e.membre.id}'),
      );
    }

    final retrait = style == StyleAppli.android ? 0.0 : 72.0;
    final sections = filtre == _Filtre.aRelancer
        ? [
            if (aRelancer.isEmpty)
              EmptyState(compact: true, icon: Icons.task_alt_rounded, message: l10n.membersNobodyToRemind)
            else
              ListeGroupee(
                retrait: retrait,
                enfants: [for (final e in entreesARelancer) ligne(e)],
              ),
          ]
        : [
            if (entrees.any((e) => e.tour?.statut == StatutTour.enCours) && style != StyleAppli.ios)
              ListeGroupee(
                titre: l10n.membersCurrentTurnSection,
                retrait: retrait,
                enfants: [for (final e in entrees.where((e) => e.tour?.statut == StatutTour.enCours)) ligne(e)],
              ),
            if (entrees.any((e) => e.tour != null && e.tour!.statut != StatutTour.remis && (style == StyleAppli.ios || e.tour!.statut != StatutTour.enCours)))
              ListeGroupee(
                titre: style == StyleAppli.ios ? l10n.membersNextSection : l10n.membersUpcomingSection,
                retrait: retrait,
                enfants: [
                  for (final e in entrees.where((e) => e.tour != null && e.tour!.statut != StatutTour.remis && (style == StyleAppli.ios || e.tour!.statut != StatutTour.enCours)))
                    ligne(e),
                ],
              ),
            if (entrees.any((e) => e.tour?.statut == StatutTour.remis))
              ListeGroupee(
                titre: l10n.membersPastSection,
                retrait: retrait,
                enfants: [for (final e in entrees.where((e) => e.tour?.statut == StatutTour.remis)) ligne(e)],
              ),
            if (entrees.any((e) => e.tour == null))
              ListeGroupee(
                titre: l10n.membersWithoutTurn,
                retrait: retrait,
                enfants: [for (final e in entrees.where((e) => e.tour == null)) ligne(e)],
              ),
          ];

    if (style == StyleAppli.bureau) {
      return PageCarnet(
        titre: l10n.membersTitle,
        surtitre: tontine?.nom,
        compteur: membres.length,
        actions: [?ajouter],
        enfants: [
          Row(
            children: [
              Expanded(child: _Statistique(libelle: l10n.membersStatActive, valeur: '${actifs.length}', detail: l10n.membersNamesPerMember(noms.length))),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Statistique(
                  libelle: tourActuel == null ? l10n.membersStatDeclared : l10n.membersStatContributions(tourActuel.position),
                  valeur: '$ontDeclare / $avecNom',
                  detail: l10n.membersStatDeclaredWord,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _Statistique(libelle: l10n.membersPastSection, valeur: '$ontRecu', detail: l10n.membersStatToursPaid(remis.length))),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(alignment: Alignment.centerLeft, child: segment),
          const SizedBox(height: AppSpacing.md),
          _TableauMembres(
            entrees: filtre == _Filtre.aRelancer ? entreesARelancer : entrees,
            tourActuel: tourActuel,
            isAdmin: isAdmin,
            pastille: pastille,
            onRelancer: (m) => _relancer(context, m, tourActuel?.position ?? 0),
          ),
          if (isAdmin) ...[
            const SizedBox(height: AppSpacing.md),
            Align(alignment: Alignment.centerLeft, child: InfoBulle(l10n.membersRemindHint)),
          ],
        ],
      );
    }

    return PageCarnet(
      titre: l10n.membersTitle,
      retour: l10n.navHome,
      retourVers: AppRouter.accueilPath,
      actions: [?ajouter],
      enfants: [
        if (style == StyleAppli.ios) ...[
          Row(
            children: [
              Expanded(child: _Statistique(valeur: '${actifs.length}', libelle: l10n.membersStatCount(actifs.length))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _Statistique(valeur: '$ontDeclare/$avecNom', libelle: l10n.membersStatDeclared)),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _Statistique(valeur: '$ontRecu', libelle: l10n.membersStatReceived)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        segment,
        ...sections,
      ],
    );
  }
}

/// Tuile chiffrée (iOS : trois en rang ; bureau : carte avec libellé).
class _Statistique extends StatelessWidget {
  const _Statistique({required this.valeur, required this.libelle, this.detail});

  final String valeur;
  final String libelle;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final bureau = context.styleAppli == StyleAppli.bureau;
    final chiffre = AppTypography.amountXl.copyWith(fontSize: bureau ? 34 : 26, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: -0.8);
    return Container(
      padding: EdgeInsets.all(bureau ? AppSpacing.lg : AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : AppSpacing.md),
        border: bureau ? Border.all(color: AppColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: bureau
            ? [
                Text(libelle, style: AppTypography.secondary),
                const SizedBox(height: AppSpacing.xs),
                Text(valeur, style: chiffre),
                if (detail != null) Text(detail!, style: AppTypography.secondary),
              ]
            : [
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(valeur, style: chiffre)),
                Text(libelle, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 14)),
              ],
      ),
    );
  }
}

class _TableauMembres extends StatelessWidget {
  const _TableauMembres({
    required this.entrees,
    required this.tourActuel,
    required this.isAdmin,
    required this.pastille,
    required this.onRelancer,
  });

  final List<_Entree> entrees;
  final Tour? tourActuel;
  final bool isAdmin;
  final Widget Function(_Entree) pastille;
  final ValueChanged<Membre> onRelancer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entete = AppTypography.overline.copyWith(fontSize: 12, letterSpacing: 0.6, fontWeight: FontWeight.w700);
    Widget col(String t, int flex) => Expanded(flex: flex, child: Text(t.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: entete));
    const separateur = Divider(height: 1, color: AppColors.line);

    String cotisation(_Entree e) => switch (e.statut) {
          _StatutCotisation.payee => l10n.membersContributionPaid,
          _StatutCotisation.partielle => l10n.membersContributionPartial,
          _StatutCotisation.declaree => l10n.membersDeclaredPending(formatNumber(e.declaration?.montantDeclare ?? 0)),
          _StatutCotisation.aRelancer => l10n.membersNotDeclared,
          _StatutCotisation.sansNom => '—',
        };

    Widget action(_Entree e) {
      if (!isAdmin) return const SizedBox.shrink();
      if (e.declaration != null) {
        return TextButton(
          onPressed: () => context.push('${AppRouter.declarationsPath}/${e.declaration!.id}'),
          child: Text(l10n.commonValidate, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      }
      if (e.statut == _StatutCotisation.aRelancer && e.membre.actif) {
        return OutlinedButton.icon(
          onPressed: () => onRelancer(e.membre),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.ink,
            minimumSize: const Size(0, 36),
            side: const BorderSide(color: AppColors.line),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.xs)),
          ),
          icon: const Icon(Icons.notifications_active_outlined, size: 16),
          label: Text(l10n.membersRemind, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      }
      return const SizedBox.shrink();
    }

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
                  col(l10n.membersColTurn, 1),
                  col(l10n.membersColMember, 4),
                  col(l10n.membersColBenefit, 2),
                  col(tourActuel == null ? l10n.membersStatDeclared : l10n.membersColContribution(tourActuel!.position), 3),
                  col(l10n.membersColActions, 2),
                ],
              ),
            ),
            if (entrees.isEmpty)
              Padding(padding: const EdgeInsets.all(AppSpacing.lg), child: Text(l10n.membersNobodyToRemind, style: AppTypography.secondary)),
            for (final (i, e) in entrees.indexed) ...[
              if (i > 0) separateur,
              Material(
                color: e.tour?.statut == StatutTour.enCours ? AppColors.accentPale.withValues(alpha: 0.45) : Colors.transparent,
                child: InkWell(
                  onTap: () => context.go('${AppRouter.membresPath}/${e.membre.id}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                    child: Row(
                      children: [
                        Expanded(flex: 1, child: Text(e.tour == null ? '—' : '${e.tour!.position}', style: AppTypography.bodyStrong)),
                        Expanded(
                          flex: 4,
                          child: Row(
                            children: [
                              Rond(texte: Monogram.initiales(e.membre.nomComplet), taille: 32, couleur: e.tour?.statut == StatutTour.enCours ? AppColors.ink : AppColors.indigo, plein: e.tour?.statut == StatutTour.enCours),
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.membre.nomComplet, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong.copyWith(color: e.membre.actif ? AppColors.ink : AppColors.slate)),
                                    if (e.tour?.statut == StatutTour.enCours)
                                      Text(l10n.membersBeneficiaryWord, style: AppTypography.micro),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: e.tour?.statut == StatutTour.remis
                              ? Align(alignment: Alignment.centerLeft, child: AppPill(label: l10n.membersReceived, tone: AppTone.success))
                              : Text(e.tour == null ? '—' : formatDate(e.tour!.datePrevue), style: AppTypography.body),
                        ),
                        Expanded(flex: 3, child: Text(cotisation(e), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary)),
                        Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: action(e))),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Avant l'échéancier : attribuer les noms, puis générer l'échéancier.
class _Preparation extends ConsumerWidget {
  const _Preparation({required this.membres, required this.noms, required this.isAdmin, required this.tontine});

  final List<Membre> membres;
  final List<Nom> noms;
  final bool isAdmin;
  final Tontine? tontine;

  double _totalParts(String membreId) =>
      noms.expand((n) => n.parts).where((p) => p.membreId == membreId).fold(0.0, (t, p) => t + p.fraction);

  String _nomComplet(String membreId, AppLocalizations l10n) =>
      membres.where((m) => m.id == membreId).firstOrNull?.nomComplet ?? l10n.unknownMember;

  Future<void> _genererEcheancier(BuildContext context, WidgetRef ref) async {
    final tontine = this.tontine;
    if (tontine == null) return;
    try {
      await ref.read(echeancierControllerProvider.notifier).genererEcheancier(tontine: tontine, noms: noms);
      if (context.mounted) context.go(AppRouter.accueilPath);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final occupe = ref.watch(echeancierControllerProvider).isLoading;
    final actifs = membres.where((m) => m.actif).toList();
    final inactifs = membres.where((m) => !m.actif).toList();
    final tousValides = noms.isNotEmpty && noms.every((n) => const ValidationParts().estValide(n.parts));
    final quotaAtteint = tontine != null && noms.length >= tontine!.nombreDeNoms;
    final retrait = style == StyleAppli.android ? 0.0 : 72.0;

    LigneCarnet ligneMembre(Membre m) => LigneCarnet(
          tete: Rond(texte: Monogram.initiales(m.nomComplet)),
          titre: m.nomComplet,
          titreAttenue: !m.actif,
          sousTitre: m.whatsapp ?? m.email ?? l10n.membersNoContact,
          fin: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppPill(label: formatterNombreDeNoms(_totalParts(m.id)), tone: AppTone.info),
              if (m.uid == null) ...[const SizedBox(height: AppSpacing.xxs), AppPill(label: l10n.membersPending, tone: AppTone.warning)],
            ],
          ),
          onTap: () => context.go('${AppRouter.membresPath}/${m.id}'),
        );

    final colonneNoms = <Widget>[
      if (tontine != null) _AvancementNoms(attribues: noms.length, attendus: tontine!.nombreDeNoms),
      ListeGroupee(
        titre: l10n.membersSectionNames,
        retrait: retrait,
        action: isAdmin && !quotaAtteint && noms.isNotEmpty
            ? TextButton.icon(
                onPressed: () => context.go('${AppRouter.membresPath}/noms/nouveau'),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(l10n.membersAssign, maxLines: 1, overflow: TextOverflow.ellipsis),
              )
            : null,
        enfants: noms.isEmpty
            ? [
                EmptyState(
                  compact: true,
                  icon: Icons.badge_outlined,
                  message: l10n.membersNoNamesYet,
                  actionLabel: isAdmin ? l10n.membersAssignName : null,
                  onAction: isAdmin ? () => context.go('${AppRouter.membresPath}/noms/nouveau') : null,
                ),
              ]
            : [
                for (final nom in noms)
                  LigneCarnet(
                    tete: Rond(texte: '${nom.position}', contour: true),
                    titre: nom.libelle,
                    sousTitre: nom.parts.isEmpty
                        ? l10n.membersNoHolder
                        : nom.parts.map((p) => '${formatFraction(p.fraction)} ${_nomComplet(p.membreId, l10n)}').join(', '),
                    fin: const ValidationParts().estValide(nom.parts) ? null : AppPill(label: l10n.membersToComplete, tone: AppTone.danger),
                    onTap: isAdmin ? () => context.go('${AppRouter.membresPath}/noms/${nom.id}') : null,
                  ),
              ],
      ),
      if (isAdmin && tousValides && quotaAtteint) ...[
        const SizedBox(height: AppSpacing.lg),
        BoutonCarnet(
          libelle: l10n.membersGenerateSchedule,
          icone: Icons.event_available_outlined,
          onPressed: occupe ? null : () => _genererEcheancier(context, ref),
        ),
      ] else if (isAdmin && tousValides && !quotaAtteint && tontine != null)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Text(l10n.membersNamesLeftBeforeSchedule(tontine!.nombreDeNoms - noms.length), style: AppTypography.secondary),
        ),
    ];

    final colonneMembres = <Widget>[
      ListeGroupee(
        titre: l10n.membersActiveSection(actifs.length),
        retrait: retrait,
        enfants: actifs.isEmpty
            ? [
                EmptyState(
                  compact: true,
                  icon: Icons.person_add_alt_1_outlined,
                  message: l10n.membersNoActive,
                  actionLabel: isAdmin ? l10n.addMemberTitle : null,
                  onAction: isAdmin ? () => context.go('${AppRouter.membresPath}/ajouter') : null,
                ),
              ]
            : [for (final m in actifs) ligneMembre(m)],
      ),
      if (inactifs.isNotEmpty)
        ListeGroupee(titre: l10n.membersInactiveSection(inactifs.length), retrait: retrait, enfants: [for (final m in inactifs) ligneMembre(m)]),
    ];

    if (style == StyleAppli.bureau) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: colonneNoms)),
          const SizedBox(width: AppSpacing.lg),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: colonneMembres)),
        ],
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...colonneNoms, ...colonneMembres]);
  }
}

/// Jauge « noms attribués / attendus » : tant qu'elle n'est pas pleine,
/// l'échéancier ne peut pas être généré.
class _AvancementNoms extends StatelessWidget {
  const _AvancementNoms({required this.attribues, required this.attendus});

  final int attribues;
  final int attendus;

  @override
  Widget build(BuildContext context) {
    final complet = attendus > 0 && attribues >= attendus;
    final bureau = context.styleAppli == StyleAppli.bureau;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : 20),
        border: bureau ? Border.all(color: AppColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$attribues', style: AppTypography.amountXl.copyWith(fontSize: 34, height: 1, fontWeight: FontWeight.w800, letterSpacing: -1)),
              Expanded(child: Text(context.l10n.membersNamesAssignedOf(attendus), style: AppTypography.secondary.copyWith(fontSize: 16))),
              if (complet) AppPill(label: context.l10n.membersComplete, tone: AppTone.success),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppProgressBar(value: attendus == 0 ? 0 : attribues / attendus, color: complet ? AppColors.success : AppColors.indigo),
        ],
      ),
    );
  }
}
