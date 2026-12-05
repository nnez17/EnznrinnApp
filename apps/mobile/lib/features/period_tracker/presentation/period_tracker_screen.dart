import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/widgets/app_action_sheet.dart';
import 'package:enznrinn/core/design/widgets/app_button.dart';
import 'package:enznrinn/core/design/widgets/app_modal_sheet.dart';
import 'package:enznrinn/core/design/widgets/app_scaffold.dart';
import 'package:enznrinn/core/design/widgets/app_skeleton.dart';
import 'package:enznrinn/core/design/widgets/app_text_field.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/period_tracker/application/cycle_provider.dart';

/// Server phase icons (`drop`/`leaf`/`sparkles`/`moon`) → Cupertino glyphs.
IconData phaseIcon(String icon) => switch (icon) {
      'drop' => CupertinoIcons.drop_fill,
      'leaf' => CupertinoIcons.leaf_arrow_circlepath,
      'sparkles' => CupertinoIcons.sparkles,
      'moon' => CupertinoIcons.moon_fill,
      _ => CupertinoIcons.calendar,
    };

class PeriodTrackerScreen extends ConsumerWidget {
  const PeriodTrackerScreen({super.key});

  static void _noop() {}

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    await showAppActionSheet(
      context,
      title: 'Reset Siklus',
      message: 'Hapus data siklus dan mulai dari awal?',
      actions: [
        AppSheetAction(
          label: 'Reset',
          destructive: true,
          onPressed: () async {
            await ref.read(cycleProvider.notifier).reset();
            if (context.mounted) ref.invalidate(cycleProvider);
          },
        ),
        const AppSheetAction(label: 'Batal', onPressed: _noop, cancel: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(cycleOverviewProvider);

    return AppScaffold(
      child: AppScrollView(
        slivers: [
          AppHeader(
            title: 'Siklus',
            subtitle: 'Pelacak menstruasi',
            action: overview.value == null
                ? null
                : HeaderIconButton(
                    icon: CupertinoIcons.refresh,
                    semanticLabel: 'Reset siklus',
                    onPressed: () => _confirmReset(context, ref),
                  ),
          ),
          switch (overview) {
            AsyncLoading() => const _CycleSkeleton(),
            AsyncError(:final error) => AppSurface(
                radius: AppRadius.large,
                child: AppEmptyState(
                  icon: CupertinoIcons.exclamationmark_triangle,
                  title: 'Gagal memuat data siklus',
                  message: '$error',
                  action: AppButton(
                    title: 'Coba lagi',
                    variant: AppButtonVariant.outline,
                    size: AppButtonSize.small,
                    onPressed: () => ref.invalidate(cycleOverviewProvider),
                  ),
                ),
              ),
            AsyncData(:final value) => value == null
                ? const CycleOnboarding()
                : AppFadeIn(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CountdownCard(overview: value),
                        const SizedBox(height: AppSpacing.base),
                        PeriodCalendar(overview: value),
                        const SizedBox(height: AppSpacing.base),
                        _CycleDetailsSection(overview: value),
                      ],
                    ),
                  ),
          },
        ],
      ),
    );
  }
}

/// Calm cycle overview: current phase, countdown, visual cycle timeline, and
/// core cycle statistics in one unified surface.
class CountdownCard extends StatelessWidget {
  const CountdownCard({super.key, required this.overview});

  final CycleOverview overview;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final status = overview.status;
    final meta = status.phase == null ? null : overview.phases[status.phase];
    final nextDate = status.nextPeriodDate;

    final (headline, subtitle) = switch (status) {
      CycleStatus(hasStarted: false) => (
          'Siap Melacak',
          'Data siklus tersimpan dan siap digunakan',
        ),
      CycleStatus(isPeriodDay: true) => (
          'Hari ini Haid',
          'Hari ke-${status.dayInCycle} • Istirahat yang cukup',
        ),
      CycleStatus(daysUntil: <= 0) => status.daysUntil == 0
          ? ('Mulai Hari Ini', 'Perkiraan hari pertama haid')
          : (
              '${status.daysUntil.abs()} Hari Terlambat',
              'Siklus mungkin sedikit lebih panjang',
            ),
      CycleStatus(daysUntil: 1) => (
          'Besok',
          nextDate == null
              ? 'Perkiraan haid besok'
              : 'Perkiraan haid • ${formatLongDate(nextDate)}',
        ),
      _ => (
          '${status.daysUntil} Hari Lagi',
          nextDate == null
              ? 'Menuju siklus berikutnya'
              : 'Perkiraan haid • ${formatLongDate(nextDate)}',
        ),
    };

