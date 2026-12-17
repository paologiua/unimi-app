import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../theme/app_theme.dart';

/// One destination of [AppBottomNav].
class AppNavItem {
  const AppNavItem({required this.label, required this.icon, required this.activeIcon});

  final String label;
  final IconData icon;

  /// Shown when the destination is selected (the `_fill` Remix variant).
  final IconData activeIcon;
}

/// Bottom navigation bar with at most five destinations.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.index, required this.onChange})
      : assert(items.length <= 5);

  final List<AppNavItem> items;
  final int index;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    // forui colours the selected item with the primary colour, too light
    // for small text on the cream background: use the text-safe orange.
    final selected = context.colors.primaryText;
    return FBottomNavigationBar(
      index: index,
      onChange: onChange,
      safeAreaBottom: true,
      children: [
        for (final (i, item) in items.indexed)
          FBottomNavigationBarItem(
            icon: i == index ? Icon(item.activeIcon, color: selected) : Icon(item.icon),
            label: i == index
                ? Text(item.label, style: TextStyle(color: selected))
                : Text(item.label),
          ),
      ],
    );
  }
}
