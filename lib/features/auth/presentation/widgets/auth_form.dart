import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../l10n/l10n.dart';

class AuthForm extends StatefulWidget {
  const AuthForm({required this.formKey, required this.emailController, required this.passwordController, required this.submitLabel, required this.onSubmit, this.confirmPasswordController, this.extraBeforeSubmit, this.busy = false, this.focusMotDePasse = false, super.key});

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController? confirmPasswordController;
  final String submitLabel;
  final VoidCallback onSubmit;
  final Widget? extraBeforeSubmit;
  final bool busy;

  /// E-mail déjà connu (retour d'inscription) : le curseur attend dans le
  /// mot de passe.
  final bool focusMotDePasse;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  bool _hidePassword = true;
  bool _hideConfirmation = true;

  /// La touche « Terminé » du clavier valide le formulaire : pas besoin de
  /// fermer le clavier pour aller chercher le bouton.
  void _soumettreDepuisClavier() {
    if (!widget.busy) widget.onSubmit();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Libellés dans les champs (ils remontent à la saisie) : le
        // formulaire tient dans l'écran sans défiler.
        TextFormField(controller: widget.emailController, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], textInputAction: TextInputAction.next, validator: (value) => _emailValidator(context, value), decoration: InputDecoration(labelText: context.l10n.authEmailLabel, prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20), hintText: context.l10n.authEmailHint)),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(controller: widget.passwordController, autofocus: widget.focusMotDePasse, obscureText: _hidePassword, autofillHints: const [AutofillHints.password], textInputAction: widget.confirmPasswordController == null ? TextInputAction.done : TextInputAction.next, onFieldSubmitted: widget.confirmPasswordController == null ? (_) => _soumettreDepuisClavier() : null, validator: (value) => _passwordValidator(context, value), decoration: InputDecoration(labelText: context.l10n.authPasswordLabel, prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20), suffixIcon: _BasculeVisibilite(masque: _hidePassword, onPressed: () => setState(() => _hidePassword = !_hidePassword)))),
        if (widget.confirmPasswordController case final confirmation?) ...[
          const SizedBox(height: AppSpacing.sm),
          TextFormField(controller: confirmation, obscureText: _hideConfirmation, autofillHints: const [AutofillHints.newPassword], textInputAction: TextInputAction.done, onFieldSubmitted: (_) => _soumettreDepuisClavier(), validator: (value) => value != widget.passwordController.text ? context.l10n.authPasswordsDoNotMatch : null, decoration: InputDecoration(labelText: context.l10n.authConfirmPasswordLabel, prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20), suffixIcon: _BasculeVisibilite(masque: _hideConfirmation, onPressed: () => setState(() => _hideConfirmation = !_hideConfirmation)))),
        ],
        if (widget.extraBeforeSubmit case final extra?) ...[
          const SizedBox(height: AppSpacing.xxs),
          extra,
        ],
        SizedBox(height: widget.extraBeforeSubmit == null ? AppSpacing.lg : AppSpacing.xs),
        AppButton(label: widget.submitLabel, icon: Icons.arrow_forward_rounded,
                  iconEnFin: true, busy: widget.busy, onPressed: widget.busy ? null : widget.onSubmit),
      ]),
    );
  }
}

/// Œil du champ mot de passe : l'icône change en fondu.
class _BasculeVisibilite extends StatelessWidget {
  const _BasculeVisibilite({required this.masque, required this.onPressed});

  final bool masque;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: context.l10n.authTogglePasswordVisibility,
      icon: AnimatedSwitcher(
        duration: AppMotion.fast,
        child: Icon(
          masque ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          key: ValueKey(masque),
          size: 20,
        ),
      ),
    );
  }
}

String? _emailValidator(BuildContext context, String? value) {
  final email = value?.trim() ?? '';
  return email.isEmpty || !email.contains('@') ? context.l10n.authInvalidEmail : null;
}

String? _passwordValidator(BuildContext context, String? value) =>
    (value?.length ?? 0) < 6 ? context.l10n.authPasswordTooShort : null;

String messageErreurAuth(Object error) => switch (error) {
  AppException(:final message) => message,
  _ => L10n.current.errorGeneric,
};
