import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../domain/entities/membre.dart';
import '../../../../domain/entities/nom.dart';
import '../../../../domain/entities/tontine.dart';
import '../../../../core/utils/amount_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/layout/disposition.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../tontine/application/tontine_providers.dart';
import '../../application/espace_membre_providers.dart';
import '../widgets/mes_noms_list.dart';
import '../widgets/situation_membre_card.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../tontine/presentation/widgets/accueil_carnet.dart' show AccesRapides;
import '../../../notifications/presentation/widgets/bouton_notifications.dart';
import '../../../caisse_tontine/presentation/pages/cagnotte_page.dart' show EntreeCagnotte;

/// Espace du membre (non-administratrice) : sa situation vis-à-vis de la
/// tontine, ses noms et leur statut pour le tour en cours, historique de
/// ses cotisations, et l'action « J'ai payé » quand elle est possible.
///
/// La navigation (barre flottante, rail ou barre latérale) vient de la
/// coque adaptative : un membre consulte aussi Accueil, Membres,
/// Échéancier, Réglages et Déclarations en lecture seule (voir
/// `isAdminProvider` et `AppRouter.redirect`). Sur grand écran, la
/// situation et l'action du tour à gauche, le relevé à droite.
class EspaceMembrePage extends ConsumerWidget {
  const EspaceMembrePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    FlashMessageListener.attach(ref, context);
    final l10n = context.l10n;
    final tontineAsync = ref.watch(tontineProvider);
    final membre = ref.watch(membreCourantProvider);
    final tontine = tontineAsync.value;
    // Barre latérale visible : changer de groupe y est déjà, l'en-tête ne le
    // répète pas. Se déconnecter est dans Réglages.
    final lateral = context.disposition.aNavigationLaterale;

    final List<Widget> enfants;
    if (tontineAsync.hasError) {
      enfants = [ErrorView(message: l10n.memberSpaceLoadError, onRetry: () => ref.invalidate(tontineProvider))];
    } else if (!tontineAsync.hasValue) {
      enfants = const [LoadingView()];
    } else if (tontine == null || membre == null) {
      enfants = [ErrorView(message: l10n.memberSpaceNoMember)];
    } else {
      enfants = [_Contenu(tontine: tontine, membre: membre)];
    }

    return PageCarnet(
      titre: membre == null ? l10n.memberSpaceTitle : l10n.homeHelloName(membre.nomComplet.split(' ').first),
      surtitre: tontine?.nom,
      actions: [
        if (!lateral) ActionCarnet(libelle: l10n.groupsTitle, icone: Icons.swap_horiz_rounded, onTap: () => context.go(AppRouter.groupesPath)),
      ],
      finEntete: lateral ? null : const BoutonNotifications(),
      enfants: enfants,
    );
  }
}

class _Contenu extends ConsumerWidget {
  const _Contenu({required this.tontine, required this.membre});

  final Tontine tontine;
  final Membre membre;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mesNoms = ref.watch(mesNomsProvider);
    final tourActuel = ref.watch(tourActuelProvider);
    final prochainTour = ref.watch(prochainTourMembreProvider);
    final situations = ref.watch(mesSituationsTourActuelProvider);
    final mesCotisations = ref.watch(mesCotisationsProvider);
    final mesDeclarations = ref.watch(mesDeclarationsProvider);
    final tours = ref.watch(toursProvider).value ?? const [];

    Nom? prochainNom;
    for (final detenu in mesNoms) {
      if (prochainTour != null && detenu.nom.id == prochainTour.nomId) {
        prochainNom = detenu.nom;
      }
    }

