import 'package:flutter/foundation.dart';

import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';

/// Appearance + theme settings. Independent axes (PRD §6).
@immutable
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.appearance,
    required this.blurEnabled,
    required this.currentUser,
  });

  final AppThemeMode themeMode;
  final AppAppearance appearance;
  final bool blurEnabled;
  final UserName currentUser;

  static const AppSettings initial = AppSettings(
    themeMode: AppThemeMode.light,
    appearance: AppAppearance.modernIOS,
    blurEnabled: true,
    currentUser: UserName.noval,
  );

  AppSettings copyWith({
    AppThemeMode? themeMode,
    AppAppearance? appearance,
    bool? blurEnabled,
    UserName? currentUser,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    appearance: appearance ?? this.appearance,
    blurEnabled: blurEnabled ?? this.blurEnabled,
    currentUser: currentUser ?? this.currentUser,
  );

  factory AppSettings.fromStore(PreferencesStore store) => AppSettings(
    themeMode: store.readTheme(),
    appearance: store.readAppearance(),
    blurEnabled: store.readBlurEnabled(),
    currentUser: UserName.fromServer(store.readUserName()),
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.themeMode == themeMode &&
      other.appearance == appearance &&
      other.blurEnabled == blurEnabled &&
      other.currentUser == currentUser;

  @override
  int get hashCode =>
      Object.hash(themeMode, appearance, blurEnabled, currentUser);
}

/// How far the savings home has got loading its one dashboard request.
enum LoadPhase {
  /// Nothing requested yet.
  idle,

  /// First load: the screen shows skeletons.
  firstLoad,

  /// A refresh over data that is already on screen: data stays, a hairline
  /// progress bar shows.
  refreshing,

  done,
  failed,
}

/// Aggregate savings state owned by the savings controller.
@immutable
class SavingsState {
  const SavingsState({
    this.recent = const [],
    this.balance = Balance.zero,
    this.target,
    this.wishlist = const [],
    this.diary = const [],
    this.phase = LoadPhase.idle,
    this.lastSynced,
    this.error,
  });

  /// The dashboard's recent transactions (server-limited, newest first).
  final List<Transaction> recent;
  final Balance balance;
  final SavingsTarget? target;
  final List<WishlistItem> wishlist;
  final List<DiaryEntry> diary;

  final LoadPhase phase;
  final DateTime? lastSynced;
  final String? error;

  bool get isLoading =>
      phase == LoadPhase.firstLoad || phase == LoadPhase.refreshing;
  bool get isFirstLoad => phase == LoadPhase.firstLoad;
  bool get hasData => lastSynced != null;

  SavingsState copyWith({
    List<Transaction>? recent,
    Balance? balance,
    SavingsTarget? target,
    bool clearTarget = false,
    List<WishlistItem>? wishlist,
    List<DiaryEntry>? diary,
    LoadPhase? phase,
    DateTime? lastSynced,
    String? error,
    bool clearError = false,
  }) => SavingsState(
    recent: recent ?? this.recent,
    balance: balance ?? this.balance,
    target: clearTarget ? null : (target ?? this.target),
    wishlist: wishlist ?? this.wishlist,
    diary: diary ?? this.diary,
    phase: phase ?? this.phase,
    lastSynced: lastSynced ?? this.lastSynced,
    error: clearError ? null : (error ?? this.error),
  );
}
