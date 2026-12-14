import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../data/supabase/supabase_config.dart';
import '../../../../domain/entities/adhesion.dart';
import '../../../../domain/entities/tour.dart';
import '../../../../domain/enums/statut_tour.dart';
import '../../../../domain/enums/type_groupe.dart';
import '../../../../l10n/domain_labels.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/state/flash_message.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pill.dart';
import '../../../../shared/widgets/carnet.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/monogram.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;
import '../../../cotisations/application/cotisations_providers.dart';
import '../../../echeancier/application/echeancier_providers.dart';
import '../../../marche/application/marche_providers.dart';
import '../../../marche/presentation/widgets/marche_widgets.dart' show lancerAction;
import '../../../membres/application/membres_providers.dart';
import '../../../tontine/presentation/widgets/accueil_carnet.dart' show beneficiaireDuTour;

/// Tous les groupes du compte, avec ses rôles dans chacun. « Dans quel
/// groupe suis-je, et comment en changer ? » : le groupe affiché en tête
/// (avec son avancement), les autres d'un geste, puis rejoindre avec un
/// code ou créer.
class MesGroupesPage extends ConsumerWidget {
  const MesGroupesPage({super.key});

  Future<void> _choisir(BuildContext context, WidgetRef ref, Adhesion adhesion) async {
    try {
      await ref.read(authControllerProvider.notifier).choisirGroupe(adhesion.groupeId);
      if (context.mounted) context.go(AppRouter.rootPath);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  /// Créer : une tontine (ou caisse) ou une boutique.
  static Future<void> _creer(BuildContext context) async {
    final l10n = context.l10n;
    final chemin = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.groupsCreateGroup, style: AppTypography.sectionTitle),
              const SizedBox(height: AppSpacing.sm),
              _Action(
                icon: Icons.savings_outlined,
                teinte: AppColors.warning,
                encre: AppColors.warningInk,
                label: l10n.welcomeCreateTitle,
                detail: l10n.welcomeCreateDescription,
                onTap: () => Navigator.of(context).pop(AppRouter.creerTontinePath),
              ),
              _Action(
                icon: Icons.storefront_outlined,
                teinte: AppColors.success,
                encre: AppColors.success,
                label: l10n.groupsOpenShop,
                onTap: () => Navigator.of(context).pop(AppRouter.creerBoutiquePath),
              ),
            ],
          ),
        ),
      ),
    );
    if (chemin != null && context.mounted) context.go(chemin);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    FlashMessageListener.attach(ref, context);
    final l10n = context.l10n;
    final style = context.styleAppli;
    final bureau = style == StyleAppli.bureau;
    final sessionAsync = ref.watch(sessionProvider);
    final session = sessionAsync.value;
    final courant = session?.profil?.tontineId;
    final adhesions = session?.adhesions ?? const <Adhesion>[];
    final actif = adhesions.where((a) => a.groupeId == courant).firstOrNull;
    final autres = adhesions.where((a) => a.groupeId != courant).toList();

    final creer = ActionCarnet(
      libelle: style == StyleAppli.ios ? l10n.groupsCreate : l10n.groupsCreateGroup,
      icone: Icons.add_rounded,
      principale: true,
      onTap: () => _creer(context),
    );

    if (sessionAsync.hasError) {
      return PageCarnet(
        titre: l10n.groupsTitle,
        enfants: [ErrorView(message: messageErreurAuth(sessionAsync.error!), onRetry: () => ref.invalidate(sessionProvider))],
      );
    }
    if (!sessionAsync.hasValue) return PageCarnet(titre: l10n.groupsTitle, enfants: const [LoadingView()]);

    final marche = ListeGroupee(
      titre: l10n.groupsMarketSection,
      retrait: style == StyleAppli.android ? 0 : 64,
      enfants: [
        LigneCarnet(
          tete: const _Tuile(icone: Icons.shopping_bag_outlined, couleur: AppColors.indigo),
          titre: l10n.groupsExploreMarket,
          onTap: () => context.go(AppRouter.marchePath),
        ),
        LigneCarnet(
          tete: const _Tuile(icone: Icons.receipt_long_outlined, couleur: AppColors.success),
          titre: l10n.purchasesTitle,
          onTap: () => context.go(AppRouter.achatsPath),
        ),
      ],
    );

    if (bureau) {
      return PageCarnet(
        titre: l10n.groupsTitle,
        surtitre: l10n.groupsSurtitle,
        compteur: adhesions.length,
        actions: [creer],
        enfants: [
          Text(l10n.groupsSubtitle, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.md),
          LayoutBuilder(
            builder: (context, contraintes) {
              final colonnes = contraintes.maxWidth >= 900 ? 3 : 2;
              final largeur = (contraintes.maxWidth - AppSpacing.md * (colonnes - 1)) / colonnes;
              return Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  for (final a in [?actif, ...autres])
                    SizedBox(
                      width: largeur,
                      child: _CarteGroupe(adhesion: a, courant: a == actif, onOuvrir: () => _choisir(context, ref, a)),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(child: _Rejoindre()),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _Cadre(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.groupsCreateGroup, style: AppTypography.sectionTitle),
                        const SizedBox(height: AppSpacing.sm),
                        _Action(
                          icon: Icons.savings_outlined,
                          teinte: AppColors.warning,
                          encre: AppColors.warningInk,
                          label: l10n.welcomeCreateTitle,
                          detail: l10n.welcomeCreateDescription,
                          onTap: () => context.go(AppRouter.creerTontinePath),
                        ),
                        _Action(
                          icon: Icons.storefront_outlined,
                          teinte: AppColors.success,
                          encre: AppColors.success,
                          label: l10n.groupsOpenShop,
                          onTap: () => context.go(AppRouter.creerBoutiquePath),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          marche,
          if (!SupabaseConfig.estProduction) ...[const SizedBox(height: AppSpacing.lg), const _DonneesDemo()],
        ],
      );
    }

    final retrait = style == StyleAppli.android ? 0.0 : 64.0;
    return PageCarnet(
      titre: l10n.groupsTitle,
      retour: l10n.navSettings,
      retourVers: AppRouter.reglagesPath,
      actions: [creer],
      enfants: [
        if (actif != null) ...[
          ListeGroupee(
            titre: l10n.groupsActiveSection,
            marge: false,
            enfants: [_CarteGroupe(adhesion: actif, courant: true, onOuvrir: () => context.go(AppRouter.rootPath))],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (autres.isNotEmpty)
          ListeGroupee(
            titre: l10n.groupsOthersSection,
            retrait: retrait,
            enfants: [
              for (final a in autres)
                LigneCarnet(
                  tete: _Logo(adhesion: a, taille: 40),
                  titre: a.nomGroupe,
                  sousTitre: _sousTitre(l10n, a),
                  onTap: () => _choisir(context, ref, a),
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        const _Rejoindre(),
        const SizedBox(height: AppSpacing.md),
        marche,
        if (!SupabaseConfig.estProduction) ...[const SizedBox(height: AppSpacing.lg), const _DonneesDemo()],
      ],
    );
  }
}

String _sousTitre(AppLocalizations l10n, Adhesion a) {
  final roles = a.roles.toList()..sort((x, y) => x.index.compareTo(y.index));
  return [a.type.label(l10n), ...roles.map((r) => r.label(l10n))].join(' · ');
}

class _Logo extends StatelessWidget {
  const _Logo({required this.adhesion, this.taille = 44});

  final Adhesion adhesion;
  final double taille;

  @override
  Widget build(BuildContext context) => Rond(
        texte: Monogram.initiales(adhesion.nomGroupe),
        taille: taille,
        couleur: adhesion.type == TypeGroupe.commerce ? AppColors.success : AppColors.indigo,
      );
}

/// Carte d'un groupe. Pour le groupe affiché, son avancement (tours remis,
/// tour en cours, déclarations à valider) : ce sont les seuls chiffres
/// chargés, ceux du groupe courant.
class _CarteGroupe extends ConsumerWidget {
  const _CarteGroupe({required this.adhesion, required this.courant, required this.onOuvrir});

  final Adhesion adhesion;
  final bool courant;
  final VoidCallback onOuvrir;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bureau = context.styleAppli == StyleAppli.bureau;
    final tours = courant ? ref.watch(toursProvider).value ?? const <Tour>[] : const <Tour>[];
    final tourActuel = courant ? ref.watch(tourActuelProvider) : null;
    final aValider = courant ? ref.watch(declarationsEnAttenteProvider).length : 0;
    final noms = courant ? ref.watch(nomsProvider).value ?? const [] : const [];
    final membres = courant ? ref.watch(membresProvider).value ?? const [] : const [];
    final remis = tours.where((t) => t.statut == StatutTour.remis).length;

    final lignes = <String>[
      if (tourActuel != null) l10n.groupsCurrentTurn(tourActuel.position, beneficiaireDuTour(tourActuel, [...noms], [...membres], l10n)),
      if (aValider > 0) l10n.groupsToValidate(aValider),
    ];

    final contenu = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _Logo(adhesion: adhesion),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(adhesion.nomGroupe, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.bodyStrong.copyWith(fontSize: 17)),
                  Text(_sousTitre(l10n, adhesion), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTypography.secondary),
                ],
              ),
            ),
            if (courant) AppPill(label: l10n.groupsCurrent, tone: AppTone.success),
          ],
        ),
        if (tours.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.xxs),
                  child: LinearProgressIndicator(
                    value: remis / tours.length,
                    minHeight: 6,
                    backgroundColor: AppColors.line,
                    color: AppColors.success,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.groupsToursProgress(remis, tours.length), style: AppTypography.label),
            ],
          ),
        ],
        for (final ligne in lignes) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(ligne, style: AppTypography.secondary),
        ],
        if (bureau) ...[
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: courant
                ? FilledButton(onPressed: onOuvrir, child: Text(l10n.groupsOpen))
                : OutlinedButton(onPressed: onOuvrir, child: Text(l10n.groupsOpen)),
          ),
        ],
      ],
    );

    return Semantics(
      selected: courant,
      button: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : 20),
          side: BorderSide(color: courant && bureau ? AppColors.indigo : (bureau ? AppColors.line : Colors.transparent), width: courant && bureau ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOuvrir,
          child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: contenu),
        ),
      ),
    );
  }
}

