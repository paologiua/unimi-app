import 'package:flutter/widgets.dart';

/// Durations and curves. Exits are faster than entrances.
abstract final class AppMotion {
  static const Duration press = Duration(milliseconds: 150);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration stagger = Duration(milliseconds: 60);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Light overshoot for playful entrances (not for dense data).
  static const Curve playful = Cubic(0.34, 1.4, 0.64, 1);

  /// Whether the user asked the system to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
