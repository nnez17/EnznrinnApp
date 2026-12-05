import 'package:flutter/widgets.dart';

import 'package:enznrinn/core/design/tokens/app_colors.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Everything a widget needs to paint itself: colors, typography, and the
/// active appearance material. Provided through [AppThemeScope].
@immutable
class AppTheme {
  const AppTheme({
    required this.mode,
    required this.colors,
    required this.appearance,
  });

  final AppThemeMode mode;
  final AppColors colors;
  final AppearanceSpec appearance;

  AppAppearance get style => appearance.appearance;
  bool get isGlass => appearance.isGlass;
  GlassTokens get glass => appearance.glass;

  /// Whether surfaces should be painted as glass material.
  bool get usesGlassSurfaces => style != AppAppearance.modernIOS;

  AppTheme copyWith({AppThemeMode? mode, bool? blurEnabled}) {
    final nextMode = mode ?? this.mode;
    return AppTheme(
      mode: nextMode,
      colors: nextMode.colors,
      appearance: AppearanceSpec.resolve(
        appearance.appearance,
        blurEnabled: blurEnabled ?? appearance.blurEnabled,
      ),
    );
  }

  static AppTheme resolve(AppThemeMode mode, AppAppearance appearance,
          {bool blurEnabled = true}) =>
      AppTheme(
        mode: mode,
        colors: mode.colors,
        appearance: AppearanceSpec.resolve(appearance, blurEnabled: blurEnabled),
      );
}

/// Inherited theme scope. Rebuilds dependents only when the [AppTheme] value
/// changes (identity compare via [updateShouldNotify]).
class AppThemeScope extends InheritedWidget {
  const AppThemeScope({super.key, required this.theme, required super.child});

  final AppTheme theme;

  static AppTheme of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppThemeScope missing above this widget');
    return scope!.theme;
  }

  /// Non-listening read for callbacks that run outside build.
  static AppTheme read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'AppThemeScope missing above this widget');
    return scope!.theme;
  }

  @override
  bool updateShouldNotify(AppThemeScope oldWidget) => oldWidget.theme != theme;
}

/// Convenience extension used throughout feature widgets.
extension AppThemeContext on BuildContext {
  AppTheme get theme => AppThemeScope.of(this);
  AppColors get colors => AppThemeScope.of(this).colors;
  AppearanceSpec get appearance => AppThemeScope.of(this).appearance;
  bool get usesGlass => AppThemeScope.of(this).usesGlassSurfaces;

  /// Standard screen padding (horizontal) plus top safe area.
  EdgeInsets get screenPadding => EdgeInsets.fromLTRB(
        AppSpacing.screen,
        MediaQuery.paddingOf(this).top + AppSpacing.md,
        AppSpacing.screen,
        AppSpacing.navClearance + MediaQuery.paddingOf(this).bottom,
      );

  TextStyle textStyle(TextStyle base, {Color? color}) =>
      base.copyWith(color: color ?? colors.textPrimary);
}

/// Shared text helpers so features do not hand-roll styles.
extension AppTextStyles on AppTheme {
  TextStyle get display => AppTypography.display.copyWith(color: colors.textPrimary);
  TextStyle get largeTitle =>
      AppTypography.largeTitle.copyWith(color: colors.textPrimary);
  TextStyle get title1 => AppTypography.title1.copyWith(color: colors.textPrimary);
  TextStyle get title2 => AppTypography.title2.copyWith(color: colors.textPrimary);
  TextStyle get title3 => AppTypography.title3.copyWith(color: colors.textPrimary);
  TextStyle get headline =>
      AppTypography.headline.copyWith(color: colors.textPrimary);
  TextStyle get body => AppTypography.body.copyWith(color: colors.textPrimary);
  TextStyle get callout =>
      AppTypography.callout.copyWith(color: colors.textPrimary);
  TextStyle get subheadline =>
      AppTypography.subheadline.copyWith(color: colors.textPrimary);
  TextStyle get footnote =>
      AppTypography.footnote.copyWith(color: colors.textSecondary);
  TextStyle get caption => AppTypography.caption.copyWith(color: colors.textSecondary);
  TextStyle get label => AppTypography.label.copyWith(color: colors.textSecondary);
  TextStyle get labelSmall =>
      AppTypography.labelSmall.copyWith(color: colors.textSecondary);
}
