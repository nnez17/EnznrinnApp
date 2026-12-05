import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';

class _Destination {
  const _Destination({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

const List<_Destination> _destinations = [
  _Destination(
    icon: CupertinoIcons.bag,
    activeIcon: CupertinoIcons.bag_fill,
    label: 'Tabungan',
  ),
  _Destination(
    icon: CupertinoIcons.gift,
    activeIcon: CupertinoIcons.gift_fill,
    label: 'Wishlist',
  ),
  _Destination(
    icon: CupertinoIcons.book,
    activeIcon: CupertinoIcons.book_fill,
    label: 'Diary',
  ),
  _Destination(
    icon: CupertinoIcons.drop,
    activeIcon: CupertinoIcons.drop_fill,
    label: 'Siklus',
  ),
  _Destination(
    icon: CupertinoIcons.gear,
    activeIcon: CupertinoIcons.gear_solid,
    label: 'Pengaturan',
  ),
];

/// Floating bottom navigation (DESIGN.md §5).
///
/// One capsule, five destinations, and a selection pill that slides between
/// them. Modern iOS: solid elevated capsule. Liquid Glass: superellipse capsule
/// with a shared backdrop blur, specular rim and a bright travelling pill.
/// Regular Glass: the same shape without the specular layers.
class AppNavigationBar extends StatelessWidget {
  const AppNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final blurEnabled = theme.appearance.blurEnabled;
    final isLiquid = theme.style == AppAppearance.liquidGlass;
    final isGlass = theme.usesGlassSurfaces;
    final dark = colors.isDark;

    final radius = BorderRadius.circular(AppRadius.floating);
    final rim = isLiquid
        ? colors.glassHighlight.withValues(alpha: theme.glass.rimOpacity(colors))
        : isGlass
        ? colors.glassBorder.withValues(
            alpha: theme.glass.borderOpacity(colors),
          )
        : colors.border.withValues(alpha: dark ? 0.9 : 0.5);

    final tint = isGlass
        ? colors.glassTint.withValues(alpha: theme.glass.tintOpacity(colors))
        : colors.surfaceElevated;

    Widget content = DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          side: BorderSide(
            color: rim,
            width: isLiquid ? theme.glass.rimWidth : 0.9,
          ),
          borderRadius: radius,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isLiquid
              ? [
                  // Light entering the top of the capsule.
                  Color.alphaBlend(
                    colors.glassHighlight.withValues(
                      alpha: theme.glass.highlightOpacity * 0.22,
                    ),
                    tint,
                  ),
                  tint,
                ]
              : [tint, tint],
        ),
        shadows: [
          BoxShadow(
            color: colors.shadow.withValues(
              alpha: isGlass
                  ? theme.glass.shadowOpacity(colors) + 0.06
                  : (dark ? 0.5 : 0.12),
            ),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (isLiquid)
            Positioned(
              left: AppRadius.floating * 0.8,
              right: AppRadius.floating * 0.8,
              top: 1,
              height: 1.4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.pillAll,
                  gradient: LinearGradient(
                    colors: [
                      colors.glassHighlight.withValues(alpha: 0),
                      colors.glassHighlight.withValues(
                        alpha: theme.glass.rimOpacity(colors),
                      ),
                      colors.glassHighlight.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = constraints.maxWidth / _destinations.length;
            return SizedBox(
              height: 50,
              child: Stack(
                children: [
                  // Selection pill, animated between destinations.
                  AnimatedPositioned(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 320),
                    curve: Curves.easeOutBack,
                    left: itemWidth * currentIndex + itemWidth * 0.14,
                    top: 3,
                    width: itemWidth * 0.72,
                    height: 44,
                    child: _SelectionPill(
                      accent: colors.primary,
                      isLiquid: isLiquid,
                      dark: dark,
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < _destinations.length; i++)
                        Expanded(
                          child: _NavItem(
                            destination: _destinations[i],
                            selected: i == currentIndex,
                            onTap: () => onSelect(i),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
            },
            ),
          ),
        ],
      ),
    );

    if (isGlass && blurEnabled) {
      content = ClipRSuperellipse(
        borderRadius: radius,
        child: BackdropFilter.grouped(
          // Same recipe as LiquidGlassSurface: blur + saturation, so the bar
          // picks up the colour scrolling underneath it instead of going grey.
          filter: isLiquid
              ? ImageFilter.compose(
                  outer: ImageFilter.blur(
                    sigmaX: theme.glass.blurSigma * 1.1,
                    sigmaY: theme.glass.blurSigma * 1.1,
                  ),
                  inner: const ColorFilter.matrix(_navSaturate),
                )
              : ImageFilter.blur(
                  sigmaX: theme.glass.blurSigma * 1.1,
                  sigmaY: theme.glass.blurSigma * 1.1,
                ),
          child: content,
        ),
      );
    } else {
      content = ClipRSuperellipse(borderRadius: radius, child: content);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        bottomInset > 0 ? bottomInset - 4 : AppSpacing.md,
      ),
      child: content,
    );
  }
}

/// Saturation 2.2 as a colour matrix, matching LiquidGlassSurface.
const List<double> _navSaturate = [
  2.0746, -0.5662, -0.5084, 0, 0, //
  -0.5084, 2.0746, -0.5662, 0, 0, //
  -0.5662, -0.5084, 2.0746, 0, 0, //
  0, 0, 0, 1, 0, //
];

class _SelectionPill extends StatelessWidget {
  const _SelectionPill({
    required this.accent,
    required this.isLiquid,
    required this.dark,
  });

  final Color accent;
  final bool isLiquid;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: RoundedSuperellipseBorder(
          side: isLiquid
              ? BorderSide(
                  color: accent.withValues(alpha: dark ? 0.45 : 0.30),
                  width: 0.8,
                )
              : BorderSide.none,
          borderRadius: AppRadius.mediumAll,
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            accent.withValues(alpha: dark ? 0.30 : 0.20),
            accent.withValues(alpha: dark ? 0.18 : 0.11),
          ],
        ),
        shadows: isLiquid
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: dark ? 0.35 : 0.22),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = colors.primary;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              duration: duration,
              curve: Curves.easeOutBack,
              scale: selected ? 1.08 : 1,
              child: Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 22,
                color: selected ? accent : colors.tabInactive,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: Curves.easeOutCubic,
              style: TextStyle(
                fontFamily: 'SFProRounded',
                fontSize: 9.5,
                height: 1.1,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? accent : colors.tabInactive,
              ),
              child: Text(destination.label),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sliver spacer sized to clear the floating navigation bar.
class NavBarClearance extends StatelessWidget {
  const NavBarClearance({super.key});

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: SizedBox(
      height:
          AppSpacing.navClearance -
          AppSpacing.screen +
          MediaQuery.paddingOf(context).bottom,
    ),
  );
}
