import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/hive_service.dart';
import '../../../../core/utils/clock_provider.dart';
import '../../../workout_session/domain/entities/session_plan.dart';
import '../../data/datasources/history_local_datasource.dart';
import '../../data/repositories/history_repository_impl.dart';
import '../../domain/engine/streak_calculator.dart';
import '../../domain/entities/workout_log.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/usecases/history_usecases.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepositoryImpl(HistoryLocalDatasource(ref.read(hiveServiceProvider))),
);

/// Every finished workout, newest first. Mutations update the list optimistically and
/// persist through the use cases.
class HistoryNotifier extends Notifier<List<WorkoutLog>> {
  HistoryRepository get _repo => ref.read(historyRepositoryProvider);

  @override
  List<WorkoutLog> build() {
    Future.microtask(reload);
    return const [];
  }

  Future<void> reload() async {
    final r = await GetHistory(_repo)();
    r.match((_) {}, (list) => state = list);
  }

  Future<void> add(WorkoutLog log) async {
    state = [log, ...state.where((l) => l.id != log.id)];
    await LogWorkout(_repo)(log);
  }

  Future<void> setFeel(String id, Feel feel) async {
    final log = state.where((l) => l.id == id).firstOrNull;
    if (log == null) return;
    await add(log.withFeel(feel));
  }
}

final historyProvider = NotifierProvider<HistoryNotifier, List<WorkoutLog>>(HistoryNotifier.new);

final currentStreakProvider = Provider<int>(
  (ref) => StreakCalculator.currentStreak(ref.watch(historyProvider), ref.watch(clockProvider)()),
);

final bestStreakProvider = Provider<int>((ref) => StreakCalculator.bestStreak(ref.watch(historyProvider)));

final thisWeekProvider = Provider<WeekSummary>(
  (ref) => StreakCalculator.week(ref.watch(historyProvider), ref.watch(clockProvider)()),
);

/// The last quick workout's feel, so the next one can be made easier or harder.
final lastQuickFeelProvider = Provider<Feel?>(
  (ref) => ref.watch(historyProvider).where((l) => l.source == SessionSource.quick && l.feel != null).firstOrNull?.feel,
);
