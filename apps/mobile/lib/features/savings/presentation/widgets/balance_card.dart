import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/widget_previews.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';

/// Savings balance hero.
///
/// Light/Kharin: a saturated accent slab, the visual anchor of the screen.
/// Dark: a near-black slab lit from the top-left by the accent. A full-bleed
/// `#0A84FF` rectangle on a `#000000` page is blinding, so the accent becomes
/// light on the surface instead of the surface itself.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.balance});

  final Balance balance;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final dark = colors.isDark;
    final accent = colors.primary;

    // Foreground that survives both treatments.
    final onSurface = dark ? colors.textPrimary : const Color(0xFFFFFFFF);
    final muted = onSurface.withValues(alpha: dark ? 0.55 : 0.76);
    final hairline = onSurface.withValues(alpha: dark ? 0.10 : 0.18);

    final decoration = dark
        ? BoxDecoration(
            borderRadius: AppRadius.floatingAll,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                // Enough accent that the slab reads as the theme's colour, not
                // as a grey card that happens to have a blue border.
                Color.lerp(colors.surfaceElevated, accent, 0.68)!,
                Color.lerp(colors.background, accent, 0.30)!,
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.45)),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.34),
                blurRadius: 36,
                offset: const Offset(0, 15),
              ),
              BoxShadow(
                color: const Color(0xFF000000).withValues(alpha: 0.55),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          )
        : BoxDecoration(
            borderRadius: AppRadius.floatingAll,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent, Color.lerp(accent, colors.secondary, 0.55)!],
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.38),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          );

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.base,
        AppSpacing.lg,
        AppSpacing.base,
      ),
      decoration: decoration,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Decorative diffusion circles (cheap: painted, no blur filter).
          Positioned(
            right: -28,
            top: -60,
            child: _Orb(size: 170, opacity: dark ? 0.06 : 0.10, color: onSurface),
          ),
          Positioned(
            left: -50,
            bottom: -80,
            child: _Orb(size: 220, opacity: dark ? 0.04 : 0.07, color: onSurface),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: onSurface.withValues(alpha: dark ? 0.10 : 0.20),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      CupertinoIcons.bag,
                      size: 15,
                      color: onSurface.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Total Tabungan',
                    style: AppTypography.subheadline.copyWith(
                      color: muted,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm + 2,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: onSurface.withValues(alpha: dark ? 0.08 : 0.18),
                      borderRadius: AppRadius.smallAll,
                    ),
                    child: Text(
                      'IDR',
                      style: AppTypography.caption.copyWith(
                        color: onSurface.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formatCurrency(balance.current),
                  style: AppTypography.display.copyWith(
                    color: onSurface,
                    fontSize: 42,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(height: 1, color: hairline),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _BalanceStat(
                      icon: CupertinoIcons.arrow_down_circle,
                      label: 'Pemasukan Hari Ini',
                      amount: balance.todayIncome,
                      accent: colors.success,
                      onSurface: onSurface,
                      muted: muted,
                      dark: dark,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base,
                    ),
                    color: hairline,
                  ),
                  Expanded(
                    child: _BalanceStat(
                      icon: CupertinoIcons.arrow_up_circle,
                      label: 'Pengeluaran Hari Ini',
                      amount: balance.todayExpense,
                      accent: colors.error,
                      onSurface: onSurface,
                      muted: muted,
                      dark: dark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceStat extends StatelessWidget {
  const _BalanceStat({
    required this.icon,
    required this.label,
    required this.amount,
    required this.accent,
    required this.onSurface,
    required this.muted,
    required this.dark,
  });

  final IconData icon;
  final String label;
  final int amount;
  final Color accent;
  final Color onSurface;
  final Color muted;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    // Token colours are chosen against a plain background, not against a
    // saturated slab. Dark mode lifts them toward the foreground; light mode
    // deepens them toward black, and the amount depends on how light the token
    // already is — Kharin's success (#CFE1B9) needs far more than its error
    // (#D47A7A) to survive on pink.
    final valueColor = dark
        ? Color.lerp(accent, onSurface, 0.18) ?? accent
        : Color.lerp(accent, const Color(0xFF000000), _deepenAmount(accent)) ??
              accent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: valueColor),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTypography.caption.copyWith(color: muted, fontSize: 10.5),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatCurrency(amount),
            style: AppTypography.callout.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

/// How far to push [token] toward black so it stays legible on a saturated
/// slab. Perceptual luminance 0.45 is the point where a colour stops reading as
/// a "light tint"; everything lighter gets pushed down to roughly that.
double _deepenAmount(Color token) {
  final luminance = token.computeLuminance();
  if (luminance <= 0.35) return 0.22;
  return (0.22 + (luminance - 0.35) * 1.15).clamp(0.22, 0.62);
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.opacity, required this.color});

  final double size;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    ),
  );
}

const _sampleBalance = Balance(
  current: 4250000,
  totalIncome: 6500000,
  totalExpense: 2250000,
  todayIncome: 250000,
  todayExpense: 75000,
);

@Preview(group: 'Savings', name: 'BalanceCard (Light)')
Widget previewBalanceCardLight() => AppThemeScope(
  theme: AppTheme.resolve(AppThemeMode.light, AppAppearance.modernIOS),
  child: const Padding(
    padding: EdgeInsets.all(16),
    child: SizedBox(width: 360, child: BalanceCard(balance: _sampleBalance)),
  ),
);

@Preview(group: 'Savings', name: 'BalanceCard (Dark)')
Widget previewBalanceCardDark() => AppThemeScope(
  theme: AppTheme.resolve(AppThemeMode.dark, AppAppearance.modernIOS),
  child: const ColoredBox(
    color: Color(0xFF000000),
    child: Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(width: 360, child: BalanceCard(balance: _sampleBalance)),
    ),
  ),
);

@Preview(group: 'Savings', name: 'BalanceCard (Kharin)')
Widget previewBalanceCardKharin() => AppThemeScope(
  theme: AppTheme.resolve(AppThemeMode.kharin, AppAppearance.modernIOS),
  child: const Padding(
    padding: EdgeInsets.all(16),
    child: SizedBox(width: 360, child: BalanceCard(balance: _sampleBalance)),
  ),
);
