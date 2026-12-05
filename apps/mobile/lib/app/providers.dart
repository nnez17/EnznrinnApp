import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:enznrinn/core/data/api_repositories.dart';
import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/core/design/tokens/glass_tokens.dart';
import 'package:enznrinn/core/network/api_client.dart';
import 'package:enznrinn/core/storage/preferences_store.dart';
import 'package:enznrinn/core/utils/formatters.dart';
import 'package:enznrinn/app/app_state.dart';

/// Overridden in `main()` after [SharedPreferences] loads.
final preferencesStoreProvider = Provider<PreferencesStore>(
  (ref) => throw UnimplementedError('preferencesStoreProvider not overridden'),
);

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final transactionsApiProvider =
    Provider((ref) => TransactionsApi(ref.watch(apiClientProvider)));
final balanceApiProvider =
    Provider((ref) => BalanceApi(ref.watch(apiClientProvider)));
final targetsApiProvider =
    Provider((ref) => TargetsApi(ref.watch(apiClientProvider)));
final wishlistApiProvider =
    Provider((ref) => WishlistApi(ref.watch(apiClientProvider)));
final diaryApiProvider =
    Provider((ref) => DiaryApi(ref.watch(apiClientProvider)));
final cycleApiProvider =
    Provider((ref) => CycleApi(ref.watch(apiClientProvider)));

/// Server-filtered transaction history (type/user) + totals.
final historyProvider = FutureProvider.family<HistoryPage, ({String? type, String? user})>(
  (ref, filter) => ref.watch(transactionsApiProvider).history(
        type: filter.type,
        user: filter.user,
      ),
);

/// Theme + appearance settings, persisted on every change.
class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() =>
      AppSettings.fromStore(ref.read(preferencesStoreProvider));

  PreferencesStore get _store => ref.read(preferencesStoreProvider);

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (state.themeMode == mode) return;
    state = state.copyWith(themeMode: mode);
    await _store.writeTheme(mode);
  }

  Future<void> setAppearance(AppAppearance appearance) async {
    if (state.appearance == appearance) return;
    state = state.copyWith(appearance: appearance);
    await _store.writeAppearance(appearance);
  }

  Future<void> setBlurEnabled(bool enabled) async {
    if (state.blurEnabled == enabled) return;
    state = state.copyWith(blurEnabled: enabled);
    await _store.writeBlurEnabled(enabled);
  }

  Future<void> setCurrentUser(UserName user) async {
    if (state.currentUser == user) return;
    state = state.copyWith(currentUser: user);
    await _store.writeUserName(user.label);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
  AppSettingsController.new,
);

/// Savings data controller. One controller owns every mutation so a write
/// always reloads the derived views (running balance + aggregate balance),
/// so derived totals never go stale.
class SavingsController extends Notifier<SavingsState> {
  @override
  SavingsState build() => const SavingsState();

  Future<void> _reloadAfterTxChange() async {
    final transactionsApi = ref.read(transactionsApiProvider);
    final balanceApi = ref.read(balanceApiProvider);
    final results = await Future.wait([
      transactionsApi.list(),
      balanceApi.get(),
    ]);
    state = state.copyWith(
      transactions: results[0] as List<Transaction>,
      balance: results[1] as Balance,
    );
  }

