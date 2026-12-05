import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

/// Opens a themed modal bottom sheet: dimmed backdrop, rounded top corners,
/// drag handle, keyboard-safe, glass panel in glass appearances.
Future<T?> showAppModalSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: const Color(0x00000000),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, _, _) => _SheetHost(builder: builder),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.10),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _SheetHost extends StatelessWidget {
  const _SheetHost({required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final isLiquid = theme.style == AppAppearance.liquidGlass;
    final glass = theme.usesGlassSurfaces;
    final blurEnabled = theme.appearance.blurEnabled;
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final sheetBody = Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 5,
            margin: const EdgeInsets.only(top: AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.textTertiary,
              borderRadius: AppRadius.pillAll,
            ),
          ),
          Flexible(child: builder(context)),
        ],
      ),
    );

    Widget panel;
    if (isLiquid && blurEnabled) {
      panel = LiquidGlass.auto(
        settings: LiquidGlassSettings.ios27Regular(
          brightness: colors.brightness,
          tintAmount: theme.glass.tintOpacity(colors).clamp(0.0, 1.0),
        ),
        appearance: LiquidGlassAppearance.ios27Regular(
          brightness: colors.brightness,
          tint: colors.primary.withValues(alpha: colors.isDark ? 0.14 : 0.08),
        ),
        shape: const LiquidRoundedSuperellipse(borderRadius: AppRadius.xl),
        child: sheetBody,
      );
    } else {
      panel = Container(
        decoration: BoxDecoration(
          color: glass
              ? colors.glassTint.withValues(
                  alpha: theme.glass.tintOpacity(colors),
                )
              : colors.surfaceElevated,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          border: glass
              ? Border.all(
                  color: colors.glassBorder.withValues(
                    alpha: theme.glass.borderOpacity(colors),
                  ),
                  width: 0.8,
                )
              : Border(
                  top: BorderSide(
                    color: colors.separator.withValues(alpha: 0.6),
                    width: 0.5,
                  ),
                ),
        ),
        child: sheetBody,
      );

      if (glass && blurEnabled) {
        panel = ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: theme.glass.blurSigma,
              sigmaY: theme.glass.blurSigma,
            ),
            child: panel,
          ),
        );
      }
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: ColoredBox(color: colors.overlay),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.only(bottom: viewInsets.bottom),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: panel,
            ),
          ),
        ),
      ],
    );
  }
}

/// Standard sheet body: title block, scrollable content, action row.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    required this.children,
    this.actions,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.soft(iconColor ?? colors.primary),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: iconColor ?? colors.primary),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Text(title, style: theme.title3, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, style: theme.footnote, textAlign: TextAlign.center),
          ],
          const SizedBox(height: AppSpacing.lg),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (var i = 0; i < actions!.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(child: actions![i]),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
