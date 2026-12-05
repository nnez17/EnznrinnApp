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
  }) =>
      AppSettings(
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

/// Aggregate savings state owned by the savings controller.
@immutable
class SavingsState {
  const SavingsState({
    this.transactions = const [],
    this.balance = Balance.zero,
    this.target,
    this.wishlist = const [],
    this.diary = const [],
    this.isLoading = false,
    this.isOnline = false,
    this.lastSynced,
    this.error,
  });

  final List<Transaction> transactions;
  final Balance balance;
  final SavingsTarget? target;
  final List<WishlistItem> wishlist;
  final List<DiaryEntry> diary;
  final bool isLoading;
  final bool isOnline;
  final DateTime? lastSynced;
  final String? error;

  SavingsState copyWith({
    List<Transaction>? transactions,
    Balance? balance,
    SavingsTarget? target,
    bool clearTarget = false,
    List<WishlistItem>? wishlist,
    List<DiaryEntry>? diary,
    bool? isLoading,
    bool? isOnline,
    DateTime? lastSynced,
    String? error,
    bool clearError = false,
  }) =>
      SavingsState(
        transactions: transactions ?? this.transactions,
        balance: balance ?? this.balance,
        target: clearTarget ? null : (target ?? this.target),
        wishlist: wishlist ?? this.wishlist,
        diary: diary ?? this.diary,
        isLoading: isLoading ?? this.isLoading,
        isOnline: isOnline ?? this.isOnline,
        lastSynced: lastSynced ?? this.lastSynced,
        error: clearError ? null : (error ?? this.error),
      );
}
