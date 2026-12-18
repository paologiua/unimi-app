import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:unimi_app/controllers/auth_controller.dart';
import 'package:unimi_app/design_system/design_system.dart';
import 'package:unimi_app/features/auth/login_screen.dart';
import 'package:unimi_app/features/career/career_screen.dart';
import 'package:unimi_app/features/home/home_screen.dart';
import 'package:unimi_app/features/library/library_screen.dart';
import 'package:unimi_app/features/profile/profile_screen.dart';

/// The logged-in app: four tabs with a bottom bar. Shows the login page
/// when there is no session.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  /// Tabs opened at least once. The library tab talks to another portal,
  /// so it is built only when the user opens it.
  final _visited = <int>{0};

  static const _items = [
    AppNavItem(
      label: 'Home',
      icon: AppIcons.home,
      activeIcon: AppIcons.homeActive,
    ),
    AppNavItem(
      label: 'Carriera',
      icon: AppIcons.career,
      activeIcon: AppIcons.careerActive,
    ),
    AppNavItem(
      label: 'Biblioteche',
      icon: AppIcons.library,
      activeIcon: AppIcons.libraryActive,
    ),
    AppNavItem(
      label: 'Profilo',
      icon: AppIcons.profile,
      activeIcon: AppIcons.profileActive,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    ref.listen(authControllerProvider, (_, next) {
      // Start again from the Home tab after a logout.
      if (next.valueOrNull == AuthStatus.loggedOut) {
        setState(() {
          _index = 0;
          _visited
            ..clear()
            ..add(0);
        });
      }
    });

    if (auth.valueOrNull == AuthStatus.loggedIn) {
      return AppScaffold(
        // Home draws its own blue hero under the status bar.
        header: switch (_index) {
          0 => null,
          1 => const AppHeader(title: 'Carriera'),
          2 => const AppHeader(title: 'Biblioteche'),
          _ => const AppHeader(title: 'Profilo'),
        },
        body: IndexedStack(
          index: _index,
          children: [
            HomeScreen(onOpenCareer: () => setState(() => _index = 1)),
            const CareerScreen(),
            if (_visited.contains(2))
              const LibraryScreen()
            else
              const SizedBox.shrink(),
            const ProfileScreen(),
          ],
        ),
        footer: AppBottomNav(
          items: _items,
          index: _index,
          onChange: (index) => setState(() {
            _index = index;
            _visited.add(index);
          }),
        ),
      );
    }

    if (auth.isLoading && !auth.hasValue) {
      return ColoredBox(
        color: context.colors.background,
        child: const Center(child: AppSpinner()),
      );
    }

    return const LoginScreen();
  }
}
