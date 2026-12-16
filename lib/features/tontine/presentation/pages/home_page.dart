import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../domain/entities/declaration.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../caisse_tontine/presentation/pages/cagnotte_page.dart' show EntreeCagnotte;
import '../../../caisse_tontine/presentation/widgets/carte_ma_cotisation.dart';
import '../../../espace_membre/application/espace_membre_providers.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../cotisations/presentation/traitement_declaration.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../membres/application/membres_providers.dart';
import '../../../notifications/presentation/widgets/bouton_notifications.dart';
import '../../application/tontine_providers.dart';
import '../widgets/accueil_carnet.dart';
import '../widgets/current_tour_card.dart';

/// Accueil d'une tontine (bureau) : une question — « où en est le tour ? » —
/// et les gestes de la semaine.
///
/// * iOS : grand titre, carte nuit du tour (anneau des tours), quatre accès
///   rapides au pouce, listes groupées « À valider » et « Prochains tours ».
/// * Android : en-tête du groupe, carte nuit avec ses tuiles, carte « À
///   valider » avec Refuser / Valider, bouton d'action étendu « Déclarer ».
/// * Bureau : date et nom du groupe en titre, actions à droite, carte nuit
///   large (initiales sur l'anneau), puis une grille de cartes.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    FlashMessageListener.attach(ref, context);
    final l10n = context.l10n;
    final tontineAsync = ref.watch(tontineProvider);
    return tontineAsync.when(
      loading: () => Scaffold(backgroundColor: Colors.transparent, body: LoadingView(message: l10n.homeLoading)),
      error: (_, _) => Scaffold(
        backgroundColor: Colors.transparent,
        body: ErrorView(message: l10n.homeLoadError, onRetry: () => ref.invalidate(tontineProvider)),
      ),
      data: (tontine) => tontine == null
          ? Scaffold(backgroundColor: Colors.transparent, body: ErrorView(message: l10n.errorNoTontine))
          : _Accueil(tontine: tontine),
    );
  }
}

class _Accueil extends ConsumerWidget {
  const _Accueil({required this.tontine});

  final Tontine tontine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final session = ref.watch(sessionProvider).value;
    final profil = session?.profil;
    final isAdmin = ref.watch(isAdminProvider);
    final membres = ref.watch(membresProvider).value ?? const <Membre>[];
    final noms = ref.watch(nomsProvider).value ?? const <Nom>[];
    final tours = [...ref.watch(toursProvider).value ?? const <Tour>[]]..sort((a, b) => a.position.compareTo(b.position));
    final tourActuel = ref.watch(tourActuelProvider);
    final totalCollecte = ref.watch(totalCollecteTourActuelProvider);
    final enAttente = ref.watch(declarationsEnAttenteProvider);

    final remis = tours.where((t) => t.statut == StatutTour.remis).length;
    final aVenir = tourActuel == null ? const <Tour>[] : tours.where((t) => t.position > tourActuel.position).toList();
    String beneficiaire(Tour t) => beneficiaireDuTour(t, noms, membres, l10n);
    String nomMembre(String id) => membres.where((m) => m.id == id).firstOrNull?.nomComplet ?? l10n.unknownName;

    // Déclarer : son propre nom (membre du groupe), sinon saisir les
    // cotisations du tour (bureau sans nom).
    // Seulement s'il reste un de ses noms à déclarer pour ce tour : déjà
    // déclaré ou payé, le bouton revient au tour suivant.
    final mesNoms = noms.where((n) => n.parts.any((p) => p.membreId == profil?.membreId)).toList();
    final aDeclarer = ref.watch(nomsADeclarerProvider);
    final VoidCallback? declarer = mesNoms.isNotEmpty
        ? (aDeclarer.isEmpty
            ? null
            : aDeclarer.length == 1
                ? () => context.push('${AppRouter.espaceMembrePath}/declarer/${aDeclarer.first.id}')
                : () => context.go(AppRouter.espaceMembrePath))
        : isAdmin && tourActuel != null
                ? () => context.push('${AppRouter.cotisationsPath}/${tourActuel.id}')
                : null;
    final VoidCallback? inviter = isAdmin ? () => context.push('${AppRouter.membresPath}/ajouter') : null;
    // Payer dans l'application passe en premier dès qu'il reste quelque chose
    // à régler pour le tour : c'est l'action principale de l'accueil.
    final aPayer = ref.watch(mesSituationsTourActuelProvider).where((s) => s.peutDeclarer).toList();
    final VoidCallback? payer = aPayer.isEmpty ? null : () => context.push(AppRouter.cotiserPath(aPayer.first.nom.id));

