import 'dart:convert';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:enznrinn/app/providers.dart';
import 'package:enznrinn/core/design/effects/glass_surfaces.dart';
import 'package:enznrinn/core/design/styles/app_theme.dart';
import 'package:enznrinn/core/design/tokens/app_spacing.dart';
import 'package:enznrinn/core/design/tokens/app_typography.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/design/widgets/app_button.dart';
import 'package:enznrinn/core/design/widgets/app_navigation_bar.dart';
import 'package:enznrinn/core/design/widgets/app_scaffold.dart';
import 'package:enznrinn/core/design/widgets/app_skeleton.dart';
import 'package:enznrinn/core/network/api_client.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/features/diary/presentation/diary_screen.dart';
import 'package:enznrinn/features/period_tracker/presentation/period_tracker_screen.dart';
import 'package:enznrinn/features/savings/presentation/savings_dashboard_screen.dart';
import 'package:enznrinn/features/savings/presentation/savings_history_screen.dart';
import 'package:enznrinn/features/savings/presentation/savings_target_screen.dart';
import 'package:enznrinn/features/settings/presentation/settings_screen.dart';
import 'package:enznrinn/features/wishlist/presentation/wishlist_screen.dart';

/// Previews for every screen, in every appearance and both brightnesses.
///
/// The screens talk to the real repositories, so the previews override the
/// network with [_PreviewApi] — a canned Dio adapter. That keeps what you see
/// in the previewer identical to what the app renders from a live response,
/// including parsing, empty states and the dashboard's single request.
class _PreviewApi implements HttpClientAdapter {
  _PreviewApi({this.failDashboard = false});

  /// Simulates a dead backend so the error/retry state can be reviewed.
  final bool failDashboard;

  static final _now = DateTime(2026, 12, 5, 9);

  static final _txs = [
    {
      'id': 't1',
      'user': 'Noval',
      'type': 'income',
      'amount': 1500000,
      'note': 'Gaji bulanan',
      'date': _now.toIso8601String(),
      'balance': 4250000,
    },
    {
      'id': 't2',
      'user': 'Kharin',
      'type': 'expense',
      'amount': 250000,
      'note': 'Belanja mingguan',
      'date': _now.subtract(const Duration(days: 1)).toIso8601String(),
      'balance': 2750000,
    },
    {
      'id': 't3',
      'user': 'Noval',
      'type': 'expense',
      'amount': 90000,
      'note': 'Bensin',
      'date': _now.subtract(const Duration(days: 2)).toIso8601String(),
      'balance': 3000000,
    },
    {
      'id': 't4',
      'user': 'Kharin',
      'type': 'income',
      'amount': 400000,
      'note': 'Freelance',
      'date': _now.subtract(const Duration(days: 3)).toIso8601String(),
      'balance': 3090000,
    },
  ];

  static final _wishlist = [
    {
      'id': 'w1',
      'name': 'Nonton bioskop bareng',
      'price': 200000,
      'priority': 'high',
      'notes': 'Weekend ini',
      'isAchieved': false,
      'createdAt': _now.toIso8601String(),
      'user': 'Noval',
    },
    {
      'id': 'w2',
      'name': 'Sepatu lari baru',
      'price': 850000,
      'priority': 'medium',
      'isAchieved': true,
      'createdAt': _now.subtract(const Duration(days: 4)).toIso8601String(),
      'user': 'Kharin',
    },
  ];

  static final _diary = [
    {
      'id': 'd1',
      'date': _now.toIso8601String(),
      'content': 'Hari yang tenang. Kita masak bareng dan nonton film.',
      'mood': 'happy',
      'createdAt': _now.toIso8601String(),
      'updatedAt': _now.toIso8601String(),
      'user': 'Noval',
    },
    {
      'id': 'd2',
      'date': _now.subtract(const Duration(days: 2)).toIso8601String(),
      'content': 'Capek kerja, tapi tetap semangat.',
      'mood': 'neutral',
      'createdAt': _now.toIso8601String(),
      'updatedAt': _now.toIso8601String(),
      'user': 'Kharin',
    },
  ];

  static final _target = {
    'id': 'g1',
    'targetAmount': 10000000,
    'currentAmount': 4250000,
    'progress': 42.5,
    'detail': {
      'fraction': 0.425,
      'daysLeft': 26,
      'dailyNeeded': 221154,
      'isCompleted': false,
      'isOverdue': false,
    },
    'deadline': _now.add(const Duration(days: 26)).toIso8601String(),
    'createdAt': _now.toIso8601String(),
  };

