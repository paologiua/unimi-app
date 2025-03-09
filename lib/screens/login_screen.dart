import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/providers/providers.dart';
import 'package:unimi_app/repository/unimi_repository.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  UnimiRepository? _unimiRepository;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showErrorDialog();
    });
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) {
      return; // Form is invalid.
    }

    _unimiRepository!.login(_emailController.text, _passwordController.text);
  }

  void _showErrorDialog() {
    if (_unimiRepository != null && _unimiRepository!.bs != null) {
      BeautifulSoup bs = _unimiRepository!.bs!;
      Bs4Element? errorEl = bs.find('div', class_: 'usr-pwd-not-valid');
      if (errorEl != null) {
        String title = errorEl.find('h4')?.getText() ?? '';
        String body = errorEl
            .findAll('span')
            .map((element) => element.getText())
            .where((text) => text.isNotEmpty)
            .toList()
            .join('\n');

        if (title.isEmpty) title = 'Errore';
        if (body.isEmpty) body = 'Si è verificato un errore imprevisto';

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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, child) {
      _unimiRepository = ref.watch(unimiRepositoryProvider);

      return FScaffold(
        header: FHeader(
          title: Image.asset(
            'assets/images/logo.png',
            height: 30.0,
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
                      label: const Text('Login'),
                      onPress: _login,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
