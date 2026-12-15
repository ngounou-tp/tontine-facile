import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_providers.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_scaffold.dart';
import '../../../../l10n/l10n.dart';
import '../../../demo/demo.dart';

class ConnexionPage extends ConsumerStatefulWidget {
  const ConnexionPage({this.email, super.key});

  /// E-mail du compte tout juste créé : déjà rempli, il ne reste que le mot
  /// de passe à saisir.
  final String? email;

  @override
  ConsumerState<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends ConsumerState<ConnexionPage> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await ref.read(authControllerProvider.notifier).connecter(
            email: _email.text.trim(),
            password: _password.text,
          );
    } catch (error) {
      if (mounted) _message(messageErreurAuth(error));
    }
  }

  /// Projet de dev, démo active : sélecteur de comptes Google simulés (la
  /// vraie connexion y reste proposée si elle est configurée). Sinon, la
  /// vraie connexion Google.
  Future<void> _continuerAvecGoogle() async {
    final demo = ref.read(etatDemoProvider).value;
    if (demo != null && demo.google.isNotEmpty) {
      final reel = ref.read(googleDisponibleProvider).value ?? false;
      await ouvrirGoogleSimule(context, demo, vraiGoogle: reel ? _vraiGoogle : null);
      return;
    }
    await _vraiGoogle();
  }

  /// `null` renvoyé : l'utilisateur a annulé, ce n'est pas une erreur.
  Future<void> _vraiGoogle() async {
    try {
      await ref.read(authControllerProvider.notifier).connecterAvecGoogle();
    } catch (error) {
      if (mounted) _message(messageErreurAuth(error));
    }
  }

  Future<void> _continuerAvecApple() async {
    try {
      await ref.read(authControllerProvider.notifier).connecterAvecApple();
    } catch (error) {
      if (mounted) _message(messageErreurAuth(error));
    }
  }

  Future<void> _reinitialiserMotDePasse() async {
    if (!_email.text.contains('@')) {
      _message(context.l10n.loginEnterEmailForReset);
      return;
    }
    try {
      await ref.read(authControllerProvider.notifier).reinitialiserMotDePasse(_email.text.trim());
      if (mounted) _message(context.l10n.loginResetLinkSent);
    } catch (error) {
      if (mounted) _message(messageErreurAuth(error));
    }
  }

  void _message(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = ref.watch(authControllerProvider).isLoading;
    // Bouton Google : vraie connexion configurée (supposée tant que la
    // vérification n'a pas répondu) ou simulation de la démo de dev.
    final google = (ref.watch(googleDisponibleProvider).value ?? true) ||
        (ref.watch(etatDemoProvider).value?.google.isNotEmpty ?? false);
    return AuthScaffold(
      titre: l10n.loginTitle,
      sousTitre: l10n.loginSubtitle,
      // Web : retour à la page d'accueil publique (le téléphone n'en a pas).
      onRetour: kIsWeb ? () => context.go(AppRouter.rootPath) : null,
      pied: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.loginNoAccount, style: AppTypography.secondary),
              TextButton(
                onPressed: busy ? null : () => context.go(AppRouter.inscriptionPath),
                child: Text(l10n.loginCreateAccount, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Projet de dev, démo active : les comptes de chaque parcours, en
          // tête de l'écran pour qu'on les voie sans défiler.
          const BandeauDemo(),
          AuthForm(
            formKey: _formKey,
            emailController: _email,
            passwordController: _password,
            submitLabel: l10n.loginSubmit,
            onSubmit: _connecter,
            busy: busy,
            focusMotDePasse: widget.email != null,
            extraBeforeSubmit: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: busy ? null : _reinitialiserMotDePasse,
                style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                child: Text(l10n.loginForgotPassword, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
          ),
          if (google) ...[
          const SizedBox(height: AppSpacing.md),
          const SeparateurOu(),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: busy ? null : _continuerAvecGoogle,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ink,
              minimumSize: const Size.fromHeight(52),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/google_logo.png', width: 20, height: 20),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: Text(l10n.loginContinueWithGoogle, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
          // Exigé par l'App Store dès qu'une connexion tierce est
          // proposée (règle 4.8) ; inutile ailleurs.
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: busy ? null : _continuerAvecApple,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.apple),
              label: Text(l10n.loginContinueWithApple, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
          ],
        ],
      ),
    );
  }
}
