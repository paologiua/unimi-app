import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Soft "clay" shadows: a wide tinted glow plus a tight contact shadow.
abstract final class AppShadows {
  static List<BoxShadow> clay(AppColors colors) => [
        BoxShadow(
          color: colors.shadow.withValues(alpha: colors.isDark ? 0.45 : 0.10),
          offset: const Offset(0, 8),
          blurRadius: 24,
          spreadRadius: -6,
        ),
        BoxShadow(
          color: colors.shadow.withValues(alpha: colors.isDark ? 0.35 : 0.06),
          offset: const Offset(0, 2),
          blurRadius: 4,
        ),
      ];

  /// Lower shadow for pressed surfaces.
  static List<BoxShadow> pressed(AppColors colors) => [
        BoxShadow(
          color: colors.shadow.withValues(alpha: colors.isDark ? 0.35 : 0.08),
          offset: const Offset(0, 2),
          blurRadius: 8,
          spreadRadius: -2,
        ),
      ];
}
