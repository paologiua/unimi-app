import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/repository/unimi_repository.dart';
import 'package:unimi_app/services/unimi_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  int pageNumber = 3;

  @override
  Widget build(BuildContext context) {
    final List<Widget> headers = [
      const FHeader(title: Text('Home')),
      const FHeader(title: Text('Categories')),
      const FHeader(title: Text('Search')),
      FHeader(
        title: const Text('Settings'),
        actions: [
          FHeaderAction(
            icon: const Icon(Icons.more_horiz_outlined),
            onPress: () {},
          ),
        ],
      ),
    ];

    final List<Widget> contents = [
      const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text('Home Placeholder')],
      ),
      const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text('Categories Placeholder')],
      ),
      const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text('Search Placeholder')],
      ),
      Column(
        children: [
          const SizedBox(height: 5),
          FCard(
            title: const Text('Account'),
            subtitle: const SizedBox(height: 10),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  FTextField.email(
                    controller: _emailController,
                    label: const Text('Email'),
                    hint: 'janedoe@foruslabs.com',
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
                    onPress: () async {
                      if (!_formKey.currentState!.validate()) {
                        return; // Form is invalid.
                      }
                      new UnimiRepository()
                          .login(_emailController.text, _passwordController.text);

                      // log((await UnimiService().getData('E96B86ED1F3FF54180FF8AE996FAFFD4')).data);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ];

    final Widget footer = FBottomNavigationBar(
      index: pageNumber,
      onChange: (index) => setState(() => pageNumber = index),
      children: const [
        FBottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: Text('Home'),
        ),
        FBottomNavigationBarItem(
          icon: Icon(Icons.category_outlined),
          label: Text('Categories'),
        ),
        FBottomNavigationBarItem(
          icon: Icon(Icons.search_outlined),
          label: Text('Search'),
        ),
        FBottomNavigationBarItem(
          icon: Icon(Icons.settings_outlined),
          label: Text('Settings'),
        ),
      ],
    );

    return FScaffold(
      header: headers[pageNumber],
      content: contents[pageNumber],
      footer: footer,
    );
  }
}
