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
import 'package:enznrinn/core/design/tokens/user_style.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  UserName? _filter;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _loaded) return;
      _loaded = true;
      await ref.read(savingsProvider.notifier).loadWishlist();
    });
  }

  Future<void> _openCreateSheet() async {
    final error = await showAppModalSheet<String>(
      context,
      builder: (_) => const WishlistSheet(),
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

  Future<void> _confirmDelete(WishlistItem item) async {
    await showAppActionSheet(
      context,
      title: 'Hapus Wishlist',
      message: 'Yakin ingin menghapus item ini?',
      actions: [
        AppSheetAction(
          label: 'Hapus',
          destructive: true,
          onPressed: () =>
              ref.read(savingsProvider.notifier).deleteWishlistItem(item.id),
        ),
        const AppSheetAction(label: 'Batal', onPressed: _noop, cancel: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final savings = ref.watch(savingsProvider);
    final items = savings.wishlist;
    final filtered = _filter == null
        ? items
        : items.where((w) => w.user == _filter).toList(growable: false);

    return AppScaffold(
      child: AppScrollView(
        slivers: [
          AppHeader(
            title: 'Wishlist',
            subtitle: 'Impian dan aktivitas bersama',
            action: HeaderIconButton(
              icon: CupertinoIcons.add,
              semanticLabel: 'Tambah wishlist',
              filled: true,
              onPressed: _openCreateSheet,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                AppChip(
                  label: 'Semua',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                for (final user in UserName.values) ...[
                  const SizedBox(width: AppSpacing.sm),
                  AppChip(
                    label: user.label,
                    selected: _filter == user,
                    color: userColor(user),
                    icon: userIcon(user),
                    onTap: () => setState(() => _filter = user),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (savings.isFirstLoad && items.isEmpty)
            const _WishlistSkeleton()
          else if (filtered.isEmpty)
            AppSurface(
              radius: AppRadius.large,
              child: AppEmptyState(
                icon: CupertinoIcons.sparkles,
                title: _filter == null
                    ? 'Belum ada wishlist'
                    : 'Belum ada untuk ${_filter!.label}',
                message: _filter == null
                    ? 'Tambahkan aktivitas atau impian bersama'
                    : 'Coba pilih filter lain atau tambah item baru.',
                compact: true,
                action: _filter == null
                    ? null
                    : AppButton(
                        title: 'Lihat semua',
                        variant: AppButtonVariant.outline,
                        size: AppButtonSize.small,
                        onPressed: () => setState(() => _filter = null),
                      ),
              ),
            )
          else
            AppFadeIn(
              child: AppGroupedSurface(
                radius: AppRadius.large,
                blur: false,
                children: [
                  for (var i = 0; i < filtered.length; i++) ...[
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.base + 34,
                        ),
                        child: Container(
                          height: 0.5,
                          color: theme.colors.separator,
                        ),
                      ),
                    _WishlistRow(
                      item: filtered[i],
                      onToggle: () => ref
                          .read(savingsProvider.notifier)
                          .toggleWishlistItem(filtered[i].id),
                      onDelete: () => _confirmDelete(filtered[i]),
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                '${items.where((w) => w.isAchieved).length} dari ${items.length} tercapai',
                style: theme.caption,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

class _WishlistRow extends StatelessWidget {
  const _WishlistRow({
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final WishlistItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final accent = userColor(item.user);
    final prio = switch (item.priority) {
      Priority.low => (color: colors.success, icon: CupertinoIcons.arrow_down),
      Priority.medium => (
          color: colors.warning,
          icon: CupertinoIcons.minus_circle
        ),
      Priority.high => (color: colors.error, icon: CupertinoIcons.arrow_up),
    };
    final prioFg = colors.readable(prio.color);

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.only(top: 2, right: AppSpacing.sm),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.isAchieved ? colors.success : null,
                  border: Border.all(
                    color: item.isAchieved ? colors.success : colors.border,
                    width: 2,
                  ),
                ),
                child: item.isAchieved
                    ? Icon(CupertinoIcons.checkmark,
                        size: 13, color: colors.surfaceElevated)
                    : null,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onToggle,
                  child: Text(
                    item.name,
                    style: AppTypography.body.copyWith(
                      color: item.isAchieved
                          ? colors.textTertiary
                          : colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      decoration: item.isAchieved
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: colors.textTertiary,
                    ),
                  ),
                ),
                if (item.price != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    formatCurrency(item.price!),
                    style: AppTypography.callout.tabular.copyWith(
                      color: item.isAchieved
                          ? colors.textTertiary
                          : colors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                if (item.notes != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.notes!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption
                        .copyWith(color: colors.textSecondary),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.soft(accent),
                        borderRadius: AppRadius.smallAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(userIcon(item.user), size: 10, color: accent),
                          const SizedBox(width: 3),
                          Text(
                            item.user.label,
                            style: AppTypography.labelSmall
                                .copyWith(color: accent, fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: colors.soft(prio.color, alpha: 0.16),
                  borderRadius: AppRadius.smallAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(prio.icon, size: 9, color: prioFg),
                    const SizedBox(width: 3),
                    Text(
                      item.priority.label,
                      style: AppTypography.labelSmall.copyWith(
                        color: prioFg,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              GestureDetector(
                onTap: onDelete,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(CupertinoIcons.trash,
                      size: 16, color: colors.textTertiary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class WishlistSheet extends ConsumerStatefulWidget {
  const WishlistSheet({super.key});

  @override
  ConsumerState<WishlistSheet> createState() => _WishlistSheetState();
}

class _WishlistSheetState extends ConsumerState<WishlistSheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _notes = TextEditingController();
  Priority _priority = Priority.medium;
  UserName _user = UserName.noval;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _user = ref.read(appSettingsProvider).currentUser;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Nama wishlist wajib diisi');
      return;
    }
    final price = _price.text.isEmpty ? null : parseFormattedNumber(_price.text);
    if (_price.text.isNotEmpty && (price == null || price <= 0)) {
      setState(() => _error = 'Masukkan budget yang valid');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final failure = await ref.read(savingsProvider.notifier).addWishlistItem(
          name: _name.text.trim(),
          priority: _priority,
          user: _user,
          price: price,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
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
      icon: CupertinoIcons.sparkles,
      title: 'Wishlist Baru',
      subtitle: 'Aktivitas atau impian bersama',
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
          label: 'Aktivitas / Impian',
          placeholder: 'Nonton bioskop bareng',
          controller: _name,
          prefixIcon: CupertinoIcons.star,
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Estimasi budget (opsional)',
          placeholder: 'Kosongkan jika gratis',
          controller: _price,
          prefixIcon: CupertinoIcons.money_dollar,
          keyboardType: TextInputType.number,
          formatThousands: true,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Catatan (opsional)',
          placeholder: 'Kapan, di mana, atau detail lainnya',
          controller: _notes,
          prefixIcon: CupertinoIcons.pencil,
        ),
        const SizedBox(height: AppSpacing.base),
        Align(
          alignment: Alignment.centerLeft,
          child: Text('Prioritas', style: theme.label),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final priority in Priority.values) ...[
              Expanded(
                child: AppChip(
                  label: priority.label,
                  selected: _priority == priority,
                  color: switch (priority) {
                    Priority.low => colors.success,
                    Priority.medium => colors.warning,
                    Priority.high => colors.error,
                  },
                  onTap: () => setState(() => _priority = priority),
                ),
              ),
              if (priority != Priority.values.last)
                const SizedBox(width: AppSpacing.sm),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        Row(
          children: [
            Text('Atas nama', style: theme.label),
            const Spacer(),
            for (final user in UserName.values) ...[
              GestureDetector(
                onTap: () => setState(() => _user = user),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _user == user
                        ? colors.soft(userColor(user))
                        : null,
                    borderRadius: AppRadius.pillAll,
                    border: Border.all(
                      color: _user == user ? userColor(user) : colors.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        userIcon(user),
                        size: 12,
                        color: _user == user
                            ? userColor(user)
                            : colors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        user.label,
                        style: AppTypography.caption.copyWith(
                          color: _user == user
                              ? userColor(user)
                              : colors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (user != UserName.values.last)
                const SizedBox(width: AppSpacing.sm),
            ],
          ],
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
                title: 'Tambah',
                expand: true,
                loading: _saving,
                onPressed: _saving ? null : _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WishlistSkeleton extends StatelessWidget {
  const _WishlistSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonScope(
    child: Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          const AppSurface(
            radius: AppRadius.large,
            blur: false,
            padding: EdgeInsets.all(AppSpacing.base),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox.circle(size: 24),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 160, height: 13, radius: 6),
                      SizedBox(height: 8),
                      SkeletonBox(width: 92, height: 11, radius: 5),
                      SizedBox(height: 10),
                      SkeletonBox(width: 64, height: 14, radius: 7),
                    ],
                  ),
                ),
                SkeletonBox(width: 54, height: 18, radius: 9),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
