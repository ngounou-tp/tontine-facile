import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../legal/presentation/pages/page_legale.dart' show LiensLegaux;
import '../../../../app/theme.dart';
import '../../application/auth_controller.dart';
import '../../../../data/services/inscription_service.dart';
import '../widgets/auth_form.dart';
import '../widgets/auth_scaffold.dart';
import '../../../../l10n/l10n.dart';

class InscriptionPage extends ConsumerStatefulWidget {
  const InscriptionPage({this.codeInvitation, super.key});

  /// Code saisi sur l'écran d'adhésion avant d'avoir de compte : une fois le
  /// compte créé, il sert à réclamer directement le membre invité plutôt que
  /// de créer un compte "orphelin" (voir [InscriptionService.inscrire]).
  final String? codeInvitation;

  @override
  ConsumerState<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends ConsumerState<InscriptionPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _inscrire() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    try {
      final issue = await ref.read(authControllerProvider.notifier).inscrire(
            email: email,
            password: _password.text,
            codeInvitation: widget.codeInvitation,
          );
      if (!mounted) return;
      switch (issue) {
        // Email à confirmer : aucune session tant que le lien n'est pas
        // ouvert. Le code d'invitation éventuel sera réclamé à la première
        // connexion (voir `InscriptionService.inscrire`).
        case IssueInscription.confirmationRequise:
          context.go(AppRouter.verifyEmailPath, extra: email);
        // Compte actif sans confirmation (développement) : on se connecte
        // avec ses identifiants, e-mail déjà rempli.
        case IssueInscription.aConnecter:
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.signupAccountCreated)));
          context.go(AppRouter.connexionPath, extra: email);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messageErreurAuth(error))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = ref.watch(authControllerProvider).isLoading;
    final code = widget.codeInvitation;
    return AuthScaffold(
      titre: l10n.signupTitle,
      sousTitre: l10n.signupSubtitle,
      // Web : retour à la page d'accueil publique ; téléphone : à la connexion.
      onRetour: () => context.go(kIsWeb ? AppRouter.rootPath : AppRouter.connexionPath),
      pied: TextButton(
        onPressed: busy ? null : () => context.go(AppRouter.connexionPath),
        child: Text(l10n.signupHaveAccount, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Inscription pour rejoindre un groupe : on rappelle le code, qui
          // sera réclamé à la première connexion.
          if (code != null) ...[
            _RappelCode(code: code),
            const SizedBox(height: AppSpacing.lg),
          ],
          AuthForm(
            formKey: _formKey,
            emailController: _email,
            passwordController: _password,
            confirmPasswordController: _confirmation,
            submitLabel: l10n.signupSubmit,
            onSubmit: _inscrire,
            busy: busy,
          ),
          // Le consentement, quand l'écran a la place : l'inscription tient
          // sans défiler sur un petit Android (les textes restent dans les
          // Réglages et au pied de la page d'accueil).
          if (MediaQuery.sizeOf(context).height >= 720) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.legalSignupConsent, style: AppTypography.micro, textAlign: TextAlign.center),
            const LiensLegaux(),
          ],
        ],
      ),
    );
  }
}

class _RappelCode extends StatelessWidget {
  const _RappelCode({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.indigoSoft,
        borderRadius: BorderRadius.circular(AppSpacing.controlRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_2_rounded, color: AppColors.indigo),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(context.l10n.welcomeJoinTitle, style: AppTypography.label)),
          Text(
            code,
            style: AppTypography.bodyStrong.copyWith(color: AppColors.indigo, letterSpacing: 2, fontFeatures: const [FontFeature.tabularFigures()]),
          ),
        ],
      ),
    );
  }
}
