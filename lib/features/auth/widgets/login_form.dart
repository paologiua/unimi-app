import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:unimi_app/design_system/design_system.dart';

/// Email and password with inline validation, and the login button.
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
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _email,
                label: 'Email',
                hint: 'nome.cognome@studenti.unimi.it',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.username, AutofillHints.email],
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
                icon: AppIcons.lock,
                loading: widget.loading,
                onPress: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