  static final _balance = {
    'balance': 4250000,
    'totalIncome': 6500000,
    'totalExpense': 2250000,
    'todayIncome': 250000,
    'todayExpense': 75000,
  };

  static Map<String, dynamic> _overview() => {
    'year': _now.year,
    'month': _now.month,
    'cycleLength': 28,
    'periodDuration': 5,
    'status': {
      'daysUntil': 9,
      'nextPeriodDate': DateTime(
        _now.year,
        _now.month,
        _now.day + 9,
      ).toIso8601String(),
      'isPeriodDay': false,
      'phase': 'luteal',
      'dayInCycle': 19,
      'hasStarted': true,
    },
    'weeks': [
      for (var week = 0; week < 5; week++)
        [
          for (var day = 0; day < 7; day++)
            if (week * 7 + day < 31)
              {
                'date': DateTime(
                  _now.year,
                  _now.month,
                  week * 7 + day + 1,
                ).toIso8601String(),
                'phase': (week * 7 + day) % 28 < 5
                    ? 'menstruation'
                    : (week * 7 + day) % 28 < 13
                    ? 'follicular'
                    : (week * 7 + day) % 28 < 16
                    ? 'ovulation'
                    : 'luteal',
                'dayInCycle': (week * 7 + day) % 28 + 1,
                'isFuture': week * 7 + day > 4,
                'isToday': week * 7 + day == 4,
              }
            else
              null,
        ],
    ],
    'phases': {
      'menstruation': {
        'label': 'Menstruasi',
        'description': 'Fase awal siklus.',
        'tips': 'Istirahat cukup dan minum air.',
        'color': '#D9535C',
        'bgColor': '#FDE8EA',
        'icon': 'drop',
      },
      'follicular': {
        'label': 'Folikular',
        'description': 'Energi mulai naik.',
        'tips': 'Waktu bagus untuk olahraga.',
        'color': '#4E9A3F',
        'bgColor': '#EAF5E6',
        'icon': 'leaf',
      },
      'ovulation': {
        'label': 'Ovulasi',
        'description': 'Puncak kesuburan.',
        'tips': 'Jaga hidrasi.',
        'color': '#B8860B',
        'bgColor': '#FDF6DF',
        'icon': 'sparkles',
      },
      'luteal': {
        'label': 'Luteal (PMS)',
        'description': 'Menjelang haid.',
        'tips': 'Kurangi kafein.',
        'color': '#8A63B8',
        'bgColor': '#F1EBF9',
        'icon': 'moon',
      },
    },
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    Object? body;

    if (path.contains('/dashboard')) {
      if (failDashboard) {
        return ResponseBody.fromString(
          jsonEncode({
            'error': {
              'code': 'DATABASE_ERROR',
              'message': 'Terjadi kesalahan pada server.',
            },
          }),
          500,
          headers: _json,
        );
      }
      body = {
        'balance': _balance,
        'recent': _txs,
        'target': _target,
        'wishlist': _wishlist,
        'diary': _diary,
      };
    } else if (path.contains('/transactions/history')) {
      body = {
        'items': _txs,
        'summary': {
          'income': _balance['totalIncome'],
          'expense': _balance['totalExpense'],
          'balance': _balance['balance'],
        },
        'total': _txs.length,
      };
    } else if (path.contains('/transactions')) {
      body = _txs;
    } else if (path.contains('/balance')) {
      body = _balance;
    } else if (path.contains('/targets')) {
      body = [_target];
    } else if (path.contains('/wishlist')) {
      body = _wishlist;
    } else if (path.contains('/diary')) {
      body = _diary;
    } else if (path.contains('/cycle/overview')) {
      body = _overview();
    } else if (path.contains('/cycle')) {
      body = {
        'lastPeriodStart': _now.toIso8601String(),
        'cycleLength': 28,
        'periodDuration': 5,
      };
    } else {
      body = <String, dynamic>{};
    }

    return ResponseBody.fromString(jsonEncode(body), 200, headers: _json);
  }

  static const _json = {
    Headers.contentTypeHeader: ['application/json; charset=utf-8'],
  };

  @override
  void close({bool force = false}) {}
}

/// Mounts a screen the way the app does: theme scope, providers, formatters.
class _PreviewHost extends StatelessWidget {
  const _PreviewHost({
    required this.mode,
    required this.appearance,
    required this.child,
    this.failDashboard = false,
    this.blurEnabled = true,
  });

