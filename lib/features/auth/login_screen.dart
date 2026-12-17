import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/data/unimi_data_source.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/auth/widgets/login_form.dart';
import 'package:unimi_app/features/auth/widgets/login_hero.dart';

class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  void _showError(BuildContext context, Object error) {
    final (title, message) = switch (error) {
      InvalidCredentialsException(:final title, :final message) => (title, message),
      _ => (
          'Errore di connessione',
          'Impossibile raggiungere unimia. Controlla la connessione e riprova.'
        ),
    };
    showAppDialog(context: context, title: title, message: message, icon: AppIcons.error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authControllerProvider, (_, next) {
      if (next is AsyncError && !next.isLoading) _showError(context, next.error!);
    });
    final loading = ref.watch(authControllerProvider).isLoading;

    return AppScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: AppSpacing.xxl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Appear(child: LoginHero()),
                  const SizedBox(height: AppSpacing.xxl),
                  Appear(
                    index: 2,
                    child: LoginForm(
                      loading: loading,
                      onSubmit: (email, password) => ref
                          .read(authControllerProvider.notifier)
                          .login(email, password),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
