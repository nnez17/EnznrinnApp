import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:enznrinn/core/design/effects/glass_surfaces.dart';

import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';

/// Animated progress ring for the active savings target.
class TargetProgressRing extends StatelessWidget {
  const TargetProgressRing({
    super.key,
    required this.target,
    required this.currentBalance,
    required this.size,
  });

  final SavingsTarget target;
  final int currentBalance;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final progress = target.progress;
    final ringColor = progress.isCompleted
        ? colors.success
        : progress.isOverdue
            ? colors.error
            : colors.primary;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.fraction),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        final stroke = math.max(size * 0.06, 12.0);
        final radius = (size - stroke) / 2;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size(size, size),
                painter: _RingPainter(
                  fraction: value,
                  stroke: stroke,
                  radius: radius,
                  trackColor: colors.border,
                  progressColor: ringColor,
                ),
              ),
              Container(
                width: size - stroke * 2.6,
                height: size - stroke * 2.6,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(progress.fraction * 100).round()}%',
                      style: AppTypography.largeTitle.copyWith(
                        color: colors.textPrimary,
                        fontSize: size * 0.16,
                      ),
                    ),
                    Text(
                      progress.isCompleted ? 'Tercapai!' : 'terkumpul',
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontSize: size * 0.055,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatCurrency(currentBalance),
                      style: AppTypography.caption.copyWith(
                        color: colors.textTertiary,
                        fontSize: size * 0.05,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.fraction,
    required this.stroke,
    required this.radius,
    required this.trackColor,
    required this.progressColor,
  });

  final double fraction;
  final double stroke;
  final double radius;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    if (fraction <= 0) return;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = progressColor;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fraction != fraction ||
      old.progressColor != progressColor ||
      old.trackColor != trackColor;
}

/// Three-cell metric strip (target / collected / remaining).
class TargetMetricRow extends StatelessWidget {
  const TargetMetricRow({
    super.key,
    required this.target,
    required this.currentBalance,
  });

  final SavingsTarget target;
  final int currentBalance;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = target.progress;
    Widget cell(String label, String value, {Color? color}) => Expanded(
          child: Column(
            children: [
              Text(
                label,
                style: AppTypography.caption
                    .copyWith(color: colors.textSecondary, fontSize: 10.5),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: AppTypography.callout.copyWith(
                    color: color ?? colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        );

    return AppSurface(
      glass: context.usesGlass,
      blur: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          cell('Target', formatCurrency(target.targetAmount)),
          Container(width: 1, height: 32, color: colors.border),
          cell('Terkumpul', formatCurrency(currentBalance)),
          Container(width: 1, height: 32, color: colors.border),
          cell(
            'Sisa',
            formatCurrency(
              math.max(target.targetAmount - currentBalance, 0),
            ),
            color: progress.isCompleted ? colors.success : colors.primary,
          ),
        ],
      ),
    );
  }
}

/// Deadline / days-left / daily-needed strip.
class TargetDeadlineRow extends StatelessWidget {
  const TargetDeadlineRow({
    super.key,
    required this.target,
    required this.currentBalance,
  });

  final SavingsTarget target;
  final int currentBalance;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = target.progress;
    Widget cell(String label, String value, {Color? color}) => Expanded(
          child: Column(
            children: [
              Text(
                label,
                style: AppTypography.caption
                    .copyWith(color: colors.textSecondary, fontSize: 10.5),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: AppTypography.subheadline.copyWith(
                    color: color ?? colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );

    final daysLabel = progress.isCompleted
        ? 'Selesai'
        : progress.isOverdue
            ? 'Terlambat'
            : 'Hari Tersisa';
    final daysValue = progress.isCompleted
        ? '✓'
        : progress.isOverdue
            ? '${progress.daysLeft.abs()} hari'
            : '${progress.daysLeft} hari';

    return AppSurface(
      glass: context.usesGlass,
      blur: false,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          cell('Batas Waktu', formatDate(target.deadline)),
          Container(width: 1, height: 32, color: colors.border),
          cell(
            daysLabel,
            daysValue,
            color: progress.isCompleted
                ? colors.success
                : progress.isOverdue
                    ? colors.error
                    : null,
          ),
          if (!progress.isCompleted && progress.daysLeft > 0) ...[
            Container(width: 1, height: 32, color: colors.border),
            cell('Per Hari', formatCurrency(progress.dailyNeeded),
                color: colors.primary),
          ],
        ],
      ),
    );
  }
}
