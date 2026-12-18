import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_service.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../exercises/presentation/providers/exercise_providers.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../data/datasources/quick_prefs_datasource.dart';
import '../../data/repositories/quick_prefs_repository_impl.dart';
import '../../domain/engine/quick_workout_generator.dart';
import '../../domain/entities/quick_workout.dart';
import '../../domain/repositories/quick_prefs_repository.dart';
import '../../domain/usecases/generate_quick_workout.dart';

final quickPrefsRepositoryProvider = Provider<QuickPrefsRepository>(
  (ref) => QuickPrefsRepositoryImpl(QuickPrefsDatasource(ref.read(prefsServiceProvider))),
);

/// The choices on the quick home screen. Saved on every change, so the app opens with them next time.
class QuickRequestNotifier extends Notifier<QuickRequest> {
  QuickPrefsRepository get _repo => ref.read(quickPrefsRepositoryProvider);

  @override
  QuickRequest build() {
    final feel = ref.watch(lastQuickFeelProvider);
    return _repo.load().copyWith(lastFeel: () => feel);
  }

  void _set(QuickRequest r) {
    state = r;
    _repo.save(r);
  }

  void setMinutes(int m) => _set(state.copyWith(minutes: m, seed: 0));
  void setFocus(MuscleGroup g) => _set(state.copyWith(focus: g, seed: 0));
  void setRest(int s) => _set(state.copyWith(restSeconds: s));
  void toggleEquipment(Equipment e) {
    final next = {...state.equipment};
    next.contains(e) ? next.remove(e) : next.add(e);
    _set(state.copyWith(equipment: next, seed: 0));
  }

  void setQuiet(bool v) => _set(state.copyWith(quietOnly: v, seed: 0));

  /// Same time and focus, different exercises.
  void shuffle() => state = state.copyWith(seed: state.seed + 1);
}

final quickRequestProvider = NotifierProvider<QuickRequestNotifier, QuickRequest>(QuickRequestNotifier.new);

/// The workout for the current request. Swapping one exercise keeps the rest.
class QuickWorkoutNotifier extends AsyncNotifier<QuickWorkout> {
  int _swaps = 0;

  @override
  Future<QuickWorkout> build() async {
    final request = ref.watch(quickRequestProvider);
    final r = await GenerateQuickWorkout(ref.watch(exerciseRepositoryProvider))(request);
    return r.match((f) => throw StateError(f.message), (w) => w);
  }

  /// Returns false when there is nothing else to swap in.
  Future<bool> swap(int block, int move) async {
    final w = state.value;
    if (w == null) return false;
    final catalog = await ref.read(exerciseCatalogProvider.future);
    final next = QuickWorkoutGenerator.swap(w, block, move, catalog, ++_swaps);
    if (next == null) return false;
    state = AsyncData(w.replaceMove(block, move, next));
    return true;
  }
}

final quickWorkoutProvider = AsyncNotifierProvider<QuickWorkoutNotifier, QuickWorkout>(QuickWorkoutNotifier.new);
