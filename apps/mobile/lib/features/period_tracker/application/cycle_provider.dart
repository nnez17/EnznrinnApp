import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:enznrinn/core/models/models.dart';
import 'package:enznrinn/app/providers.dart';

/// Which month the tracker shows; the server derives that month's grid.
class CycleMonthController extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void previous() => state = DateTime(state.year, state.month - 1, 1);
  void next() => state = DateTime(state.year, state.month + 1, 1);
}

final cycleMonthProvider =
    NotifierProvider<CycleMonthController, DateTime>(CycleMonthController.new);

/// Derived cycle view for [cycleMonthProvider] (status + grid + phase copy).
final cycleOverviewProvider = FutureProvider<CycleOverview?>((ref) {
  final month = ref.watch(cycleMonthProvider);
  return ref.watch(cycleApiProvider).overview(year: month.year, month: month.month);
});

/// Cycle data (singleton on the backend). `null` = not configured yet.
class CycleController extends AsyncNotifier<CycleData?> {
  @override
  Future<CycleData?> build() => ref.read(cycleApiProvider).get();

  Future<String?> save(CycleData data) async {
    final previous = state;
    state = AsyncData(data);
    try {
      final saved = await ref.read(cycleApiProvider).save(data);
      state = AsyncData(saved);
      ref.invalidate(cycleOverviewProvider);
      return null;
    } catch (e) {
      state = previous;
      return e.toString();
    }
  }

  Future<String?> reset() async {
    final previous = state;
    state = const AsyncData(null);
    try {
      await ref.read(cycleApiProvider).reset();
      ref.invalidate(cycleOverviewProvider);
      return null;
    } catch (e) {
      state = previous;
      return e.toString();
    }
  }
}

final cycleProvider = AsyncNotifierProvider<CycleController, CycleData?>(
  CycleController.new,
);
