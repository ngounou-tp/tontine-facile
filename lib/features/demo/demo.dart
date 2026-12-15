import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/theme.dart';
import '../../data/supabase/supabase_config.dart';
import '../../l10n/l10n.dart';
import '../../shared/layout/disposition.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/chargeur_tontine.dart';
import '../auth/application/auth_controller.dart';
import '../auth/presentation/widgets/auth_form.dart' show messageErreurAuth;

/// La démo du projet de développement : un compte par parcours à tester,
/// des données fictives, des paiements simulés.
///
/// Elle se branche et se retire d'une commande, `scripts/demo.sh on|off`,
/// côté serveur (fonction `seed-demo`, secret `DEMO_SEED_ENABLED`). L'app ne
/// fait que demander à la fonction si la démo est active et avec quels
/// comptes : démo retirée, plus rien ne s'affiche. Une version de
/// production (`APP_ENV=prod`) n'appelle jamais la fonction.

class CompteDemo {
  const CompteDemo({required this.parcours, required this.email, required this.nom});

  final String parcours;
  final String email;
  final String nom;
}

/// Identité du « Continuer avec Google » simulé. [neuf] : premier passage
/// par Google (compte créé à la volée) ; sinon, même adresse qu'un compte de
/// parcours, que l'on retrouve.
class CompteGoogleDemo {
  const CompteGoogleDemo({required this.cle, required this.email, required this.nom, required this.neuf});

  final String cle;
  final String email;
  final String nom;
  final bool neuf;
}

class EtatDemo {
  const EtatDemo({
    required this.comptes,
    required this.motDePasse,
    required this.codeInvitation,
    this.google = const [],
  });

  final List<CompteDemo> comptes;
  final String motDePasse;
  final String codeInvitation;
  final List<CompteGoogleDemo> google;
}

abstract class DemoService {
  /// `null` : pas de démo sur ce projet.
  Future<EtatDemo?> etat();

  /// Remet comptes et données de démonstration à neuf.
  Future<void> reinitialiser();

  /// Ouvre la session d'une identité Google simulée, sans passer par Google.
  Future<void> connecterGoogle(String cle);
}

class SupabaseDemoService implements DemoService {
  SupabaseDemoService(this._client);

  final SupabaseClient _client;

  @override
  Future<EtatDemo?> etat() async {
    try {
      final reponse = await _client.functions.invoke('seed-demo', body: const {'action': 'status'});
      final donnees = reponse.data;
      if (donnees is! Map || donnees['active'] != true) return null;
      return EtatDemo(
        motDePasse: donnees['mot_de_passe'] as String,
        codeInvitation: donnees['code_invitation'] as String,
        comptes: [
          for (final c in (donnees['comptes'] as List).cast<Map>())
            CompteDemo(parcours: c['parcours'] as String, email: c['email'] as String, nom: c['nom'] as String),
        ],
        google: [
          for (final c in ((donnees['google'] as List?) ?? const []).cast<Map>())
            CompteGoogleDemo(
              cle: c['cle'] as String,
              email: c['email'] as String,
              nom: c['nom'] as String,
              neuf: c['neuf'] == true,
            ),
        ],
      );
    } on FunctionException {
      // Démo retirée (404) ou fonction absente : rien à montrer.
      return null;
    }
  }

  @override
  Future<void> reinitialiser() => _client.functions.invoke('seed-demo', body: const {'action': 'seed'});

  /// La fonction renvoie le jeton d'un lien magique à usage unique, échangé
  /// ici contre la session : le reste de l'app voit une connexion ordinaire.
  @override
  Future<void> connecterGoogle(String cle) async {
    final reponse = await _client.functions.invoke('seed-demo', body: {'action': 'google', 'compte': cle});
    final jeton = (reponse.data as Map)['token_hash'] as String;
    await _client.auth.verifyOTP(type: OtpType.magiclink, tokenHash: jeton);
  }
}

/// `null` en production, et tant que Supabase n'est pas configuré (tests).
final demoServiceProvider = Provider<DemoService?>((ref) {
  if (SupabaseConfig.estProduction || !SupabaseConfig.estConfigure) return null;
  return SupabaseDemoService(Supabase.instance.client);
});

final etatDemoProvider = FutureProvider.autoDispose<EtatDemo?>((ref) async {
  final service = ref.watch(demoServiceProvider);
  if (service == null) return null;
  try {
    return await service.etat();
  } catch (_) {
    return null;
  }
});

