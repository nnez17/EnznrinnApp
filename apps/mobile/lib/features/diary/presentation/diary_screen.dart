import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:enznrinn/app/providers.dart';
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

class DiaryScreen extends ConsumerStatefulWidget {
  const DiaryScreen({super.key});

  @override
  ConsumerState<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends ConsumerState<DiaryScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _loaded) return;
      _loaded = true;
      await ref.read(savingsProvider.notifier).loadDiary();
    });
  }

  static void _noop() {}

  Future<void> _openEditor(DateTime date, {DiaryEntry? entry}) async {
    final error = await showAppModalSheet<String>(
      context,
      builder: (_) => DiarySheet(date: date, entry: entry),
    );
    if (error != null && mounted) {
      await showAppActionSheet(
        context,
        title: 'Error',
        message: error,
        actions: [
          const AppSheetAction(label: 'OK', onPressed: _noop, cancel: true),
        ],
      );
    }
  }

  Future<void> _confirmDelete(DiaryEntry entry) async {
    await showAppActionSheet(
      context,
      title: 'Hapus Diary',
      message: 'Yakin ingin menghapus catatan ini?',
      actions: [
        AppSheetAction(
          label: 'Hapus',
          destructive: true,
          onPressed: () =>
              ref.read(savingsProvider.notifier).deleteDiaryEntry(entry.id),
        ),
        const AppSheetAction(label: 'Batal', onPressed: _noop, cancel: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final savings = ref.watch(savingsProvider);
    final entries = savings.diary;

    final byDay = <String, DiaryEntry>{
      for (final entry in entries) dateKey(entry.date): entry,
    };
    final today = dayOnly(DateTime.now());
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = DateTime(_month.year, _month.month, 1).weekday % 7;

    return AppScaffold(
      child: AppScrollView(
        slivers: [
          const AppHeader(title: 'Diary', subtitle: 'Cerita harianmu'),
          Row(
            children: [
              _MonthButton(
                icon: CupertinoIcons.chevron_back,
                onTap: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1, 1);
                }),
              ),
              Expanded(
                child: Text(
                  formatMonthYear(_month),
                  textAlign: TextAlign.center,
                  style: AppTypography.headline.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              _MonthButton(
                icon: CupertinoIcons.chevron_forward,
                onTap: () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1, 1);
                }),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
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
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _DiaryGrid(
            month: _month,
            leading: leading,
            daysInMonth: daysInMonth,
            today: today,
            entries: byDay,
            onSelect: (date, entry) => _openEditor(date, entry: entry),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Catatan Terbaru',
                  style: AppTypography.title3
                      .copyWith(color: colors.textPrimary, fontSize: 18),
                ),
              ),
              Text('${entries.length} catatan', style: theme.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (savings.isFirstLoad && entries.isEmpty)
            const _DiarySkeleton()
          else if (entries.isEmpty)
            const AppSurface(
              radius: AppRadius.large,
              child: AppEmptyState(
                icon: CupertinoIcons.book,
                title: 'Belum ada catatan',
                message: 'Ketuk tanggal di kalender untuk mulai menulis.',
                compact: true,
              ),
            )
          else
            AppFadeIn(
              child: AppGroupedSurface(
                radius: AppRadius.large,
                blur: false,
                children: [
                  for (final (i, entry) in entries.take(6).indexed) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.base),
                        child: Container(
                          height: 0.5,
                          color: colors.separator,
                        ),
                      ),
                    _DiaryPreview(
                      entry: entry,
                      onTap: () => _openEditor(entry.date, entry: entry),
                      onDelete: () => _confirmDelete(entry),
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

class _MonthButton extends StatelessWidget {
  const _MonthButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 19, color: context.colors.primary),
        ),
      );
}

class _DiaryGrid extends StatelessWidget {
  const _DiaryGrid({
    required this.month,
    required this.leading,
    required this.daysInMonth,
    required this.today,
    required this.entries,
    required this.onSelect,
  });

  final DateTime month;
  final int leading;
  final int daysInMonth;
  final DateTime today;
  final Map<String, DiaryEntry> entries;
  final void Function(DateTime date, DiaryEntry? entry) onSelect;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      glass: context.usesGlass,
      radius: AppRadius.medium,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = constraints.maxWidth / 7;
          return SizedBox(
            height: cell * ((leading + daysInMonth) / 7).ceil(),
            child: Stack(
              children: [
                for (var day = 1; day <= daysInMonth; day++)
                  _cell(
                    context,
                    day: day,
                    index: leading + day - 1,
                    cell: cell,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cell(
    BuildContext context, {
    required int day,
    required int index,
    required double cell,
  }) {
    final colors = context.colors;
    final date = DateTime(month.year, month.month, day);
    final key = dateKey(date);
    final entry = entries[key];
    final isToday = date == today;
    final isFuture = date.isAfter(today);
    final isPast = date.isBefore(today);

    // Future days without an entry are not tappable.
    final enabled = !(isFuture && entry == null);

    final dayColor = isToday
        ? colors.primary
        : isFuture && entry == null
            ? colors.textTertiary
            : colors.textPrimary;

    return Positioned(
      left: (index % 7) * cell,
      top: (index ~/ 7) * cell,
      width: cell,
      height: cell,
      child: GestureDetector(
        onTap: enabled ? () => onSelect(date, entry) : null,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: (isPast && entry == null) || (isFuture && entry == null)
              ? 0.35
              : 1,
          child: Container(
            margin: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              color: isToday ? colors.soft(colors.primary, alpha: 0.12) : null,
              borderRadius: AppRadius.smallAll,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style: AppTypography.subheadline.copyWith(
                    color: dayColor,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    fontSize: cell * 0.30,
                  ),
                ),
                if (entry?.mood != null)
                  Text(
                    entry!.mood!.emoji,
                    style: TextStyle(fontSize: cell * 0.22),
                  )
                else if (entry != null)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiaryPreview extends StatelessWidget {
  const _DiaryPreview({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final DiaryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.mood != null)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Text(entry.mood!.emoji, style: const TextStyle(fontSize: 22)),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatLongDate(entry.date),
                    style: AppTypography.label.copyWith(color: colors.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.subheadline.copyWith(
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onDelete,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 30,
                height: 30,
                child: Icon(CupertinoIcons.trash,
                    size: 15, color: colors.textTertiary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editor sheet. Past dates are read-only (past entries are immutable:
/// history cannot be rewritten, today can).
class DiarySheet extends ConsumerStatefulWidget {
  const DiarySheet({super.key, required this.date, this.entry});

  final DateTime date;
  final DiaryEntry? entry;

  @override
  ConsumerState<DiarySheet> createState() => _DiarySheetState();
}

class _DiarySheetState extends ConsumerState<DiarySheet> {
  late final TextEditingController _content =
      TextEditingController(text: widget.entry?.content ?? '');
  late MoodType? _mood = widget.entry?.mood;
  bool _saving = false;
  String? _error;

  bool get _viewOnly => dayOnly(widget.date).isBefore(dayOnly(DateTime.now()));

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_content.text.trim().isEmpty) {
      setState(() => _error = 'Tulis sesuatu dulu');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final controller = ref.read(savingsProvider.notifier);
    final user = ref.read(appSettingsProvider).currentUser;
    final failure = widget.entry == null
        ? await controller.saveDiaryEntry(
            date: widget.date,
            content: _content.text.trim(),
            user: user,
            mood: _mood,
          )
        : await controller.updateDiaryEntry(
            widget.entry!.id,
            content: _content.text.trim(),
            mood: _mood,
          );
    if (!mounted) return;
    if (failure != null) {
      setState(() {
        _saving = false;
        _error = failure;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;

    return AppSheetBody(
      title: formatLongDate(widget.date),
      subtitle: _viewOnly ? 'Catatan tersimpan' : 'Bagaimana perasaanmu?',
      children: [
        if (_error != null) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm + 2),
            decoration: BoxDecoration(
              color: colors.errorLight,
              borderRadius: AppRadius.mediumAll,
            ),
            child: Row(
              children: [
                Icon(CupertinoIcons.exclamationmark_circle,
                    size: 16, color: colors.error),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    _error!,
                    style: AppTypography.footnote.copyWith(color: colors.error),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (!_viewOnly) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                for (final mood in MoodType.values) ...[
                  AppChip(
                    label: '${mood.emoji} ${mood.label}',
                    selected: _mood == mood,
                    onTap: () => setState(
                      () => _mood = _mood == mood ? null : mood,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.base),
        ],
        if (_viewOnly)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.base),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.mediumAll,
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_mood != null) ...[
                  Text(_mood!.emoji, style: const TextStyle(fontSize: 26)),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(
                  _content.text.isEmpty ? 'Tidak ada catatan' : _content.text,
                  style: AppTypography.callout.copyWith(
                    color: colors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          )
        else
          AppTextField(
            placeholder: 'Apa yang terjadi hari ini?',
            controller: _content,
            maxLines: 7,
            minLines: 5,
            autofocus: true,
            textAlignVertical: TextAlignVertical.top,
            onChanged: (_) => setState(() => _error = null),
          ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: AppButton(
                title: _viewOnly ? 'Tutup' : 'Batal',
                variant: AppButtonVariant.ghost,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            if (!_viewOnly) ...[
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  title: 'Simpan',
                  expand: true,
                  loading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _DiarySkeleton extends StatelessWidget {
  const _DiarySkeleton();

  @override
  Widget build(BuildContext context) => SkeletonScope(
    child: Column(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          const AppSurface(
            radius: AppRadius.medium,
            blur: false,
            padding: EdgeInsets.all(AppSpacing.base),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 30, child: SkeletonBox(width: 22, height: 22)),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 118, height: 11, radius: 5),
                      SizedBox(height: 8),
                      SkeletonBox(width: double.infinity, height: 10, radius: 5),
                      SizedBox(height: 6),
                      SkeletonBox(width: 150, height: 10, radius: 5),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
