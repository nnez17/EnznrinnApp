import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

class AppSheetAction {
  const AppSheetAction({
    required this.label,
    required this.onPressed,
    this.destructive = false,
    this.cancel = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool destructive;
  final bool cancel;
}

/// Native-feeling modal bottom sheet: dimmed backdrop, rounded top corners,
/// drag handle, safe-area padding, and blurred glass panel in glass modes.
Future<void> showAppActionSheet(
  BuildContext context, {
  String? title,
  String? message,
  Widget? content,
  required List<AppSheetAction> actions,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: const Color(0x00000000),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => AppActionSheet(
      title: title,
      message: message,
      content: content,
      actions: actions,
    ),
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
            begin: const Offset(0, 0.12),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class AppActionSheet extends StatelessWidget {
  const AppActionSheet({
    super.key,
    this.title,
    this.message,
    this.content,
    required this.actions,
  });

  final String? title;
  final String? message;
  final Widget? content;
  final List<AppSheetAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final isLiquid = theme.style == AppAppearance.liquidGlass;
    final glass = theme.usesGlassSurfaces;
    final blurEnabled = theme.appearance.blurEnabled;

    final sheetBody = Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        bottomInset + AppSpacing.base,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 5,
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.textTertiary,
              borderRadius: AppRadius.pillAll,
            ),
          ),
          if (title != null || message != null || content != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base,
                vertical: AppSpacing.md,
              ),
              child: Column(
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: AppTypography.headline
                          .copyWith(color: colors.textPrimary),
                      textAlign: TextAlign.center,
                    ),
                  if (message != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      message!,
                      style: AppTypography.footnote.copyWith(
                        color: colors.textSecondary,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (content != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    content!,
                  ],
                ],
              ),
            ),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0 && !actions[i].cancel)
              Container(height: 0.5, color: colors.separator),
            if (actions[i].cancel) const SizedBox(height: AppSpacing.sm),
            _SheetButton(action: actions[i]),
          ],
        ],
      ),
    );

    Widget sheet;
    if (isLiquid && blurEnabled) {
      sheet = LiquidGlass.auto(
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
      sheet = Container(
        decoration: BoxDecoration(
          color: glass
              ? colors.glassTint
                  .withValues(alpha: theme.glass.tintOpacity(colors))
              : colors.surfaceElevated,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          border: glass
              ? Border.all(
                  color: colors.glassBorder
                      .withValues(alpha: theme.glass.borderOpacity(colors)),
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
        sheet = ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: theme.glass.blurSigma,
              sigmaY: theme.glass.blurSigma,
            ),
            child: sheet,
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: sheet,
          ),
        ),
      ],
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({required this.action});

  final AppSheetAction action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = action.destructive
        ? colors.error
        : action.cancel
            ? colors.textPrimary
            : colors.primary;

    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Navigator.of(context).maybePop();
          // Let the sheet close before running the action so navigation and
          // dialogs opened by the action are not stacked under it.
          Future<void>.delayed(
            const Duration(milliseconds: 180),
            action.onPressed,
          );
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
          decoration: action.cancel
              ? BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.mediumAll,
                )
              : null,
          alignment: Alignment.center,
          child: Text(
            action.label,
            style: AppTypography.headline.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
