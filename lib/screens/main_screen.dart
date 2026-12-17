import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/repository/unimi_repository.dart';
import 'package:unimi_app/screens/home_screen.dart';
import 'package:unimi_app/screens/login_screen.dart';
import 'package:unimi_app/screens/profile_screen.dart';
import 'package:unimi_app/services/unimi_service.dart';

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

    final webContent = ref.watch(unimiServiceProvider);
    final repository = ref.read(unimiRepositoryProvider.notifier);
    if (repository.html != webContent.html) {
      repository.setHtml(webContent.html);
    }

    if (webContent.url.contains("https://cas.unimi.it/login")) {
      // Keyed on the page so that a reload (e.g. wrong credentials) recreates
      // the screen and shows the error dialog.
      return LoginScreen(key: ValueKey(webContent.html.hashCode));
    }

    if (webContent.url ==
        "https://unimia.unimi.it/portal/server.pt/community/unimia/207") {
      return FScaffold(
        header: headers[pageNumber],
        content: contents[pageNumber],
        footer: footer,
      );
    }

    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
