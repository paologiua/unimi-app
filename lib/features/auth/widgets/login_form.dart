import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';

/// Email and password with inline validation, the login button and a hint.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.loading, required this.onSubmit});

  final bool loading;
  final void Function(String email, String password) onSubmit;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.loading || !_formKey.currentState!.validate()) return;
    TextInput.finishAutofillContext();
    widget.onSubmit(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppText.title('Accedi a unimia'),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              controller: _email,
              label: 'Email di Ateneo',
              hint: 'nome.cognome@studenti.unimi.it',
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              enabled: !widget.loading,
              validator: (value) => (value?.contains('@') ?? false)
                  ? null
                  : 'Inserisci un indirizzo email valido.',
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField.password(
              controller: _password,
              label: 'Password',
              enabled: !widget.loading,
              onSubmit: (_) => _submit(),
              validator: (value) => 8 <= (value?.length ?? 0)
                  ? null
                  : 'La password deve avere almeno 8 caratteri.',
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Accedi',
              loading: widget.loading,
              onPress: _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppIcon(AppIcons.lock, size: 16, color: colors.mutedForeground),
                const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: AppText(
                    'Le credenziali vanno solo al login di Ateneo (cas.unimi.it).',
                    variant: AppTextVariant.bodySmall,
                    tone: AppTextTone.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