  final AppThemeMode mode;
  final AppAppearance appearance;
  final Widget child;
  final bool failDashboard;
  final bool blurEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.resolve(mode, appearance, blurEnabled: blurEnabled);
    final client = ApiClient(
      dio: Dio(
        BaseOptions(
          baseUrl: 'https://preview.local/api/v1',
          validateStatus: (_) => true,
        ),
      )..httpClientAdapter = _PreviewApi(failDashboard: failDashboard),
    );

    return FutureBuilder<void>(
      future: initializeFormatters(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return ColoredBox(color: theme.colors.background);
        }
        return ProviderScope(
          overrides: [
            apiClientProvider.overrideWithValue(client),
            preferencesStoreProvider.overrideWithValue(
              PreferencesStore.memory(),
            ),
          ],
          child: CupertinoApp(
            debugShowCheckedModeBanner: false,
            theme: CupertinoThemeData(
              brightness: theme.colors.brightness,
              primaryColor: theme.colors.primary,
              scaffoldBackgroundColor: theme.colors.background,
              textTheme: CupertinoTextThemeData(
                textStyle: TextStyle(
                  fontFamily: 'SFProRounded',
                  fontSize: 16,
                  color: theme.colors.textPrimary,
                ),
              ),
            ),
            // Mirrors AppShell: no ancestor LiquidGlassLayer (a layer paints
            // below its child, so wrapping the shell would hide the glass).
            // Each surface owns its layer.
            builder: (context, _) => AppThemeScope(
              theme: theme,
              child: BackdropGroup(child: child),
            ),
          ),
        );
      },
    );
  }
}

/// A screen-sized frame with the floating navigation bar under it.
class _Screen extends StatelessWidget {
  const _Screen({
    required this.mode,
    required this.appearance,
    required this.body,
    this.index = 0,
    this.failDashboard = false,
    this.blurEnabled = true,
    this.height = 844,
  });

  final AppThemeMode mode;
  final AppAppearance appearance;
  final Widget body;
  final int index;
  final bool failDashboard;
  final bool blurEnabled;
  final double height;

  @override
  Widget build(BuildContext context) => _PreviewHost(
    mode: mode,
    appearance: appearance,
    failDashboard: failDashboard,
    blurEnabled: blurEnabled,
    child: SizedBox(
      width: 390,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: body),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppNavigationBar(currentIndex: index, onSelect: (_) {}),
          ),
        ],
      ),
    ),
  );
}

// ── Dashboard ──

@Preview(group: 'Screens', name: '1. Tabungan — Liquid Glass, Terang')
Widget previewDashboardLiquidLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: SavingsDashboardScreen(),
);

@Preview(group: 'Screens', name: '2. Tabungan — Liquid Glass, Gelap')
Widget previewDashboardLiquidDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: SavingsDashboardScreen(),
);

@Preview(group: 'Screens', name: '3. Tabungan — Modern iOS, Gelap')
Widget previewDashboardModernDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.modernIOS,
  body: SavingsDashboardScreen(),
);

@Preview(group: 'Screens', name: '4. Tabungan — Regular Glass, Terang')
Widget previewDashboardRegularLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.regularGlass,
  body: SavingsDashboardScreen(),
);

@Preview(group: 'Screens', name: '5. Tabungan — Kharin, Liquid Glass')
Widget previewDashboardKharin() => const _Screen(
  mode: AppThemeMode.kharin,
  appearance: AppAppearance.liquidGlass,
  body: SavingsDashboardScreen(),
);

@Preview(group: 'Screens', name: '6. Tabungan — Gagal muat (retry)')
Widget previewDashboardError() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: SavingsDashboardScreen(),
  failDashboard: true,
);

@Preview(group: 'Screens', name: '7. Tabungan — Blur dimatikan')
Widget previewDashboardNoBlur() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: SavingsDashboardScreen(),
  blurEnabled: false,
);

// ── Other tabs ──

@Preview(group: 'Screens', name: '8. Wishlist — Liquid Glass, Terang')
Widget previewWishlistLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: WishlistScreen(),
  index: 1,
);

@Preview(group: 'Screens', name: '9. Wishlist — Liquid Glass, Gelap')
Widget previewWishlistDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: WishlistScreen(),
  index: 1,
);

@Preview(group: 'Screens', name: '10. Diary — Liquid Glass, Terang')
Widget previewDiaryLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: DiaryScreen(),
  index: 2,
);

@Preview(group: 'Screens', name: '11. Diary — Liquid Glass, Gelap')
Widget previewDiaryDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: DiaryScreen(),
  index: 2,
);

@Preview(group: 'Screens', name: '12. Siklus — Liquid Glass, Terang')
Widget previewCycleLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: PeriodTrackerScreen(),
  index: 3,
);

