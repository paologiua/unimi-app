import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radii.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';
import 'app_pressable.dart';

/// A soft "clay" surface: rounded, lifted by a warm shadow.
///
/// forui's FCard has a fixed title/subtitle layout, so the clay surface is
/// drawn here; everything inside a card still uses forui-backed primitives.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onPress,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.tint,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onPress;
  final EdgeInsetsGeometry padding;

  /// Fills the card with a pastel tint instead of the card colour.
  final AppTint? tint;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tint?.background ?? colors.card,
        borderRadius: AppRadii.lgAll,
        border: Border.all(
          color: tint == null ? colors.border.withValues(alpha: 0.6) : const Color(0x00000000),
        ),
        boxShadow: AppShadows.clay(colors),
      ),
      child: child,
    );

    if (onPress == null) return surface;
    return AppPressable(onPress: onPress, semanticLabel: semanticLabel, child: surface);
  }
}
