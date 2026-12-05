import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';

import 'package:enznrinn/core/design/effects/liquid_glass_surface.dart';
import 'package:enznrinn/core/design/effects/regular_glass_surface.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_shadows.dart';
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
/// - Modern iOS: clean solid elevated capsule with hairline border & minimal elevation.
/// - Liquid Glass: iOS 27 `liquid_glass_renderer` capsule with `LiquidGlassBlendGroup`,
///   `LiquidStretch`, `GlassGlow`, and an interactive refracting loupe on drag/switch.
/// - Regular Glass: conventional `RegularGlassSurface` translucent capsule.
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
    final dark = colors.isDark;
    final isLiquid = theme.style == AppAppearance.liquidGlass;
    final isRegular = theme.style == AppAppearance.regularGlass;

    final Widget bar;
    if (isLiquid && theme.appearance.blurEnabled) {
      bar = _LiquidGlassNavBar(
        currentIndex: currentIndex,
        onSelect: onSelect,
      );
    } else if (isLiquid) {
      bar = LiquidGlassSurface(
        radius: AppRadius.floating,
        blurEnabled: false,
        child: _StandardNavContent(
          currentIndex: currentIndex,
          onSelect: onSelect,
          isLiquid: true,
        ),
      );
    } else if (isRegular) {
      bar = RegularGlassSurface(
        radius: AppRadius.floating,
        child: _StandardNavContent(
          currentIndex: currentIndex,
          onSelect: onSelect,
          isLiquid: false,
        ),
      );
    } else {
      final radius = BorderRadius.circular(AppRadius.floating);
      bar = DecoratedBox(
        decoration: ShapeDecoration(
          shape: RoundedSuperellipseBorder(
            side: BorderSide(
              color: dark
                  ? colors.border.withValues(alpha: 0.55)
                  : colors.separator.withValues(alpha: 0.75),
              width: 0.5,
            ),
            borderRadius: radius,
          ),
          color: colors.surfaceElevated,
          shadows: AppShadows.floatingNav(colors),
        ),
        child: ClipRSuperellipse(
          borderRadius: radius,
          child: _StandardNavContent(
            currentIndex: currentIndex,
            onSelect: onSelect,
            isLiquid: false,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        bottomInset > 0 ? bottomInset - 4 : AppSpacing.md,
      ),
      child: bar,
    );
  }
}

/// iOS 27 Liquid Glass tab bar inspired by `liquid_glass_renderer`'s
/// `LoupeTabBar`: neutral `ios27Regular` glass capsule, `LiquidStretch`,
/// `GlassGlow`, resting platter, and a clear refracting loupe while dragging or
/// switching tabs.
class _LiquidGlassNavBar extends StatefulWidget {
  const _LiquidGlassNavBar({
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  State<_LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<_LiquidGlassNavBar>
    with TickerProviderStateMixin {
  static const _barHeight = 60.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 6, vertical: 4);
  static const _shadows = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 24, offset: Offset(0, 8)),
  ];
  static const _loupeSettings = LiquidGlassSettings(
    refractionHeight: 15,
    refractionAmount: 10,
    refractionFitsShape: false,
    dispersion: -0.3,
    frost: 0,
    contourStrength: 0.3,
    backdropShrink: 0.14,
  );