    final hero = tourActuel == null || tours.isEmpty
        ? CurrentTourCard(
            tour: tourActuel,
            noms: noms,
            membres: membres,
            tourGenere: tours.isNotEmpty,
            totalCollecte: totalCollecte,
            totalAttendu: 0,
            onPreparer: isAdmin ? () => context.go(AppRouter.membresPath) : null,
          )
        : CarteTourEnCours(
            tour: tourActuel,
            total: tours.length,
            remis: remis,
            beneficiaire: beneficiaire(tourActuel),
            cagnotte: totalCollecte,
            enAttente: enAttente.length,
            prochaineDate: aVenir.firstOrNull?.datePrevue,
            initiales: [for (final t in tours) Monogram.initiales(beneficiaire(t))],
          );

    final aValider = !isAdmin || enAttente.isEmpty
        ? null
        : _AValider(
            declarations: enAttente,
            nomMembre: nomMembre,
            positionTour: (id) => tours.where((t) => t.id == id).firstOrNull?.position,
          );

    final prochains = aVenir.isEmpty
        ? null
        : ListeGroupee(
            titre: l10n.homeUpcomingTours,
            retrait: style == StyleAppli.android ? 0 : 72,
            action: style == StyleAppli.bureau
                ? TextButton(onPressed: () => context.go(AppRouter.echeancierPath), child: Text(l10n.navSchedule, maxLines: 1, overflow: TextOverflow.ellipsis))
                : null,
            enfants: [
              for (final t in aVenir.take(style == StyleAppli.bureau ? 4 : 3))
                LigneCarnet(
                  tete: RangTour(position: t.position),
                  titre: beneficiaire(t),
                  sousTitre: style == StyleAppli.ios ? null : l10n.homePlannedOn(formatDate(t.datePrevue)),
                  chevron: false,
                  fin: switch (style) {
                    StyleAppli.ios => Text(formatJourMois(t.datePrevue), style: AppTypography.body.copyWith(color: AppColors.slate, fontSize: 17)),
                    StyleAppli.bureau => pastilleTour(l10n, enCours: false),
                    StyleAppli.android => null,
                  },
                  onTap: () => context.go(AppRouter.echeancierPath),
                ),
            ],
          );

    final groupe = session?.adhesions.where((a) => a.groupeId == profil?.tontineId).firstOrNull?.nomGroupe ?? tontine.nom;
    final role = profil == null
        ? ''
        : [
            profil.type.label(l10n),
            if (profil.roles.isNotEmpty) (profil.roles.toList()..sort((a, b) => a.index - b.index)).first.label(l10n),
          ].join(' · ');

    if (style == StyleAppli.bureau) {
      final aujourdhui = DateTime.now();
      return PageCarnet(
        titre: l10n.navHome,
        titreBureau: groupe,
        surtitre: _dateLongue(aujourdhui, l10n),
        actions: [
          if (inviter != null) ActionCarnet(libelle: l10n.homeInviteMember, icone: Icons.add_rounded, onTap: inviter),
          // Quelque chose à payer : la carte « Ma cotisation » porte le bouton,
          // on ne le répète pas en tête de page.
          if (payer == null && declarer != null)
            ActionCarnet(libelle: l10n.homeDeclareMine, icone: Icons.add_task_rounded, onTap: declarer, principale: true),
        ],
        enfants: [
          hero,
          const CarteMaCotisation(),
          const SizedBox(height: AppSpacing.lg),
          GrilleCarnet(
            enfants: [
              ?aValider,
              ?prochains,
              const EntreeCagnotte(),
            ],
          ),
        ],
      );
    }