/// Rejoindre un groupe sans quitter la page : le code, puis « Rejoindre ».
class _Rejoindre extends ConsumerStatefulWidget {
  const _Rejoindre();

  @override
  ConsumerState<_Rejoindre> createState() => _RejoindreState();
}

class _RejoindreState extends ConsumerState<_Rejoindre> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _rejoindre() async {
    final l10n = context.l10n;
    final code = _code.text.trim().toUpperCase();
    final messager = ScaffoldMessenger.of(context);
    if (code.length != 6) {
      messager.showSnackBar(SnackBar(content: Text(l10n.joinEnterSixChars)));
      return;
    }
    try {
      await ref.read(authControllerProvider.notifier).rejoindreAvecCode(code);
      if (!mounted) return;
      _code.clear();
      ref.read(flashMessageProvider.notifier).set(L10n.current.joinSuccess);
    } catch (error) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = ref.watch(authControllerProvider).isLoading;
    return _Cadre(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.groupsJoinWithCode, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.groupsCodeHint, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  enabled: !occupe,
                  maxLength: 6,
                  textCapitalization: TextCapitalization.characters,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]'))],
                  decoration: InputDecoration(labelText: l10n.groupsCodeLabel, counterText: ''),
                  onSubmitted: (_) => _rejoindre(),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: occupe ? null : _rejoindre,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                child: Text(l10n.groupsJoin),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cadre extends StatelessWidget {
  const _Cadre({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bureau = context.styleAppli == StyleAppli.bureau;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(bureau ? AppSpacing.cardRadius : 20),
        border: bureau ? Border.all(color: AppColors.line) : null,
      ),
      child: child,
    );
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile({required this.icone, required this.couleur});

  final IconData icone;
  final Color couleur;

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: couleur.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
        child: Icon(icone, color: couleur, size: 20),
      );
}

