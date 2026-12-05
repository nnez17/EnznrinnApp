import 'package:flutter/widgets.dart';

/// Color tokens from DESIGN.md §3.2. Every feature reads colors from the
/// active [AppColors] — never a literal hex.
@immutable
class AppColors {
  const AppColors({
    required this.name,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.primary,
    required this.primaryLight,
    required this.secondary,
    required this.success,
    required this.successLight,
    required this.warning,
    required this.warningLight,
    required this.error,
    required this.errorLight,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.border,
    required this.separator,
    required this.shadow,
    required this.overlay,
    required this.income,
    required this.expense,
    required this.tabInactive,
    required this.glassTint,
    required this.glassBorder,
    required this.glassHighlight,
  });

  final String name;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color primary;
  final Color primaryLight;
  final Color secondary;
  final Color success;
  final Color successLight;
  final Color warning;
  final Color warningLight;
  final Color error;
  final Color errorLight;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color border;
  final Color separator;
  final Color shadow;
  final Color overlay;
  final Color income;
  final Color expense;
  final Color tabInactive;

  /// Base tint of glass materials before the appearance-specific opacity.
  final Color glassTint;
  final Color glassBorder;
  final Color glassHighlight;

  bool get isDark => brightness == Brightness.dark;

  /// Turns a fixed light pastel (server-supplied phase colours) into a surface
  /// that belongs to the active theme. In light mode it is the pastel itself;
  /// in dark mode the pastel is used as a tint over the elevated surface, so
  /// the hue survives without a glowing light block on a black page.
  Color pastelSurface(Color pastel) => isDark
      ? Color.alphaBlend(pastel.withValues(alpha: 0.16), surface)
      : pastel;

  /// A low-alpha wash of [color] that works on both backgrounds. Dark mode
  /// needs a stronger alpha for the same perceived tint, so soft fills read as
  /// deliberate instead of muddy.
  Color soft(Color color, {double alpha = 0.13}) =>
      color.withValues(alpha: isDark ? alpha + 0.07 : alpha);

  /// Ensures a semantic token (like Kharin's pastel `#CFE1B9` success or
  /// `#FFD699` warning) remains legible when used for text or icons on
  /// [surfaceElevated].
  Color readable(Color token) {
    if (isDark) return token;
    final lum = token.computeLuminance();
    if (lum <= 0.42) return token;
    final t = ((lum - 0.35) * 1.15).clamp(0.25, 0.62);
    return Color.lerp(token, const Color(0xFF000000), t) ?? token;
  }

  /// High-contrast foreground color on top of a filled primary button or badge.
  Color get onPrimary => const Color(0xFFFFFFFF);

  static const AppColors light = AppColors(
    name: 'light',
    brightness: Brightness.light,
    background: Color(0xFFF2F2F7),
    surface: Color(0xFFF2F2F7),
    surfaceElevated: Color(0xFFFFFFFF),
    primary: Color(0xFF007AFF),
    primaryLight: Color(0xFFE8F0FE),
    secondary: Color(0xFF5856D6),
    success: Color(0xFF34C759),
    successLight: Color(0xFFE8F5E9),
    warning: Color(0xFFFF9F0A),
    warningLight: Color(0xFFFFF3E0),
    error: Color(0xFFFF3B30),
    errorLight: Color(0xFFFDEDEC),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF8E8E93),
    // Not #C7C7CC: that is a *fill* tone, and as text on white it lands at
    // ~1.6:1. Captions still need to be readable.
    textTertiary: Color(0xFF9A9AA0),
    border: Color(0xFFE5E5EA),
    separator: Color(0xFFE5E5EA),
    shadow: Color(0x14000000),
    overlay: Color(0x66000000),
    income: Color(0xFF34C759),
    expense: Color(0xFFFF3B30),
    tabInactive: Color(0xFF8E8E93),
    glassTint: Color(0xFFFFFFFF),
    glassBorder: Color(0xFFFFFFFF),
    glassHighlight: Color(0xFFFFFFFF),
  );

  static const AppColors dark = AppColors(
    name: 'dark',
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    surfaceElevated: Color(0xFF2C2C2E),
    primary: Color(0xFF0A84FF),
    primaryLight: Color(0xFF0E2A45),
    secondary: Color(0xFF5E5CE6),
    success: Color(0xFF30D158),
    successLight: Color(0xFF1B3D2E),
    warning: Color(0xFFFF9F0A),
    warningLight: Color(0xFF4D3300),
    error: Color(0xFFFF453A),
    errorLight: Color(0xFF4D1A1A),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFA8A8AE),
    // Tertiary sits on glass slabs, not on flat black: too dark and the
    // "Saldo …" captions disappear into the material.
    textTertiary: Color(0xFF8E8E96),
    border: Color(0xFF38383A),
    separator: Color(0xFF38383A),
    shadow: Color(0x4D000000),
    overlay: Color(0x99000000),
    income: Color(0xFF30D158),
    expense: Color(0xFFFF453A),
    tabInactive: Color(0xFF8E8E93),
    glassTint: Color(0xFF2C2C2E),
    glassBorder: Color(0xFFFFFFFF),
    glassHighlight: Color(0xFFFFFFFF),
  );

  static const AppColors kharin = AppColors(
    name: 'kharin',
    brightness: Brightness.light,
    background: Color(0xFFF2F2F7),
    surface: Color(0xFFF2F2F7),
    surfaceElevated: Color(0xFFFFFFFF),
    primary: Color(0xFFFC809F),
    primaryLight: Color(0xFFFFE0EB),
    secondary: Color(0xFFE88BA5),
    success: Color(0xFFCFE1B9),
    successLight: Color(0xFFEEF5E6),
    warning: Color(0xFFFFD699),
    warningLight: Color(0xFFFFF3E0),
    error: Color(0xFFD47A7A),
    errorLight: Color(0xFFFDEDEC),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF8E8E93),
    textTertiary: Color(0xFF9A9AA0),
    border: Color(0xFFE5E5EA),
    separator: Color(0xFFE5E5EA),
    shadow: Color(0x1AFC809F),
    overlay: Color(0x66000000),
    income: Color(0xFFCFE1B9),
    expense: Color(0xFFD47A7A),
    tabInactive: Color(0xFF8E8E93),
    glassTint: Color(0xFFFFFFFF),
    glassBorder: Color(0xFFFFFFFF),
    glassHighlight: Color(0xFFFFFFFF),
  );

  /// Accent used for per-user identity (Noval/Kharin), independent of theme.
  static const Color noval = Color(0xFF007AFF);
  static const Color kharinUser = Color(0xFFFF2D55);

  /// Cycle phase palette (global.css @theme).
  static const Color phaseMenstruation = Color(0xFFD9535C);
  static const Color phaseFollicular = Color(0xFF4E9A3F);
  static const Color phaseOvulation = Color(0xFFB8860B);
  static const Color phaseLuteal = Color(0xFF8A63B8);
  static const Color phaseMenstruationBg = Color(0xFFFDE8EA);
  static const Color phaseFollicularBg = Color(0xFFEAF5E6);
  static const Color phaseOvulationBg = Color(0xFFFDF6DF);
  static const Color phaseLutealBg = Color(0xFFF1EBF9);
}
