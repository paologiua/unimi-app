import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:unimi_app/repository/unimi_repository.dart';
import 'package:unimi_app/screens/home_screen.dart';
import 'package:unimi_app/screens/login_screen.dart';
import 'package:unimi_app/screens/profile_screen.dart';
import 'package:unimi_app/screens/splash_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int pageNumber = 0;

  String? currentUrl;
  bool loading = true;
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

    return Stack(
      children: [
        // SizedBox(
        //   width: 300.0,
        //   height: 300.0,
        //   child: InAppWebView(
        //     initialUrlRequest: URLRequest(
        //       url: WebUri("https://unimia.unimi.it"),
        //     ),
        //     onWebViewCreated: (controller) {
        //       ref.read(unimiRepositoryProvider.notifier).init(controller);
        //     },
        //     onLoadStart: (controller, url) {
        //       setState(() => loading = true);
        //     },
        //     onLoadStop: (controller, url) {
        //       controller.getHtml().then((String? html) {
        //         setState(() {
        //           ref.read(unimiRepositoryProvider.notifier).setHtml(html);
        //           loading = false;
        //           if (url != null) {
        //             currentUrl = url.toString();
        //           }
        //         });
        //       });
        //     },
        //   ),
        // ),
        if (loading)
          const LoginScreen()
          //const SplashScreen()
         else if (currentUrl!.contains("https://cas.unimi.it/login"))
          const LoginScreen()
        else if (currentUrl ==
            "https://unimia.unimi.it/portal/server.pt/community/unimia/207")
          FScaffold(
            header: headers[pageNumber],
            content: contents[pageNumber],
            footer: footer,
          ),
      ],
    );
  }
}