/// Bandeau « Mode démo » en tête de l'écran de connexion : visible d'emblée,
/// quelle que soit la hauteur de la fenêtre, et seulement quand la démo est
/// active (jamais en production).
class BandeauDemo extends ConsumerWidget {
  const BandeauDemo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etat = ref.watch(etatDemoProvider).value;
    if (etat == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: AppColors.accentSoft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          side: BorderSide(color: AppColors.accent.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
          onTap: () => ouvrirComptesDemo(context, etat),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
            child: Row(
              children: [
                const Icon(Icons.science_outlined, color: AppColors.warningInk, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.demoBannerTitle, style: AppTypography.label.copyWith(color: AppColors.warningInk)),
                      Text(l10n.demoBannerText, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTypography.secondary.copyWith(fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(l10n.demoBannerAction, style: AppTypography.label.copyWith(color: AppColors.indigo, fontSize: 13)),
                const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.indigo),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// La liste des comptes : feuille au téléphone, fenêtre sur grand écran.
Future<void> ouvrirComptesDemo(BuildContext context, EtatDemo etat) {
  if (context.disposition.aPlusieursColonnes) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.canvas,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sheetRadius - AppSpacing.xs)),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: _ComptesDemo(etat: etat)),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.canvas,
    builder: (_) => _ComptesDemo(etat: etat),
  );
}

class _ComptesDemo extends ConsumerStatefulWidget {
  const _ComptesDemo({required this.etat});

  final EtatDemo etat;

  @override
  ConsumerState<_ComptesDemo> createState() => _ComptesDemoState();
}

class _ComptesDemoState extends ConsumerState<_ComptesDemo> {
  String? _enCours;
  var _reinitialisation = false;

  Future<void> _connecter(CompteDemo compte) async {
    setState(() => _enCours = compte.email);
    final messager = ScaffoldMessenger.of(context);
    final navigateur = Navigator.of(context);
    try {
      await ref.read(authControllerProvider.notifier).connecter(email: compte.email, password: widget.etat.motDePasse);
      // Le routeur mène au bon écran une fois la session ouverte.
      navigateur.pop();
    } catch (erreur) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    } finally {
      if (mounted) setState(() => _enCours = null);
    }
  }

  Future<void> _reinitialiser() async {
    final service = ref.read(demoServiceProvider);
    if (service == null) return;
    setState(() => _reinitialisation = true);
    final messager = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await service.reinitialiser();
      messager.showSnackBar(SnackBar(content: Text(l10n.demoResetDone)));
    } catch (erreur) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    } finally {
      if (mounted) setState(() => _reinitialisation = false);
    }
  }

  (IconData, String, String) _profil(AppLocalizations l10n, String parcours) => switch (parcours) {
        'presidente' => (Icons.workspace_premium_outlined, l10n.demoProfilePresident, l10n.demoProfilePresidentText),
        'tresorier' => (Icons.account_balance_wallet_outlined, l10n.demoProfileTreasurer, l10n.demoProfileTreasurerText),
        'membre' => (Icons.person_outline_rounded, l10n.demoProfileMember, l10n.demoProfileMemberText),
        'commercante' => (Icons.storefront_outlined, l10n.demoProfileShop, l10n.demoProfileShopText),
        'client' => (Icons.shopping_bag_outlined, l10n.demoProfileCustomer, l10n.demoProfileCustomerText),
        _ => (Icons.waving_hand_outlined, l10n.demoProfileNew, l10n.demoProfileNewText(widget.etat.codeInvitation)),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = _enCours != null || _reinitialisation;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.science_outlined, color: AppColors.warningInk),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.demoAccounts, style: AppTypography.sectionTitle)),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.demoAccountsIntro, style: AppTypography.secondary),
          const SizedBox(height: AppSpacing.md),
          for (final compte in widget.etat.comptes) ...[
            _LigneCompte(
              profil: _profil(l10n, compte.parcours),
              compte: compte,
              enCours: _enCours == compte.email,
              onTap: occupe ? null : () => _connecter(compte),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.demoPassword(widget.etat.motDePasse), style: AppTypography.micro, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.demoReset,
            icon: Icons.restart_alt_rounded,
            variant: AppButtonVariant.secondary,
            busy: _reinitialisation,
            onPressed: occupe ? null : _reinitialiser,
          ),
        ],
      ),
    );
  }
}