@Preview(group: 'Screens', name: '13. Siklus — Liquid Glass, Gelap')
Widget previewCycleDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: PeriodTrackerScreen(),
  index: 3,
);

@Preview(group: 'Screens', name: '14. Pengaturan — Liquid Glass, Terang')
Widget previewSettingsLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: SettingsScreen(),
  index: 4,
  height: 1000,
);

@Preview(group: 'Screens', name: '15. Pengaturan — Liquid Glass, Gelap')
Widget previewSettingsDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: SettingsScreen(),
  index: 4,
  height: 1000,
);

// ── Secondary screens ──

@Preview(group: 'Screens', name: '16. Riwayat — Liquid Glass, Terang')
Widget previewHistoryLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: SavingsHistoryScreen(),
  index: 0,
);

@Preview(group: 'Screens', name: '17. Riwayat — Liquid Glass, Gelap')
Widget previewHistoryDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: SavingsHistoryScreen(),
  index: 0,
);

@Preview(group: 'Screens', name: '18. Target — Liquid Glass, Terang')
Widget previewTargetLight() => const _Screen(
  mode: AppThemeMode.light,
  appearance: AppAppearance.liquidGlass,
  body: SavingsTargetScreen(),
  index: 0,
);

@Preview(group: 'Screens', name: '19. Target — Liquid Glass, Gelap')
Widget previewTargetDark() => const _Screen(
  mode: AppThemeMode.dark,
  appearance: AppAppearance.liquidGlass,
  body: SavingsTargetScreen(),
  index: 0,
);

// ── Material gallery ──

@Preview(group: 'Liquid Glass', name: 'Material gallery — Terang')
Widget previewGlassGalleryLight() => const _Gallery(mode: AppThemeMode.light);

@Preview(group: 'Liquid Glass', name: 'Material gallery — Gelap')
Widget previewGlassGalleryDark() => const _Gallery(mode: AppThemeMode.dark);

@Preview(group: 'Liquid Glass', name: 'Material gallery — Kharin')
Widget previewGlassGalleryKharin() => const _Gallery(mode: AppThemeMode.kharin);

class _Gallery extends StatelessWidget {
  const _Gallery({required this.mode});

  final AppThemeMode mode;

  @override
  Widget build(BuildContext context) => _PreviewHost(
    mode: mode,
    appearance: AppAppearance.liquidGlass,
    child: const SizedBox(
      width: 390,
      child: AppScaffold(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Liquid Glass', style: AppTypography.largeTitle),
              SizedBox(height: AppSpacing.xs),
              Text(
                'Tiga lapisan: blur, tint, dan rim spekular.',
                style: AppTypography.subheadline,
              ),
              SizedBox(height: AppSpacing.lg),
              LiquidGlassSurface(
                padding: EdgeInsets.all(AppSpacing.base),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kartu utama', style: AppTypography.headline),
                    SizedBox(height: 4),
                    Text(
                      'Tint gelap menahan teks tetap terbaca di atas latar apa pun.',
                      style: AppTypography.footnote,
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: LiquidGlassSurface(
                      radius: AppRadius.medium,
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          Icon(CupertinoIcons.bag, size: 20),
                          SizedBox(height: 6),
                          Text('Chip', style: AppTypography.label),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: RegularGlassSurface(
                      radius: AppRadius.medium,
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          Icon(CupertinoIcons.gift, size: 20),
                          SizedBox(height: 6),
                          Text('Regular', style: AppTypography.label),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              AppButton(title: 'Tombol primary', onPressed: _noop),
              SizedBox(height: AppSpacing.md),
              AppButton(
                title: 'Tombol glass',
                variant: AppButtonVariant.glass,
                onPressed: _noop,
              ),
              SizedBox(height: AppSpacing.lg),
              _SkeletonDemo(),
            ],
          ),
        ),
      ),
    ),
  );

  static void _noop() {}
}

class _SkeletonDemo extends StatelessWidget {
  const _SkeletonDemo();

  @override
  Widget build(BuildContext context) => const SkeletonScope(
    child: LiquidGlassSurface(
      padding: EdgeInsets.all(AppSpacing.base),
      child: Row(
        children: [
          SkeletonBox.circle(size: 36),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 150, height: 12, radius: 6),
                SizedBox(height: 8),
                SkeletonBox(width: 96, height: 10, radius: 5),
              ],
            ),
          ),
          SkeletonBox(width: 60, height: 18, radius: 9),
        ],
      ),
    ),
  );
}