    final phaseColor = meta == null ? colors.primary : Color(meta.color);

    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.soft(phaseColor, alpha: 0.14),
                  borderRadius: AppRadius.pillAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      phaseIcon(meta?.icon ?? 'calendar'),
                      size: 12,
                      color: phaseColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      meta?.label ?? 'Siap',
                      style: AppTypography.caption.copyWith(
                        color: phaseColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (status.hasStarted)
                Text(
                  'Hari ${status.dayInCycle} / ${overview.cycleLength}',
                  style: AppTypography.caption.tabular.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            headline,
            style: AppTypography.largeTitle.tabular.copyWith(
              color: colors.textPrimary,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: AppTypography.subheadline.copyWith(
              color: colors.textSecondary,
            ),
          ),
          if (status.hasStarted) ...[
            const SizedBox(height: AppSpacing.base),
            _CycleTimelineBar(
              cycleLength: overview.cycleLength,
              periodDuration: overview.periodDuration,
              dayInCycle: status.dayInCycle,
              phases: overview.phases,
            ),
          ],
          const SizedBox(height: AppSpacing.base),
          Container(height: 0.5, color: colors.separator),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _StatCell(
                label: 'Siklus',
                value: '${overview.cycleLength} hari',
              ),
              Container(width: 0.5, height: 28, color: colors.separator),
              _StatCell(
                label: 'Durasi Haid',
                value: '${overview.periodDuration} hari',
              ),
              Container(width: 0.5, height: 28, color: colors.separator),
              _StatCell(
                label: 'Berikutnya',
                value: nextDate == null ? '—' : formatShortDate(nextDate),
                accent: phaseColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    this.accent,
  });

  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: colors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.callout.tabular.copyWith(
                color: accent ?? colors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Proportional 4-phase cycle progress bar with a marker for the current day.
class _CycleTimelineBar extends StatelessWidget {
  const _CycleTimelineBar({
    required this.cycleLength,
    required this.periodDuration,
    required this.dayInCycle,
    required this.phases,
  });

  final int cycleLength;
  final int periodDuration;
  final int dayInCycle;
  final Map<CyclePhase, PhaseInfo> phases;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final total = cycleLength.clamp(21, 35);
    final mensDays = periodDuration.clamp(2, 10);
    // Approximate ovulation window around day (cycleLength - 14), 3-day span.
    final ovulCenter = (total - 14).clamp(mensDays + 2, total - 4);
    final follDays = (ovulCenter - 1 - mensDays).clamp(1, total);
    const ovulDays = 3;
    final lutDays = (total - mensDays - follDays - ovulDays).clamp(1, total);

    final fraction = ((dayInCycle - 0.5) / total).clamp(0.02, 0.98);

    Color phaseColor(CyclePhase p) =>
        Color(phases[p]?.color ?? colors.primary.toARGB32());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final markerX = (width * fraction - 6).clamp(0.0, width - 12);
            return SizedBox(
              height: 16,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ClipRRect(
                    borderRadius: AppRadius.pillAll,
                    child: SizedBox(
                      height: 6,
                      child: Row(
                        children: [
                          Expanded(
                            flex: mensDays,
                            child: ColoredBox(
                              color: phaseColor(CyclePhase.menstruation)
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: follDays,
                            child: ColoredBox(
                              color: phaseColor(CyclePhase.follicular)
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: ovulDays,
                            child: ColoredBox(
                              color: phaseColor(CyclePhase.ovulation)
                                  .withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: lutDays,
                            child: ColoredBox(
                              color: phaseColor(CyclePhase.luteal)
                                  .withValues(alpha: 0.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: markerX,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.textPrimary,
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Month calendar with meaningful distinctions for logged period days,
/// predicted period days, fertile/ovulation days, and today.
class PeriodCalendar extends ConsumerWidget {
  const PeriodCalendar({super.key, required this.overview});

  final CycleOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final status = overview.status;

    void shift(int delta) {
      final controller = ref.read(cycleMonthProvider.notifier);
      delta < 0 ? controller.previous() : controller.next();
    }

    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.xl,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.base,
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => shift(-1),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    CupertinoIcons.chevron_back,
                    size: 17,
                    color: colors.primary,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  formatMonthYear(
                    DateTime(overview.year, overview.month, 1),
                  ),
                  textAlign: TextAlign.center,
                  style: AppTypography.headline.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => shift(1),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    CupertinoIcons.chevron_forward,
                    size: 17,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final name in const [
                'Min',
                'Sen',
                'Sel',
                'Rab',
                'Kam',
                'Jum',
                'Sab',
              ])
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      fontSize: 10.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LayoutBuilder(
            builder: (context, constraints) {
              final cell = constraints.maxWidth / 7;
              return Column(
                children: [
                  for (final week in overview.weeks)
                    Row(
                      children: [
                        for (final day in week)
                          SizedBox(
                            width: cell,
                            height: cell,
                            child: day == null
                                ? null
                                : _DayCell(
                                    day: day,
                                    size: cell,
                                    phases: overview.phases,
                                    onTap: () => showAppModalSheet<void>(
                                      context,
                                      builder: (_) => PhaseDetailSheet(
                                        day: day,
                                        phases: overview.phases,
                                      ),
                                    ),
                                  ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
          if (status.hasStarted) ...[
            const SizedBox(height: AppSpacing.md),
            Container(height: 0.5, color: colors.separator),
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.base,
              runSpacing: 6,
              children: [
                _LegendItem(
                  label: 'Haid',
                  color: Color(
                    overview.phases[CyclePhase.menstruation]!.color,
                  ),
                  filled: true,
                ),
                _LegendItem(
                  label: 'Perkiraan',
                  color: Color(
                    overview.phases[CyclePhase.menstruation]!.color,
                  ),
                  outlined: true,
                ),
                _LegendItem(
                  label: 'Masa Subur',
                  color: Color(
                    overview.phases[CyclePhase.ovulation]!.color,
                  ),
                  filled: true,
                ),
                _LegendItem(
                  label: 'Hari Ini',
                  color: colors.primary,
                  filled: true,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.color,
    this.filled = false,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool filled;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: filled ? color : null,
            shape: BoxShape.circle,
            border: outlined ? Border.all(color: color, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: context.colors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.size,
    required this.phases,
    required this.onTap,
  });

  final CycleDay day;
  final double size;
  final Map<CyclePhase, PhaseInfo> phases;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final phase = day.phase;
    final meta = phase == null ? null : phases[phase];
    final isPredictedPeriod =
        day.isFuture && !day.isToday && phase == CyclePhase.menstruation;
    final isPredictedOvulation =
        day.isFuture && !day.isToday && phase == CyclePhase.ovulation;
    final isPastOrTodayPeriod =
        (!day.isFuture || day.isToday) && phase == CyclePhase.menstruation;
    final isPastOrTodayOvulation =
        (!day.isFuture || day.isToday) && phase == CyclePhase.ovulation;

    Color? background;
    Border? border;
    Color textColor;

    if (day.isToday) {
      background = colors.primary;
      textColor = colors.onPrimary;
    } else if (isPastOrTodayPeriod && meta != null) {
      background = colors.pastelSurface(Color(meta.bgColor));
      textColor = Color(meta.color);
    } else if (isPredictedPeriod && meta != null) {
      background = colors.soft(Color(meta.color), alpha: 0.06);
      border = Border.all(
        color: Color(meta.color).withValues(alpha: 0.65),
        width: 1.2,
      );
      textColor = Color(meta.color);
    } else if ((isPastOrTodayOvulation || isPredictedOvulation) &&
        meta != null) {
      background = isPredictedOvulation
          ? null
          : colors.pastelSurface(Color(meta.bgColor));
      border = isPredictedOvulation
          ? Border.all(
              color: Color(meta.color).withValues(alpha: 0.55),
              width: 1,
            )
          : null;
      textColor = Color(meta.color);
    } else if (day.isFuture) {
      textColor = colors.textTertiary;
    } else {
      textColor = colors.textPrimary;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Container(
          width: size - 6,
          height: size - 6,
          decoration: BoxDecoration(
            color: background,
            shape: BoxShape.circle,
            border: border,
          ),
          alignment: Alignment.center,
          child: Text(
            '${day.date.day}',
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: size * 0.27,
              fontWeight: day.isToday || isPastOrTodayPeriod
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

/// Phase insight & cycle schedule summary below the calendar.
class _CycleDetailsSection extends StatelessWidget {
  const _CycleDetailsSection({required this.overview});

  final CycleOverview overview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = overview.status;
    final meta = status.phase == null ? null : overview.phases[status.phase];
    final todayDay = overview.weeks
        .expand((w) => w)
        .whereType<CycleDay>()
        .where((d) => d.isToday)
        .firstOrNull;

    final nextPeriod = status.nextPeriodDate;
    final nextEnd = nextPeriod?.add(
      Duration(days: (overview.periodDuration - 1).clamp(0, 10)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppSectionLabel('Detail & Jadwal'),
        AppGroupedSurface(
          radius: AppRadius.large,
          blur: false,
          children: [
            if (meta != null)
              GestureDetector(
                onTap: todayDay == null
                    ? null
                    : () => showAppModalSheet<void>(
                          context,
                          builder: (_) => PhaseDetailSheet(
                            day: todayDay,
                            phases: overview.phases,
                          ),
                        ),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.base),
                  child: Row(
                    children: [
                      AppIconBubble(
                        icon: phaseIcon(meta.icon),
                        color: Color(meta.color),
                        size: 34,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              meta.label,
                              style: AppTypography.callout.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              meta.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: colors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (todayDay != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          CupertinoIcons.chevron_forward,
                          size: 15,
                          color: colors.textTertiary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (nextPeriod != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Row(
                  children: [
                    AppIconBubble(
                      icon: CupertinoIcons.calendar_today,
                      color: Color(
                        overview.phases[CyclePhase.menstruation]!.color,
                      ),
                      size: 34,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Perkiraan Haid Berikutnya',
                            style: AppTypography.callout.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            nextEnd == null
                                ? formatLongDate(nextPeriod)
                                : '${formatDate(nextPeriod)} – ${formatDate(nextEnd)}',
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class PhaseDetailSheet extends StatelessWidget {
  const PhaseDetailSheet({
    super.key,
    required this.day,
    required this.phases,
  });

  final CycleDay day;
  final Map<CyclePhase, PhaseInfo> phases;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final phase = day.phase;
    if (phase == null) {
      return AppSheetBody(
        icon: CupertinoIcons.calendar,
        title: formatLongDate(day.date),
        subtitle: 'Sebelum siklus dimulai',
        actions: [
          AppButton(
            title: 'Tutup',
            variant: AppButtonVariant.ghost,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
        children: [
          Text(
            'Belum ada data',
            style: AppTypography.title2.copyWith(color: colors.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    final info = phases[phase]!;
    final accent = Color(info.color);

    return AppSheetBody(
      icon: phaseIcon(info.icon),
      iconColor: accent,
      title: formatLongDate(day.date),
      subtitle: 'Hari ke-${day.dayInCycle} siklus',
      children: [
        Text(
          info.label,
          style: AppTypography.title2.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Penjelasan',
          style: AppTypography.label.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 4),
        Text(
          info.description,
          style: AppTypography.subheadline.copyWith(
            color: colors.textSecondary,
            height: 1.55,
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          'Tips Perawatan',
          style: AppTypography.label.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: colors.pastelSurface(Color(info.bgColor)),
            borderRadius: AppRadius.mediumAll,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(CupertinoIcons.lightbulb, size: 15, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  info.tips,
                  style: AppTypography.footnote.copyWith(
                    color: colors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          title: 'Tutup',
          variant: AppButtonVariant.ghost,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// First-run configuration form (server validates 21–35 / 2–10).
class CycleOnboarding extends ConsumerStatefulWidget {
  const CycleOnboarding({super.key});

  @override
  ConsumerState<CycleOnboarding> createState() => _CycleOnboardingState();
}

class _CycleOnboardingState extends ConsumerState<CycleOnboarding> {
  DateTime _lastPeriod = dayOnly(DateTime.now());
  final _cycleLength = TextEditingController(text: '28');
  final _periodDuration = TextEditingController(text: '5');
  String? _cycleError;
  String? _durationError;
  bool _saving = false;

  @override
  void dispose() {
    _cycleLength.dispose();
    _periodDuration.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cycle = int.tryParse(_cycleLength.text) ?? 0;
    final duration = int.tryParse(_periodDuration.text) ?? 0;
    setState(() {
      _cycleError = (cycle < 21 || cycle > 35) ? '21–35 hari' : null;
      _durationError = (duration < 2 || duration > 10) ? '2–10 hari' : null;
    });
    if (_cycleError != null || _durationError != null) return;

    setState(() => _saving = true);
    final failure = await ref.read(cycleProvider.notifier).save(
          CycleData(
            lastPeriodStart: _lastPeriod,
            cycleLength: cycle,
            periodDuration: duration,
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure != null) {
      await showAppActionSheet(
        context,
        title: 'Error',
        message: failure,
        actions: [AppSheetAction(label: 'OK', cancel: true, onPressed: () {})],
      );
    }
  }

  Future<void> _pickDate() async {
    final controller = ValueNotifier<DateTime>(_lastPeriod);
    await showAppModalSheet<void>(
      context,
      builder: (context) => AppSheetBody(
        title: 'Hari Pertama Haid',
        subtitle: 'Pilih tanggal mulai haid terakhir',
        children: [
          SizedBox(
            height: 216,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: _lastPeriod,
              maximumDate: DateTime.now(),
              minimumDate: DateTime(2015),
              onDateTimeChanged: (value) => controller.value = dayOnly(value),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ValueListenableBuilder<DateTime>(
            valueListenable: controller,
            builder: (context, value, _) => AppButton(
              title: 'Pilih ${formatDate(value)}',
              expand: true,
              onPressed: () {
                setState(() => _lastPeriod = value);
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;

    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: colors.soft(colors.primary, alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                CupertinoIcons.drop_fill,
                size: 28,
                color: colors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            'Mulai Lacak Siklus',
            style: theme.title3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Data ini hanya dipakai untuk memperkirakan siklusmu secara pribadi.',
            style: theme.footnote,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Hari pertama haid terakhir', style: theme.label),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickDate,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 14,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.mediumAll,
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons.calendar,
                    size: 19,
                    color: colors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      formatLongDate(_lastPeriod),
                      style: AppTypography.callout.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_down,
                    size: 15,
                    color: colors.textTertiary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Panjang Siklus (hari)',
                  placeholder: '28',
                  controller: _cycleLength,
                  keyboardType: TextInputType.number,
                  error: _cycleError,
                  onChanged: (_) => setState(() => _cycleError = null),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  label: 'Lama Haid (hari)',
                  placeholder: '5',
                  controller: _periodDuration,
                  keyboardType: TextInputType.number,
                  error: _durationError,
                  onChanged: (_) => setState(() => _durationError = null),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            title: 'Mulai Lacak',
            expand: true,
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class _CycleSkeleton extends StatelessWidget {
  const _CycleSkeleton();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SkeletonScope(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: colors.surfaceElevated.withValues(alpha: 0.7),
              borderRadius: AppRadius.xlAll,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 108, height: 22, radius: 11),
                SizedBox(height: AppSpacing.md),
                SkeletonBox(width: 170, height: 32, radius: 10),
                SizedBox(height: 8),
                SkeletonBox(width: 210, height: 14, radius: 7),
                SizedBox(height: AppSpacing.lg),
                SkeletonBox(width: double.infinity, height: 8, radius: 4),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Container(
            height: 280,
            padding: const EdgeInsets.all(AppSpacing.base),
            decoration: BoxDecoration(
              color: colors.surfaceElevated.withValues(alpha: 0.7),
              borderRadius: AppRadius.xlAll,
            ),
            child: const Column(
              children: [
                SkeletonBox(width: 140, height: 16, radius: 8),
                SizedBox(height: AppSpacing.lg),
                SkeletonBox(width: double.infinity, height: 180, radius: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