    return PageCarnet(
      titre: l10n.navHome,
      entete: SelecteurGroupe(nom: groupe, detail: role, onTap: () => context.go(AppRouter.groupesPath)),
      finEntete: const BoutonNotifications(),
      actions: [
        if (style == StyleAppli.android && payer == null && declarer != null)
          ActionCarnet(libelle: l10n.homeQuickDeclare, icone: Icons.add_rounded, onTap: declarer, principale: true),
      ],
      enfants: [
        if (style == StyleAppli.android) const SizedBox(height: AppSpacing.xs),
        hero,
        // Ce qui reste à payer, et le bouton pour payer tout de suite.
        const CarteMaCotisation(),
        // Raccourcis : au téléphone, Membres et Déclarations n'ont pas
        // d'onglet — ils partent d'ici (Android : « Déclarer » est le bouton
        // flottant, il n'est pas répété).
        AccesRapides(
          acces: [
            if (style == StyleAppli.ios) (libelle: l10n.homeQuickDeclare, icone: Icons.add_rounded, onTap: declarer, principal: true),
            if (inviter != null) (libelle: l10n.homeQuickInvite, icone: Icons.person_add_alt_outlined, onTap: inviter, principal: false),
            (libelle: l10n.navMembers, icone: Icons.people_alt_outlined, onTap: () => context.push(AppRouter.membresPath), principal: false),
            (libelle: l10n.navDeclarations, icone: Icons.fact_check_outlined, onTap: () => context.push(AppRouter.declarationsPath), principal: false),
            (libelle: l10n.navSchedule, icone: Icons.calendar_today_outlined, onTap: () => context.go(AppRouter.echeancierPath), principal: false),
          ],
        ),
        if (aValider != null) ...[if (style == StyleAppli.android) const SizedBox(height: AppSpacing.lg), aValider],
        ?prochains,
        if (style == StyleAppli.android) ...[
          const SizedBox(height: AppSpacing.lg),
          const EntreeCagnotte(),
        ],
      ],
    );
  }

  static String _dateLongue(DateTime d, AppLocalizations l10n) {
    final texte = formatDateCourte(d);
    return texte.isEmpty ? texte : texte[0].toUpperCase() + texte.substring(1);
  }
}

/// Déclarations à valider. iOS : liste groupée (toucher ouvre le détail).
/// Android et bureau : une carte, chaque déclaration avec Refuser / Valider.
class _AValider extends ConsumerWidget {
  const _AValider({required this.declarations, required this.nomMembre, required this.positionTour});

  final List<Declaration> declarations;
  final String Function(String membreId) nomMembre;
  final int? Function(String tourId) positionTour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.styleAppli;
    final visibles = declarations.take(3).toList();

    Widget ligne(Declaration d) {
      final nom = nomMembre(d.membreId);
      final position = positionTour(d.tourId);
      return LigneCarnet(
        tete: Rond(texte: Monogram.initiales(nom), couleur: AppColors.success, taille: style == StyleAppli.ios ? 56 : 48),
        titre: nom,
        sousTitre: position == null ? formatDate(d.datePaiement) : l10n.homeTourLine(position, formatDate(d.datePaiement)),
        chevron: false,
        fin: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(formatAmount(d.montantDeclare), style: AppTypography.amountInline.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
            if (style == StyleAppli.ios) Text(l10n.statusPending, style: AppTypography.label.copyWith(color: AppColors.warningInk)),
          ],
        ),
        onTap: () => context.push('${AppRouter.declarationsPath}/${d.id}'),
      );
    }

    if (style == StyleAppli.ios) {
      return ListeGroupee(titre: l10n.homeToValidate, enfants: [for (final d in visibles) ligne(d)]);
    }

    final bureau = style == StyleAppli.bureau;
    Widget boutons(Declaration d) {
      final valider = FilledButton(
        onPressed: () => validerDeclarationDepuisListe(context, ref, d),
        style: FilledButton.styleFrom(
          backgroundColor: bureau ? AppColors.success : AppColors.indigo,
          minimumSize: Size(bureau ? 0 : 112, 48),
          shape: bureau ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)) : const StadiumBorder(),
        ),
        child: Text(l10n.commonValidate, maxLines: 1, overflow: TextOverflow.ellipsis),
      );
      final refuser = bureau
          ? OutlinedButton(
              onPressed: () => refuserDeclarationDepuisListe(context, ref, d),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
              ),
              child: Text(l10n.commonRefuse, maxLines: 1, overflow: TextOverflow.ellipsis),
            )
          : TextButton(onPressed: () => refuserDeclarationDepuisListe(context, ref, d), child: Text(l10n.commonRefuse, maxLines: 1, overflow: TextOverflow.ellipsis));
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: bureau
            ? Row(children: [Expanded(child: valider), const SizedBox(width: AppSpacing.xs), Expanded(child: refuser)])
            : Row(mainAxisAlignment: MainAxisAlignment.end, children: [refuser, const SizedBox(width: AppSpacing.xs), valider]),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : 28),
        border: Border.all(color: AppColors.line),
      ),
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Row(
              children: [
                Expanded(child: Text(l10n.homeToValidate, style: AppTypography.sectionTitle)),
                AppPill(label: l10n.homePendingCount(declarations.length), tone: AppTone.warning),
              ],
            ),
          ),
          for (final d in visibles) ...[
            Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs), child: ligne(d)),
            boutons(d),
          ],
        ],
      ),
    );
  }
}
