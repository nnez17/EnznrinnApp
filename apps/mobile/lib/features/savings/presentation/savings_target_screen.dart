import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:enznrinn/app/providers.dart';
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
import 'package:enznrinn/features/savings/presentation/widgets/target_progress.dart';

class SavingsTargetScreen extends ConsumerStatefulWidget {
  const SavingsTargetScreen({super.key});

  @override
  ConsumerState<SavingsTargetScreen> createState() =>
      _SavingsTargetScreenState();
}

class _SavingsTargetScreenState extends ConsumerState<SavingsTargetScreen> {
  Future<void> _openTargetSheet({SavingsTarget? existing}) async {
    final error = await showAppModalSheet<String>(
      context,
      builder: (_) => TargetSheet(existing: existing),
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

  static void _noop() {}

  Future<void> _confirmDelete() async {
    await showAppActionSheet(
      context,
      title: 'Hapus Target',
      message: 'Yakin ingin menghapus target?',
      actions: [
        AppSheetAction(
          label: 'Hapus',
          destructive: true,
          onPressed: () => ref.read(savingsProvider.notifier).deleteTarget(),
        ),
        const AppSheetAction(label: 'Batal', onPressed: _noop, cancel: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final target = ref.watch(savingsProvider.select((s) => s.target));
    final balance = ref.watch(savingsProvider.select((s) => s.balance.current));

    return AppScaffold(
      child: AppScrollView(
        slivers: [
          AppHeader(
            title: 'Target',
            subtitle: target == null
                ? 'Buat target tabungan'
                : 'Progress tabunganmu',
            compact: true,
            onBack: () => context.pop(),
          ),
          if (target == null)
            AppSurface(
              glass: context.usesGlass,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      CupertinoIcons.flag,
                      size: 34,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Text('Belum ada target', style: theme.title3),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Buat target tabungan untuk membantumu menabung lebih disiplin',
                    style: theme.subheadline
                        .copyWith(color: colors.textSecondary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    title: 'Buat Target Baru',
                    icon: CupertinoIcons.add_circled,
                    expand: true,
                    onPressed: () => _openTargetSheet(),
                  ),
                ],
              ),
            )
          else ...[
            Center(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = math.min(
                    constraints.maxWidth * 0.72,
                    240.0,
                  );
                  return TargetProgressRing(
                    target: target,
                    currentBalance: balance,
                    size: size,
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TargetMetricRow(target: target, currentBalance: balance),
            const SizedBox(height: AppSpacing.sm),
            TargetDeadlineRow(target: target, currentBalance: balance),
            const SizedBox(height: AppSpacing.base),
            _TargetHint(target: target, currentBalance: balance),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              title: 'Edit Target',
              icon: CupertinoIcons.pencil,
              variant: AppButtonVariant.outline,
              expand: true,
              onPressed: () => _openTargetSheet(existing: target),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              title: 'Hapus Target',
              icon: CupertinoIcons.trash,
              variant: AppButtonVariant.danger,
              expand: true,
              onPressed: _confirmDelete,
            ),
          ],
        ],
      ),
    );
  }
}

class _TargetHint extends StatelessWidget {
  const _TargetHint({required this.target, required this.currentBalance});

  final SavingsTarget target;
  final int currentBalance;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = target.progress;
    final accent = progress.isCompleted
        ? colors.success
        : progress.isOverdue
            ? colors.error
            : colors.primary;
    final icon = progress.isCompleted
        ? CupertinoIcons.checkmark_circle
        : progress.isOverdue
            ? CupertinoIcons.exclamationmark_circle
            : CupertinoIcons.info_circle;
    final message = progress.isCompleted
        ? 'Selamat! Kamu sudah mencapai target tabungan.'
        : progress.isOverdue
            ? 'Target belum tercapai dan sudah melewati batas waktu.'
            : 'Kamu perlu menabung ${formatCurrency(progress.dailyNeeded)} per hari untuk mencapai target.';

    return AppSurface(
      glass: context.usesGlass,
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 21, color: accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: AppTypography.subheadline.copyWith(
                color: colors.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Create/edit target sheet with an inline month calendar for the deadline.
class TargetSheet extends ConsumerStatefulWidget {
  const TargetSheet({super.key, this.existing});

  final SavingsTarget? existing;

  @override
  ConsumerState<TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends ConsumerState<TargetSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: widget.existing == null
        ? ''
        : formatNumberInput(widget.existing!.targetAmount.toString()),
  );
  late DateTime _selected =
      widget.existing?.deadline ?? DateTime.now().add(const Duration(days: 30));
  late DateTime _month = DateTime(_selected.year, _selected.month, 1);
  bool _saving = false;
  String? _error;

  bool get _editMode => widget.existing != null;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseFormattedNumber(_amount.text);
    if (amount <= 0) {
      setState(() => _error = 'Masukkan target yang valid');
      return;
    }
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final minimum = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
    if (DateTime(_selected.year, _selected.month, _selected.day)
        .isBefore(minimum)) {
      setState(() => _error = 'Batas waktu harus minimal besok');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final controller = ref.read(savingsProvider.notifier);
    final failure = _editMode
        ? await controller.updateTarget(
            targetAmount: amount,
            deadline: _selected,
          )
        : await controller.setTarget(
            targetAmount: amount,
            deadline: _selected,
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
      icon: CupertinoIcons.flag,
      title: _editMode ? 'Edit Target' : 'Target Baru',
      subtitle: _editMode
          ? 'Ubah target dan batas waktu'
          : 'Tentukan target dan batas waktu',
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
        AppTextField(
          label: 'Jumlah Target',
          placeholder: '1.000.000',
          controller: _amount,
          prefixIcon: CupertinoIcons.money_dollar,
          keyboardType: TextInputType.number,
          formatThousands: true,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: AppSpacing.base),
        Row(
          children: [
            Text('Batas waktu', style: theme.label),
            const Spacer(),
            Text(
              formatDate(_selected),
              style: AppTypography.label.copyWith(color: colors.primary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _Calendar(
          month: _month,
          selected: _selected,
          onMonthChanged: (delta) => setState(() {
            _month = DateTime(_month.year, _month.month + delta, 1);
          }),
          onSelect: (date) => setState(() => _selected = date),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: AppButton(
                title: 'Batal',
                variant: AppButtonVariant.ghost,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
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
        ),
      ],
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.month,
    required this.selected,
    required this.onMonthChanged,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selected;
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<DateTime> onSelect;

  static const _dayNames = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final today = DateTime.now();
    final minimum = DateTime(today.year, today.month, today.day + 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = DateTime(month.year, month.month, 1).weekday % 7;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.mediumAll,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => onMonthChanged(-1),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(CupertinoIcons.chevron_back,
                      size: 16, color: colors.primary),
                ),
              ),
              Expanded(
                child: Text(
                  formatMonthYear(month),
                  textAlign: TextAlign.center,
                  style: AppTypography.callout.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => onMonthChanged(1),
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(CupertinoIcons.chevron_forward,
                      size: 16, color: colors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final name in _dayNames)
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
              return SizedBox(
                height: cell * ((leading + daysInMonth) / 7).ceil(),
                child: Stack(
                  children: [
                    for (var day = 1; day <= daysInMonth; day++)
                      _dayCell(
                        context,
                        day: day,
                        index: leading + day - 1,
                        cell: cell,
                        minimum: minimum,
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _dayCell(
    BuildContext context, {
    required int day,
    required int index,
    required double cell,
    required DateTime minimum,
  }) {
    final colors = context.colors;
    final date = DateTime(month.year, month.month, day);
    final disabled = date.isBefore(minimum);
    final isSelected = date.year == selected.year &&
        date.month == selected.month &&
        date.day == selected.day;

    return Positioned(
      left: (index % 7) * cell,
      top: (index ~/ 7) * cell,
      width: cell,
      height: cell,
      child: GestureDetector(
        onTap: disabled ? null : () => onSelect(date),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Container(
            width: cell - 6,
            height: cell - 6,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? colors.primary : null,
              borderRadius: AppRadius.smallAll,
            ),
            child: Text(
              '$day',
              style: AppTypography.subheadline.copyWith(
                color: isSelected
                    ? colors.surfaceElevated
                    : disabled
                        ? colors.textTertiary
                        : colors.textPrimary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
