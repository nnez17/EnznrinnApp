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
import 'package:enznrinn/core/design/widgets/app_text_field.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/period_tracker/application/cycle_provider.dart';

/// Server phase icons (`drop`/`leaf`/`sparkles`/`moon`) → Cupertino glyphs.
IconData phaseIcon(String icon) => switch (icon) {
  'drop' => CupertinoIcons.drop,
  'leaf' => CupertinoIcons.leaf_arrow_circlepath,
  'sparkles' => CupertinoIcons.sparkles,
  'moon' => CupertinoIcons.moon,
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
    final theme = context.theme;
    final colors = theme.colors;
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
            AsyncLoading() => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
              child: Center(child: CupertinoActivityIndicator()),
            ),
            AsyncError(:final error) => Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Column(
                children: [
                  Icon(
                    CupertinoIcons.exclamationmark_triangle,
                    size: 34,
                    color: colors.error,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Gagal memuat data siklus',
                    style: theme.headline,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$error',
                    style: theme.footnote,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AppButton(
                    title: 'Coba lagi',
                    variant: AppButtonVariant.outline,
                    onPressed: () => ref.invalidate(cycleOverviewProvider),
                  ),
                ],
              ),
            ),
            AsyncData(:final value) =>
              value == null
                  ? const CycleOnboarding()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        CountdownCard(overview: value),
                        const SizedBox(height: AppSpacing.base),
                        PeriodCalendar(overview: value),
                      ],
                    ),
          },
        ],
      ),
    );
  }
}

/// Big countdown card with the phase accent strip.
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

    final (title, subtitle) = switch (status) {
      CycleStatus(hasStarted: false) => ('Siap!', 'Data siklus tersimpan'),
      CycleStatus(isPeriodDay: true) => (
        'Hari ini Haid!',
        'Istirahat yang cukup ya sayang ❤️',
      ),
      CycleStatus(daysUntil: <= 0) =>
        status.daysUntil == 0
            ? ('Mulai Hari Ini!', 'Perkiraan haid hari ini')
            : (
                '${status.daysUntil.abs()} Hari Terlambat',
                'Siklus mungkin lebih panjang dari biasanya',
              ),
      CycleStatus(daysUntil: 1) => (
        'Besok!',
        nextDate == null ? '' : formatLongDate(nextDate),
      ),
      _ => (
        '${status.daysUntil}',
        nextDate == null
            ? ''
            : 'hari lagi • ${formatLongDate(nextDate)}',
      ),
    };

    final accent = meta == null ? colors.primary : Color(meta.color);
    final accentBg = meta == null
        ? colors.primaryLight
        : colors.pastelSurface(Color(meta.bgColor));

    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.base,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: accentBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    phaseIcon(meta?.icon ?? 'calendar'),
                    size: 15,
                    color: accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  meta?.label ?? 'Siap',
                  style: AppTypography.label.copyWith(
                    color: accent,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!status.isPeriodDay && status.hasStarted)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      'HAID DALAM',
                      style: AppTypography.labelSmall.copyWith(
                        color: colors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                Text(
                  title,
                  style: AppTypography.display.copyWith(
                    color: colors.textPrimary,
                    fontSize: 36,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.footnote.copyWith(
                    color: colors.textSecondary,
                    height: 1.4,
                  ),
                ),
                if (status.hasStarted) ...[
                  const SizedBox(height: AppSpacing.lg),
                  // Wrap, not Row: both pills must survive a narrow screen and
                  // a large text scale.
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _InfoPill(
                        icon: CupertinoIcons.calendar,
                        label: 'Hari ke-${status.dayInCycle}',
                        background: accentBg,
                      ),
                      _InfoPill(
                        icon: CupertinoIcons.arrow_2_squarepath,
                        label: 'Siklus ${overview.cycleLength} hr',
                        background: accentBg,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.background,
  });

  final IconData icon;
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The pastel background is dark in dark mode, so secondary grey would sit
    // at roughly 2:1 contrast on it. Follow the theme's readable text colour.
    final fg = colors.isDark ? colors.textPrimary : colors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.smallAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.caption.copyWith(color: fg, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

/// Month calendar with phase colors, legend, and a phase detail sheet.
/// The grid comes from the server for the month held in [cycleMonthProvider].
class PeriodCalendar extends ConsumerWidget {
  const PeriodCalendar({super.key, required this.overview});

  final CycleOverview overview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final colors = theme.colors;
    final status = overview.status;
    final accent = status.phase == null
        ? colors.primary
        : Color(overview.phases[status.phase]?.color ?? colors.primary.toARGB32());

    void shift(int delta) {
      final controller = ref.read(cycleMonthProvider.notifier);
      delta < 0 ? controller.previous() : controller.next();
    }

    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.xl,
      child: Column(
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => shift(-1),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      CupertinoIcons.chevron_back,
                      size: 17,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    formatMonthYear(
                      DateTime(overview.year, overview.month, 1),
                    ),
                    textAlign: TextAlign.center,
                    style: AppTypography.callout.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => shift(1),
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      CupertinoIcons.chevron_forward,
                      size: 17,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (status.hasStarted)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: 4,
                children: [
                  for (final phase in CyclePhase.values)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: Color(overview.phases[phase]!.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          overview.phases[phase]!.label,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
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
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              0,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: LayoutBuilder(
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
          ),
        ],
      ),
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
    final visiblePhase = (!day.isFuture || day.isToday) ? day.phase : null;
    final meta = visiblePhase == null ? null : phases[visiblePhase];

    final background = day.isToday
        ? colors.primary
        : meta != null
        ? colors.pastelSurface(Color(meta.bgColor))
        : day.isFuture
        ? null
        : colors.surface;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: Container(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.small - 1),
            border: day.isFuture && meta == null
                ? Border.all(color: colors.border)
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            '${day.date.day}',
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: size * 0.26,
              fontWeight: day.isToday ? FontWeight.w700 : FontWeight.w600,
              color: day.isToday
                  ? colors.surfaceElevated
                  : meta != null
                  ? Color(meta.color)
                  : day.isFuture
                  ? colors.textTertiary
                  : colors.textPrimary,
            ),
          ),
        ),
      ),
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
    final theme = context.theme;
    final colors = theme.colors;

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
    final failure = await ref
        .read(cycleProvider.notifier)
        .save(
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
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                CupertinoIcons.drop_fill,
                size: 30,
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
            'Data ini hanya dipakai untuk memperkirakan siklusmu.',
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