/// Projet de développement seulement : recrée un monde de démonstration
/// complet (tontines, boutiques, produits, achats, paiements) autour du
/// compte connecté.
class _DonneesDemo extends ConsumerWidget {
  const _DonneesDemo();

  Future<void> _charger(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmer(
      context,
      titre: l10n.demoLoad,
      message: l10n.demoLoadMessage,
      libelleConfirmation: l10n.demoLoadConfirm,
    );
    if (!ok || !context.mounted) return;
    final fait = await lancerAction(context, ref, (depot) => depot.chargerDonneesDemo(), succes: l10n.demoLoaded);
    if (fait) ref.invalidate(sessionProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final occupe = ref.watch(actionMarcheProvider).isLoading;
    return AppCard(
      borderColor: AppColors.warning.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined, color: AppColors.warningInk),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(l10n.demoTitle, style: AppTypography.bodyStrong)),
            ],
          ),
          const SizedBox(height: 2),
          Text(l10n.demoDescription, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.demoLoad,
            icon: Icons.auto_awesome_outlined,
            variant: AppButtonVariant.secondary,
            busy: occupe,
            onPressed: occupe ? null : () => _charger(context, ref),
          ),
        ],
      ),
    );
  }
}

/// Ligne d'action compacte (Linear) : icône teintée, libellé, chevron.
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.teinte,
    required this.encre,
    required this.label,
    required this.onTap,
    this.detail,
  });

  final IconData icon;
  final Color teinte;
  final Color encre;
  final String label;
  final String? detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: teinte.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: encre, size: 20),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTypography.bodyStrong),
                  if (detail != null) Text(detail!, style: AppTypography.secondary),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.slate),
          ],
        ),
      ),
    );
  }
}
