import 'package:material_ui/material_ui.dart';

/// A pastel tint: a soft background with a readable foreground on top.
@immutable
class AppTint {
  const AppTint({required this.background, required this.foreground});

  final Color background;
  final Color foreground;

  static AppTint lerp(AppTint a, AppTint b, double t) => AppTint(
        background: Color.lerp(a.background, b.background, t)!,
        foreground: Color.lerp(a.foreground, b.foreground, t)!,
      );
}

/// Semantic colour tokens of the app, for the light and the dark theme.
///
/// Source of truth: `design-system/unimi-app/MASTER.md`. Widgets read them
/// with `context.colors`, never with raw hex values.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.background,
    required this.foreground,
    required this.heading,
    required this.card,
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.primarySoft,
    required this.onPrimarySoft,
    required this.accent,
    required this.onAccent,
    required this.muted,
    required this.mutedForeground,
    required this.border,
    required this.destructive,
    required this.onDestructive,
    required this.success,
    required this.shadow,
    required this.orange,
    required this.blue,
    required this.green,
    required this.purple,
  });

  final Brightness brightness;

  /// Page background.
  final Color background;

  /// Body text.
  final Color foreground;

  /// Big titles and emphasis (warm brown in light, cream in dark).
  final Color heading;

  /// Surfaces that sit on [background]: cards, tiles, sheets.
  final Color card;

  /// Brand orange: main actions, selection.
  final Color primary;
  final Color onPrimary;

  /// Orange that is readable as text or a small icon on [background]
  /// (4.5:1), for selected states.
  final Color primaryText;

  /// Pale orange for secondary buttons and highlights.
  final Color primarySoft;
  final Color onPrimarySoft;

  /// Trust blue: links and secondary calls to action.
  final Color accent;
  final Color onAccent;

  final Color muted;
  final Color mutedForeground;
  final Color border;
  final Color destructive;
  final Color onDestructive;
  final Color success;

  /// Base colour of the soft "clay" shadows.
  final Color shadow;

  /// Pastel tints for badges, stat cards and icons.
  final AppTint orange;
  final AppTint blue;
  final AppTint green;
  final AppTint purple;

  static const light = AppColors(
    brightness: Brightness.light,
    background: Color(0xFFFFF7ED),
    foreground: Color(0xFF1C1917),
    heading: Color(0xFF9A3412),
    card: Color(0xFFFFFFFF),
    primary: Color(0xFFF97316),
    onPrimary: Color(0xFF0F172A),
    primaryText: Color(0xFFC2410C),
    primarySoft: Color(0xFFFFEDD5),
    onPrimarySoft: Color(0xFF9A3412),
    accent: Color(0xFF2563EB),
    onAccent: Color(0xFFFFFFFF),
    muted: Color(0xFFF5EFE8),
    mutedForeground: Color(0xFF57534E),
    border: Color(0xFFFED7AA),
    destructive: Color(0xFFDC2626),
    onDestructive: Color(0xFFFFFFFF),
    success: Color(0xFF15803D),
    shadow: Color(0xFF9A3412),
    orange: AppTint(background: Color(0xFFFFEDD5), foreground: Color(0xFF9A3412)),
    blue: AppTint(background: Color(0xFFDBEAFE), foreground: Color(0xFF1E40AF)),
    green: AppTint(background: Color(0xFFDCFCE7), foreground: Color(0xFF166534)),
    purple: AppTint(background: Color(0xFFEDE9FE), foreground: Color(0xFF5B21B6)),
  );

  static const dark = AppColors(
    brightness: Brightness.dark,
    background: Color(0xFF1A1410),
    foreground: Color(0xFFFAF5EF),
    heading: Color(0xFFFFEDD5),
    card: Color(0xFF261D17),
    primary: Color(0xFFFB923C),
    onPrimary: Color(0xFF1A1410),
    primaryText: Color(0xFFFB923C),
    primarySoft: Color(0xFF3D2A1C),
    onPrimarySoft: Color(0xFFFED7AA),
    accent: Color(0xFF60A5FA),
    onAccent: Color(0xFF0F172A),
    muted: Color(0xFF2E241D),
    mutedForeground: Color(0xFFCFC6BD),
    border: Color(0xFF4A3426),
    destructive: Color(0xFFF87171),
    onDestructive: Color(0xFF1A1410),
    success: Color(0xFF4ADE80),
    shadow: Color(0xFF000000),
    orange: AppTint(background: Color(0xFF43291A), foreground: Color(0xFFFDBA74)),
    blue: AppTint(background: Color(0xFF1E2A44), foreground: Color(0xFF93C5FD)),
    green: AppTint(background: Color(0xFF173324), foreground: Color(0xFF86EFAC)),
    purple: AppTint(background: Color(0xFF2E2347), foreground: Color(0xFFC4B5FD)),
  );

  bool get isDark => brightness == Brightness.dark;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      background: c(background, other.background),
      foreground: c(foreground, other.foreground),
      heading: c(heading, other.heading),
      card: c(card, other.card),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      primaryText: c(primaryText, other.primaryText),
      primarySoft: c(primarySoft, other.primarySoft),
      onPrimarySoft: c(onPrimarySoft, other.onPrimarySoft),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      muted: c(muted, other.muted),
      mutedForeground: c(mutedForeground, other.mutedForeground),
      border: c(border, other.border),
      destructive: c(destructive, other.destructive),
      onDestructive: c(onDestructive, other.onDestructive),
      success: c(success, other.success),
      shadow: c(shadow, other.shadow),
      orange: AppTint.lerp(orange, other.orange, t),
      blue: AppTint.lerp(blue, other.blue, t),
      green: AppTint.lerp(green, other.green, t),
      purple: AppTint.lerp(purple, other.purple, t),
    );
  }
}
