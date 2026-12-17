import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/screens/home_screen.dart';
import 'package:unimi_app/screens/login_screen.dart';
import 'package:unimi_app/screens/profile_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int pageNumber = 0;

  bool isAtTop = true;

  @override
  Widget build(BuildContext context) {
    final List<Widget> headers = [
      FHeader(
        title: Image.asset(
          'assets/images/logo.png',
          height: 25.0,
        ),
      ),
      FHeader(
        title: AnimatedPadding(
          duration: const Duration(milliseconds: 100),
          padding: EdgeInsets.only(top: isAtTop ? 30.0 : 0.0),
          child: const Text('Categories'),
        ),
      ),
      FHeader(
        title: AnimatedPadding(
          duration: const Duration(milliseconds: 100),
          padding: EdgeInsets.only(top: isAtTop ? 30.0 : 0.0),
          child: const Text('Profilo'),
        ),
      ),
    ];

    final List<Widget> contents = [
      const HomeScreen(),
      const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text('Categories Placeholder')],
      ),
      ProfileScreen(onScrollUpdate: (atTop) => setState(() => isAtTop = atTop)),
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
          icon: Icon(Icons.account_circle_outlined),
          label: Text('Profilo'),
        ),
      ],
    );

    final auth = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (_, next) {
      // Start again from the Home tab after a logout.
      if (next.valueOrNull == AuthStatus.loggedOut) {
        setState(() => pageNumber = 0);
      }
    });

    if (auth.valueOrNull == AuthStatus.loggedIn) {
      return FScaffold(
        header: headers[pageNumber],
        content: contents[pageNumber],
        footer: footer,
      );
    }

    if (auth.isLoading && !auth.hasValue) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return const LoginScreen();
  }
}
