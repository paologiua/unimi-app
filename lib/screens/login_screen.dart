import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/data/unimi_data_source.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) {
      return; // Form is invalid.
    }

    ref
        .read(authControllerProvider.notifier)
        .login(_emailController.text.trim(), _passwordController.text);
  }

  void _showErrorDialog(Object error) {
    final (title, body) = switch (error) {
      InvalidCredentialsException(:final title, :final message) => (
          title,
          message
        ),
      _ => (
          'Errore di connessione',
          'Impossibile raggiungere unimia. Controlla la connessione e riprova.'
        ),
    };

    showAdaptiveDialog(
      context: context,
      builder: (context) => FDialog(
        direction: Axis.vertical,
        title: Text(title),
        body: Text(body, textAlign: TextAlign.left),
        actions: [
          FButton(
            label: const Text('Ok'),
            onPress: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (_, next) {
      if (next is AsyncError && !next.isLoading) _showErrorDialog(next.error!);
    });
    final isLoggingIn = ref.watch(authControllerProvider).isLoading;

    return FScaffold(
      header: FHeader(
        title: Image.asset(
          'assets/images/logo.png',
          height: 25.0,
        ),
      ),
      content: Column(
        children: [
          const SizedBox(height: 30),
          FCard(
            title: const Text('Login'),
            subtitle: const SizedBox(height: 10),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  FTextField.email(
                    controller: _emailController,
                    label: const Text('Email'),
                    hint: 'mario.rossi@studenti.unimi.it',
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) => (value?.contains('@') ?? false)
                        ? null
                        : 'Please enter a valid email.',
                  ),
                  const SizedBox(height: 10),
                  FTextField.password(
                    controller: _passwordController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    validator: (value) => 8 <= (value?.length ?? 0)
                        ? null
                        : 'Password must be at least 8 characters long.',
                  ),
                  const SizedBox(height: 16),
                  FButton(
                    label: isLoggingIn
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Login'),
                    onPress: isLoggingIn ? null : _login,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