class _LigneCompte extends StatelessWidget {
  const _LigneCompte({required this.profil, required this.compte, required this.enCours, required this.onTap});

  final (IconData, String, String) profil;
  final CompteDemo compte;
  final bool enCours;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (icone, titre, texte) = profil;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: AppColors.indigoSoft, borderRadius: BorderRadius.circular(AppSpacing.sm)),
                child: Icon(icone, color: AppColors.indigo),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$titre · ${compte.nom}', style: AppTypography.bodyStrong),
                    Text(texte, style: AppTypography.secondary.copyWith(fontSize: 13)),
                    Text(compte.email, style: AppTypography.micro),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              enCours
                  ? const ChargeurTontine(taille: 22)
                  : const Icon(Icons.login_rounded, color: AppColors.slate),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Continuer avec Google » du projet de dev, démo active : un sélecteur de
/// comptes à la manière de Google, avec des identités fictives. [vraiGoogle]
/// (vraie connexion configurée) ajoute « Utiliser un vrai compte Google ».
Future<void> ouvrirGoogleSimule(BuildContext context, EtatDemo etat, {Future<void> Function()? vraiGoogle}) {
  final contenu = _GoogleSimule(etat: etat, vraiGoogle: vraiGoogle);
  if (context.disposition.aPlusieursColonnes) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sheetRadius - AppSpacing.xs)),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: contenu),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => contenu,
  );
}

class _GoogleSimule extends ConsumerStatefulWidget {
  const _GoogleSimule({required this.etat, required this.vraiGoogle});

  final EtatDemo etat;
  final Future<void> Function()? vraiGoogle;

  @override
  ConsumerState<_GoogleSimule> createState() => _GoogleSimuleState();
}

class _GoogleSimuleState extends ConsumerState<_GoogleSimule> {
  String? _enCours;

  Future<void> _choisir(CompteGoogleDemo compte) async {
    final service = ref.read(demoServiceProvider);
    if (service == null) return;
    setState(() => _enCours = compte.cle);
    final messager = ScaffoldMessenger.of(context);
    final navigateur = Navigator.of(context);
    try {
      await service.connecterGoogle(compte.cle);
      // Session ouverte : le routeur mène au bon écran.
      navigateur.pop();
    } catch (erreur) {
      messager.showSnackBar(SnackBar(content: Text(messageErreurAuth(erreur))));
    } finally {
      if (mounted) setState(() => _enCours = null);
    }
  }

  Future<void> _vrai() async {
    Navigator.of(context).pop();
    await widget.vraiGoogle!();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final occupe = _enCours != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.asset('assets/images/google_logo.png', width: 24, height: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.googleSimTitle, style: AppTypography.sectionTitle, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.googleSimSubtitle, style: AppTypography.secondary, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.line),
          for (final compte in widget.etat.google) ...[
            _LigneGoogle(
              compte: compte,
              enCours: _enCours == compte.cle,
              onTap: occupe ? null : () => _choisir(compte),
            ),
            const Divider(height: 1, color: AppColors.line),
          ],
          if (widget.vraiGoogle != null) ...[
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              leading: const CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.canvas,
                child: Icon(Icons.person_add_alt_1_outlined, size: 20, color: AppColors.slate),
              ),
              title: Text(l10n.googleSimReal, style: AppTypography.bodyStrong),
              onTap: occupe ? null : _vrai,
            ),
            const Divider(height: 1, color: AppColors.line),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.science_outlined, size: 18, color: AppColors.warningInk),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(l10n.googleSimNote, style: AppTypography.micro)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LigneGoogle extends StatelessWidget {
  const _LigneGoogle({required this.compte, required this.enCours, required this.onTap});

  final CompteGoogleDemo compte;
  final bool enCours;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final initiale = compte.nom.isEmpty ? '?' : compte.nom.characters.first.toUpperCase();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: compte.neuf ? AppColors.indigoSoft : AppColors.accentSoft,
        child: Text(initiale, style: AppTypography.bodyStrong.copyWith(color: AppColors.ink)),
      ),
      title: Text(compte.nom, style: AppTypography.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        compte.neuf ? '${compte.email} · ${context.l10n.googleSimFirstTime}' : compte.email,
        style: AppTypography.micro,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: enCours ? const ChargeurTontine(taille: 20) : null,
      onTap: onTap,
    );
  }
}