  late final AnimationController _pos = AnimationController(
    vsync: this,
    lowerBound: 0,
    upperBound: (_destinations.length - 1).toDouble(),
    value: widget.currentIndex.toDouble(),
  );
  late final AnimationController _loupe = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 240),
  );
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _pos.addStatusListener(_onPosStatus);
  }

  @override
  void didUpdateWidget(_LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex && !_dragging) {
      _animateTo(widget.currentIndex);
    }
  }

  @override
  void dispose() {
    _pos
      ..removeStatusListener(_onPosStatus)
      ..dispose();
    _loupe.dispose();
    super.dispose();
  }

  void _onPosStatus(AnimationStatus status) {
    if (!status.isAnimating && !_dragging) {
      _loupe.reverse();
    }
  }

  void _animateTo(int index) {
    final target = index.toDouble().clamp(0.0, (_destinations.length - 1).toDouble());
    if (MediaQuery.disableAnimationsOf(context)) {
      _pos.value = target;
      _loupe.value = 0;
      return;
    }
    if ((_pos.value - target).abs() > 0.01) {
      _loupe.forward();
    }
    _pos.animateTo(
      target,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _selectTab(int index) {
    _animateTo(index);
    widget.onSelect(index);
  }

  int _indexAt(double dx, double width) {
    final slot = (width - _padding.horizontal) / _destinations.length;
    if (slot <= 0) return widget.currentIndex;
    return ((dx - _padding.left) / slot)
        .floor()
        .clamp(0, _destinations.length - 1);
  }

  void _updateDrag(double dx, double width) {
    final slot = (width - _padding.horizontal) / _destinations.length;
    if (slot <= 0) return;
    final next = ((dx - _padding.left) / slot - 0.5)
        .clamp(0.0, (_destinations.length - 1).toDouble());
    _pos.value = next;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = colors.isDark;
    final platterColor =
        dark ? const Color(0x26FFFFFF) : const Color(0x14000000);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final slot = (width - _padding.horizontal) / _destinations.length;
        final pillWidth = slot;
        final pillHeight = _barHeight - _padding.vertical;

        return LiquidGlassLayer(
          useBackdropGroup: BackdropGroup.of(context) != null,
          settings: LiquidGlassSettings.ios27Clear(frost: 3.5),
          defaultAppearance: const LiquidGlassAppearance.ios27Clear(),
          child: LiquidGlassBlendGroup(
            blend: 12,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) {
                setState(() => _dragging = true);
                _loupe.forward();
                _updateDrag(d.localPosition.dx, width);
              },
              onHorizontalDragUpdate: (d) =>
                  _updateDrag(d.localPosition.dx, width),
              onHorizontalDragEnd: (d) {
                final target = _pos.value.round().clamp(
                      0,
                      _destinations.length - 1,
                    );
                setState(() => _dragging = false);
                _selectTab(target);
              },
              onHorizontalDragCancel: () {
                setState(() => _dragging = false);
                _animateTo(widget.currentIndex);
              },
              onTapUp: (d) => _selectTab(_indexAt(d.localPosition.dx, width)),
              child: LiquidStretch(
                interactionScale: 1.03,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_pos, _loupe]),
                  builder: (context, child) {
                    final pillLeft = _padding.left + _pos.value * slot;
                    final loupeT = Curves.easeOutCubic.transform(_loupe.value);
                    final platterOpacity = (1.0 - loupeT).clamp(0.0, 1.0);

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        LiquidGlass.grouped(
                          shape: const LiquidRoundedSuperellipse(
                            borderRadius: _barHeight / 2,
                          ),
                          shadows: _shadows,
                          child: SizedBox(
                            height: _barHeight,
                            child: GlassGlowLayer(
                              child: GlassGlow(
                                glowColor: const Color(0x29FFFFFF),
                                child: Padding(
                                  padding: _padding,
                                  child: Stack(
                                    children: [
                                      if (platterOpacity > 0.01)
                                        Positioned(
                                          left: _pos.value * slot,
                                          top: 0,
                                          width: pillWidth,
                                          height: pillHeight,
                                          child: Opacity(
                                            opacity: platterOpacity,
                                            child: DecoratedBox(
                                              decoration: ShapeDecoration(
                                                shape: RoundedSuperellipseBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    pillHeight / 2,
                                                  ),
                                                ),
                                                color: platterColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      Row(
                                        children: [
                                          for (var i = 0;
                                              i < _destinations.length;
                                              i++)
                                            Expanded(
                                              child: _NavItem(
                                                destination: _destinations[i],
                                                selected: i == widget.currentIndex,
                                                onTap: () => _selectTab(i),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (loupeT > 0.01)
                          Positioned(
                            left: pillLeft - 2 * loupeT,
                            top: _padding.top - 3 * loupeT,
                            width: pillWidth + 4 * loupeT,
                            height: pillHeight + 6 * loupeT,
                            child: IgnorePointer(
                              child: LiquidGlass.withOwnLayer(
                                settings: _loupeSettings,
                                appearance: LiquidGlassAppearance.ios27Clear(
                                  visibility: loupeT,
                                ),
                                useBackdropGroup:
                                    BackdropGroup.of(context) != null,
                                shape: LiquidRoundedSuperellipse(
                                  borderRadius: (pillHeight + 6 * loupeT) / 2,
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StandardNavContent extends StatelessWidget {
  const _StandardNavContent({
    required this.currentIndex,
    required this.onSelect,
    required this.isLiquid,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool isLiquid;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = colors.isDark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / _destinations.length;
          return SizedBox(
            height: 48,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  left: itemWidth * currentIndex + itemWidth * 0.10,
                  top: 2,
                  width: itemWidth * 0.80,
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
    );
  }
}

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
                  color: accent.withValues(alpha: dark ? 0.35 : 0.22),
                  width: 0.6,
                )
              : BorderSide.none,
          borderRadius: AppRadius.mediumAll,
        ),
        color: accent.withValues(
          alpha: isLiquid
              ? (dark ? 0.22 : 0.14)
              : (dark ? 0.18 : 0.10),
        ),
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
        : const Duration(milliseconds: 200);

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
              curve: Curves.easeOutCubic,
              scale: selected ? 1.05 : 1,
              child: Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 21,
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
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