    final situation = <Widget>[
      SituationMembreCard(
        nomTontine: tontine.nom,
        nombreDeNoms: mesNoms.length,
        prochainTour: prochainTour,
        prochainNom: prochainNom,
      ),
      // Téléphone : membres et déclarations n'ont pas d'onglet (les groupes
      // sont dans l'en-tête).
      if (context.styleAppli != StyleAppli.bureau)
        AccesRapides(
          acces: [
            (libelle: context.l10n.navMembers, icone: Icons.people_alt_outlined, onTap: () => context.push(AppRouter.membresPath), principal: false),
            (libelle: context.l10n.navDeclarations, icone: Icons.fact_check_outlined, onTap: () => context.push(AppRouter.declarationsPath), principal: false),
          ],
        ),
      const SizedBox(height: AppSpacing.lg),
      // Ce qui reste à payer passe avant la cagnotte : le bouton « Payer »
      // est visible sans faire défiler.
      if (tours.isEmpty)
        EmptyState(
          compact: true,
          icon: Icons.event_note_outlined,
          message: context.l10n.memberSpaceScheduleNotGenerated,
        )
      else if (tourActuel == null)
        EmptyState(
          compact: true,
          icon: Icons.celebration_outlined,
          message: context.l10n.memberSpaceAllTurnsPaid,
        )
      else ...[
        SectionHeader(title: context.l10n.memberSpaceToPayThisTurn),
        MesNomsList(
          situations: situations,
          onDeclarer: (situation) =>
              context.push('${AppRouter.espaceMembrePath}/declarer/${situation.nom.id}'),
          onPayer: (situation) => context.push(AppRouter.cotiserPath(situation.nom.id)),
        ),
      ],
    ];

    // Bureau : la cagnotte ouvre la colonne de droite (avec le relevé) ; la
    // colonne de gauche reste à ce que l'on doit faire.
    final releve = <Widget>[
      const EntreeCagnotte(),
      const SizedBox(height: AppSpacing.lg),
      if (mesDeclarations.isNotEmpty) ...[
        // Une liste groupée, des lignes séparées : une liste de reçus se
        // parcourt d'un trait, comme un relevé bancaire.
        ListeGroupee(
          titre: context.l10n.memberSpaceMyDeclarations,
          marge: false,
          retrait: 52,
          enfants: [
              for (var i = 0; i < mesDeclarations.length; i++)
                _LigneReleve(
                  icone: Icons.receipt_long_outlined,
                  titre: formatAmount(mesDeclarations[i].montantDeclare),
                  sousTitre: mesDeclarations[i].motifContestation ??
                      context.l10n.memberSpaceDeclaredOn(formatDate(mesDeclarations[i].datePaiement)),
                  trailing: switch (mesDeclarations[i].statut.name) {
                    'enAttente' => AppPill(label: context.l10n.declStatusPending, tone: AppTone.warning),
                    'validee' => AppPill(label: context.l10n.declStatusApproved, tone: AppTone.success),
                    _ => AppPill(label: context.l10n.declStatusDisputed, tone: AppTone.danger),
                  },
                ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (mesCotisations.isNotEmpty) ...[
        ListeGroupee(
          titre: context.l10n.memberSpaceContributionHistory,
          marge: false,
          retrait: 52,
          enfants: [
            for (var i = 0; i < mesCotisations.length; i++)
              _LigneReleve(
                icone: Icons.check_circle_outline,
                couleurIcone: AppColors.success,
                titre: formatAmount(mesCotisations[i].montantVerse),
                sousTitre: context.l10n.declPaidOn(formatDate(mesCotisations[i].datePaiement)),
              ),
          ],
        ),
      ],
    ];

    return DeuxColonnes(
      principal: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: situation),
      lateral: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: releve),
    );
  }
}

/// Ligne d'un relevé (déclaration ou cotisation) : icône, montant, détail
/// et statut éventuel.
class _LigneReleve extends StatelessWidget {
  const _LigneReleve({
    required this.icone,
    required this.titre,
    required this.sousTitre,
    this.couleurIcone = AppColors.indigo,
    this.trailing,
  });

  final IconData icone;
  final Color couleurIcone;
  final String titre;
  final String sousTitre;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icone, size: 22, color: couleurIcone),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: AppTypography.amountInline),
                Text(sousTitre, style: AppTypography.secondary, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: AppSpacing.xs), trailing!],
        ],
      ),
    );
  }
}
