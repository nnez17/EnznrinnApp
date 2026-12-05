import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_colors.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/widgets/app_action_sheet.dart';
import 'package:enznrinn/core/design/widgets/app_scaffold.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/services/update_service.dart';
import 'package:enznrinn/core/design/tokens/user_style.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final UpdateService _updates = UpdateService();
  String _version = '';
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    _updates.currentVersion().then((value) {
      if (mounted) setState(() => _version = value);
    });
  }

  static void _noop() {}

  Future<void> _checkUpdate() async {
    if (_checkingUpdate) return;
    setState(() => _checkingUpdate = true);
    final info = await _updates.check();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);

    if (info == null) {
      await showAppActionSheet(
        context,
        title: 'Aplikasi Terbaru',
        message: 'Kamu sudah memakai versi terbaru Enznrinn.',
        actions: [
          const AppSheetAction(label: 'OK', onPressed: _noop, cancel: true),
        ],
      );
      return;
    }
    if (!mounted) return;
    await showAppActionSheet(
      context,
      title: 'Versi ${info.version} tersedia',
      message:
          'Versi aplikasi baru siap diunduh. Kamu akan dibawa ke '
          'layar instalasi Android.',
      actions: [
        AppSheetAction(
          label: 'Unduh & Pasang',
          onPressed: () => _downloadUpdate(info),
        ),
        const AppSheetAction(label: 'Nanti', onPressed: _noop, cancel: true),
      ],
    );
  }

  Future<void> _downloadUpdate(UpdateInfo info) async {
    final progress = ValueNotifier<double>(0);
    if (!mounted) return;
    var sheetOpen = true;
    final sheetFuture = showAppActionSheet(
      context,
      title: 'Mengunduh update',
      message:
          'Mohon tunggu, aplikasi akan membuka pemasang setelah unduhan '
          'selesai.',
      content: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (context, value, _) {
          final clamped = value.clamp(0.0, 1.0);
          final percent = (clamped * 100).round();
          final colors = context.colors;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: AppRadius.pillAll,
                child: Container(
                  height: 6,
                  width: double.infinity,
                  color: colors.border,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: clamped,
                    child: Container(color: colors.primary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$percent%',
                style: AppTypography.footnote.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
        },
      ),
      actions: [const AppSheetAction(label: 'Tutup', cancel: true, onPressed: _noop)],
    ).whenComplete(() {
      sheetOpen = false;
      progress.dispose();
    });
    try {
      await _updates.downloadAndInstall(
        info.url,
        onProgress: (value) {
          if (sheetOpen) progress.value = value;
        },
      );
      if (mounted && sheetOpen) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
    } catch (e) {
      if (mounted && sheetOpen) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
      if (!mounted) return;
      await showAppActionSheet(
        context,
        title: 'Gagal mengunduh',
        message: '$e',
        actions: [
          const AppSheetAction(label: 'OK', onPressed: _noop, cancel: true),
        ],
      );
    }
    await sheetFuture;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);

    return AppScaffold(
      child: AppScrollView(
        slivers: [
          const AppHeader(
            title: 'Pengaturan',
            subtitle: 'Sesuaikan tampilanmu',
          ),

          // ── Appearance ──
          const AppSectionLabel('Tampilan'),
          for (final appearance in AppAppearance.values) ...[
            _AppearanceOption(
              appearance: appearance,
              selected: settings.appearance == appearance,
              onTap: () => controller.setAppearance(appearance),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.xs),
          _SettingsRow(
            icon: CupertinoIcons.sparkles,
            title: 'Efek blur',
            subtitle: 'Matikan untuk perangkat lambat',
            trailing: _ThemedSwitch(
              key: const ValueKey('blur-switch'),
              value: settings.blurEnabled,
              onChanged: controller.setBlurEnabled,
            ),
          ),

          // ── Theme ──
          const AppSectionLabel('Tema'),
          AppGroupedSurface(
            children: [
              for (final mode in AppThemeMode.values)
                _ThemeRow(
                  mode: mode,
                  selected: settings.themeMode == mode,
                  onTap: () => controller.setThemeMode(mode),
                ),
            ],
          ),

          // ── User ──
          const AppSectionLabel('Profil'),
          AppGroupedSurface(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Row(
                  children: [
                    AppIconBubble(
                      icon: userIcon(settings.currentUser),
                      color: userColor(settings.currentUser),
                      size: 36,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.currentUser.label,
                            style: AppTypography.callout.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Transaksi baru atas nama ini',
                            style: theme.caption,
                          ),
                        ],
                      ),
                    ),
                    for (final user in UserName.values) ...[
                      AppChip(
                        label: user.label,
                        selected: settings.currentUser == user,
                        color: userColor(user),
                        onTap: () => controller.setCurrentUser(user),
                      ),
                      if (user != UserName.values.last)
                        const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // ── Application ──
          const AppSectionLabel('Aplikasi'),
          AppGroupedSurface(
            children: [
              _SettingsRow(
                icon: CupertinoIcons.arrow_2_circlepath,
                title: 'Periksa pembaruan',
                subtitle: _version.isEmpty ? 'Versi 2.0.0' : 'Versi $_version',
                trailing: _checkingUpdate
                    ? const CupertinoActivityIndicator(radius: 8)
                    : Icon(
                        CupertinoIcons.chevron_forward,
                        size: 15,
                        color: colors.textTertiary,
                      ),
                onTap: _checkUpdate,
              ),
              _SettingsRow(
                icon: CupertinoIcons.info_circle,
                title: 'Tentang aplikasi',
                subtitle: 'Enznrinn • tabungan bersama',
                trailing: Icon(
                  CupertinoIcons.chevron_forward,
                  size: 15,
                  color: colors.textTertiary,
                ),
                onTap: () => _showAbout(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Dibuat oleh Noval dengan ❤️ untuk pacarku Kharin',
            style: AppTypography.footnote.copyWith(
              color: colors.textTertiary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'v${_version.isEmpty ? '2.0.0' : _version}',
            style: AppTypography.caption.copyWith(color: colors.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _showAbout(BuildContext context) async {
    await showAppActionSheet(
      context,
      title: 'Enznrinn',
      message:
          'Aplikasi tabungan, wishlist, diary, dan pelacak siklus untuk '
          'Noval & Kharin.\n\nDibangun dengan Flutter.',
      actions: [
        const AppSheetAction(label: 'Tutup', cancel: true, onPressed: _noop),
      ],
    );
  }
}

/// One appearance card with a live material preview.
class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.appearance,
    required this.selected,
    required this.onTap,
  });

  final AppAppearance appearance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final accent = colors.primary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.08) : null,
          borderRadius: AppRadius.largeAll,
          border: Border.all(
            color: selected ? accent : colors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            AppearancePreview(
              appearance: appearance,
              themeMode: theme.mode,
              width: 84,
              height: 58,
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appearance.label,
                    style: AppTypography.callout.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    appearance.description,
                    style: AppTypography.caption.copyWith(
                      color: colors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? accent : null,
                border: Border.all(
                  color: selected ? accent : colors.border,
                  width: 1.6,
                ),
              ),
              child: selected
                  ? const Icon(
                      CupertinoIcons.checkmark,
                      size: 12,
                      color: Color(0xFFFFFFFF),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Material preview used by the appearance selector. Renders the actual
/// surface widget over the actual ambient backdrop, so what you see is what
/// the app paints — including the refraction, which a flat swatch hides.
class AppearancePreview extends StatelessWidget {
  const AppearancePreview({
    super.key,
    required this.appearance,
    required this.themeMode,
    required this.width,
    required this.height,
  });

  final AppAppearance appearance;
  final AppThemeMode themeMode;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = themeMode.colors;
    final spec = AppearanceSpec.resolve(appearance);
    final previewTheme = AppTheme.resolve(themeMode, appearance);
    final dark = colors.isDark;

    // The thumbnail is small, so it has to exaggerate what distinguishes each
    // material: a busy, saturated backdrop, and a card that covers most of it.
    // A card floating on a plain field makes all three look identical.
    final body = SizedBox(
      width: width,
      height: height,
      child: AppThemeScope(
        theme: previewTheme,
        child: ClipRSuperellipse(
          borderRadius: AppRadius.mediumAll,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: colors.background),
              // Backdrop: three overlapping colour fields, the thing the glass
              // is supposed to refract.
              Positioned(
                left: -width * 0.18,
                top: -height * 0.30,
                child: _Dot(color: colors.primary, size: width * 0.62),
              ),
              Positioned(
                right: -width * 0.14,
                top: height * 0.10,
                child: _Dot(color: colors.secondary, size: width * 0.50),
              ),
              Positioned(
                left: width * 0.16,
                bottom: -height * 0.34,
                child: _Dot(
                  color: dark ? colors.primary : colors.warning,
                  size: width * 0.56,
                ),
              ),
              Center(
                child: SizedBox(
                  width: width * 0.74,
                  height: height * 0.46,
                  child: switch (appearance) {
                    AppAppearance.modernIOS => _solidPreview(colors),
                    AppAppearance.liquidGlass => LiquidGlassSurface(
                      radius: AppRadius.small,
                      blurEnabled: spec.blurEnabled,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _previewLines(colors),
                    ),
                    AppAppearance.regularGlass => RegularGlassSurface(
                      radius: AppRadius.small,
                      blurEnabled: spec.blurEnabled,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _previewLines(colors),
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.mediumAll,
        border: Border.all(color: colors.border, width: 0.6),
      ),
      child: body,
    );
  }

  Widget _solidPreview(AppColors colors) => Container(
    decoration: BoxDecoration(
      color: colors.surfaceElevated,
      borderRadius: AppRadius.smallAll,
      border: Border.all(
        color: colors.isDark
            ? colors.glassBorder.withValues(alpha: 0.08)
            : colors.border,
        width: 0.6,
      ),
      boxShadow: [
        BoxShadow(
          color: colors.shadow,
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    padding: const EdgeInsets.all(5),
    child: _previewLines(colors),
  );

  // Fixed design box scaled down. Padding is part of the box, not applied
  // around it, so the thumbnail card can be shorter than a real card without
  // the lines spilling out of it.
  Widget _previewLines(AppColors colors) => FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: 34,
      // 4 + 3 + 3 + 3 + 6 = 19: the box must be at least as tall as the stack
      // it holds, or the Column overflows by a pixel.
      height: 19,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 4,
            width: 28,
            decoration: BoxDecoration(
              color: colors.textPrimary.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            height: 3,
            width: 20,
            decoration: BoxDecoration(
              color: colors.textSecondary.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 3),
          Container(
            height: 6,
            width: 16,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Soft colour field used inside the appearance thumbnail.
class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.85), color.withValues(alpha: 0)],
        ),
      ),
    ),
  );
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final palette = mode.colors;
    final icon = switch (mode) {
      AppThemeMode.light => CupertinoIcons.sun_max,
      AppThemeMode.dark => CupertinoIcons.moon,
      AppThemeMode.kharin => CupertinoIcons.heart,
    };

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            AppIconBubble(icon: icon, color: palette.primary, size: 30),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                mode.label,
                style: AppTypography.callout.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Row(
              children: [
                for (final swatch in [
                  palette.primary,
                  palette.secondary,
                  palette.background,
                  palette.surfaceElevated,
                ]) ...[
                  Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: swatch,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.border, width: 0.8),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: selected ? 1 : 0,
              child: Icon(
                CupertinoIcons.checkmark,
                size: 18,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AppSurface(
        glass: context.usesGlass,
        radius: AppRadius.medium,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            AppIconBubble(icon: icon, size: 30),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.callout.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) Text(subtitle!, style: theme.caption),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Minimal themed switch (no Material widget).
class _ThemedSwitch extends StatelessWidget {
  const _ThemedSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        toggled: value,
        label: 'Efek blur',
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: value ? colors.primary : colors.border,
            borderRadius: AppRadius.pillAll,
          ),
          child: AnimatedAlign(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