  Future<void> sync() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final results = await Future.wait([
        ref.read(transactionsApiProvider).list(),
        ref.read(balanceApiProvider).get(),
        ref.read(targetsApiProvider).list(),
      ]);
      state = state.copyWith(
        transactions: results[0] as List<Transaction>,
        balance: results[1] as Balance,
        target: (results[2] as List<SavingsTarget>).firstOrNull,
        clearTarget: (results[2] as List<SavingsTarget>).isEmpty,
        isLoading: false,
        isOnline: true,
        lastSynced: DateTime.now(),
      );
      // Secondary data loads in parallel; failures must not fail the sync.
      _loadWishlist();
      _loadDiary();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isOnline: false,
        error: _message(e, 'Sync gagal'),
      );
    }
  }

  Future<void> _loadWishlist() async {
    try {
      final items = await ref.read(wishlistApiProvider).list();
      state = state.copyWith(wishlist: items);
    } catch (_) {
      state = state.copyWith(error: 'Gagal muat wishlist');
    }
  }

  Future<void> _loadDiary() async {
    try {
      final entries = await ref.read(diaryApiProvider).list();
      state = state.copyWith(diary: entries);
    } catch (_) {
      state = state.copyWith(error: 'Gagal muat diary');
    }
  }

  Future<void> loadWishlist() => _loadWishlist();

  Future<void> loadDiary() => _loadDiary();

  /// Returns an error message for the UI, or null on success.
  Future<String?> addTransaction({
    required TransactionType type,
    required int amount,
    required String note,
    required UserName user,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      await ref.read(transactionsApiProvider).create(
            user: user,
            type: type,
            amount: amount,
            note: note,
          );
      await _reloadAfterTxChange();
      state = state.copyWith(isOnline: true);
      return null;
    } catch (e) {
      state = state.copyWith(error: _message(e, 'Gagal menyimpan transaksi'));
      return _message(e, 'Gagal menyimpan transaksi');
    }
  }

  Future<String?> deleteTransaction(String id) async {
    state = state.copyWith(clearError: true);
    try {
      await ref.read(transactionsApiProvider).remove(id);
      await _reloadAfterTxChange();
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal hapus transaksi');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> setTarget({
    required int targetAmount,
    required DateTime deadline,
  }) async {
    try {
      final target = await ref.read(targetsApiProvider).create(
            targetAmount: targetAmount,
            deadline: deadline,
          );
      state = state.copyWith(target: target);
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal simpan target');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> updateTarget({
    required int targetAmount,
    required DateTime deadline,
  }) async {
    final current = state.target;
    if (current == null) return null;
    try {
      final target = await ref.read(targetsApiProvider).update(
            current.id,
            targetAmount: targetAmount,
            deadline: deadline,
          );
      state = state.copyWith(target: target);
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal update target');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> deleteTarget() async {
    final current = state.target;
    if (current == null) return null;
    try {
      await ref.read(targetsApiProvider).remove(current.id);
      state = state.copyWith(clearTarget: true);
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal hapus target');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> addWishlistItem({
    required String name,
    required Priority priority,
    required UserName user,
    int? price,
    String? notes,
  }) async {
    try {
      final item = await ref.read(wishlistApiProvider).create(
            id: '${DateTime.now().millisecondsSinceEpoch}-w',
            name: name,
            priority: priority,
            user: user,
            price: price,
            notes: notes,
          );
      state = state.copyWith(wishlist: [item, ...state.wishlist]);
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal simpan wishlist');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> toggleWishlistItem(String id) async {
    final item = state.wishlist.where((w) => w.id == id).firstOrNull;
    if (item == null) return null;
    final next = !item.isAchieved;
    try {
      await ref.read(wishlistApiProvider).update(id, isAchieved: next);
      state = state.copyWith(
        wishlist: [
          for (final w in state.wishlist)
            if (w.id == id) w.copyWith(isAchieved: next) else w,
        ],
      );
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal update wishlist');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> deleteWishlistItem(String id) async {
    try {
      await ref.read(wishlistApiProvider).remove(id);
      state = state.copyWith(
        wishlist: state.wishlist.where((w) => w.id != id).toList(),
      );
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal hapus wishlist');
      state = state.copyWith(error: message);
      return message;
    }
  }

  /// One entry per day: the backend updates the same-date row.
  Future<String?> saveDiaryEntry({
    required DateTime date,
    required String content,
    required UserName user,
    MoodType? mood,
  }) async {
    try {
      final saved = await ref.read(diaryApiProvider).save(
            date: date,
            content: content,
            user: user,
            mood: mood,
          );
      final others = state.diary
          .where((d) => dateKey(d.date) != dateKey(saved.date))
          .toList();
      state = state.copyWith(
        diary: [saved, ...others]
          ..sort((a, b) => b.date.compareTo(a.date)),
      );
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal simpan jurnal');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> updateDiaryEntry(
    String id, {
    String? content,
    MoodType? mood,
  }) async {
    try {
      await ref.read(diaryApiProvider).update(id, content: content, mood: mood);
      state = state.copyWith(
        diary: [
          for (final d in state.diary)
            if (d.id == id)
              DiaryEntry(
                id: d.id,
                date: d.date,
                content: content ?? d.content,
                mood: mood ?? d.mood,
                createdAt: d.createdAt,
                updatedAt: DateTime.now(),
                user: d.user,
              )
            else
              d,
        ],
      );
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal update jurnal');
      state = state.copyWith(error: message);
      return message;
    }
  }

  Future<String?> deleteDiaryEntry(String id) async {
    try {
      await ref.read(diaryApiProvider).remove(id);
      state = state.copyWith(
        diary: state.diary.where((d) => d.id != id).toList(),
      );
      return null;
    } catch (e) {
      final message = _message(e, 'Gagal hapus jurnal');
      state = state.copyWith(error: message);
      return message;
    }
  }

  String _message(Object error, String fallback) =>
      error is Exception ? error.toString() : fallback;
}

final savingsProvider = NotifierProvider<SavingsController, SavingsState>(
  SavingsController.new,
);
