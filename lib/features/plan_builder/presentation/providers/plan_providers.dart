import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/hive_service.dart';
import '../../../../core/utils/clock_provider.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../exercises/presentation/providers/exercise_providers.dart';
import '../../data/datasources/plan_local_datasource.dart';
import '../../data/repositories/plan_repository_impl.dart';
import '../../domain/entities/plan_preferences.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/plan_repository.dart';
import '../../domain/usecases/plan_usecases.dart';

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => PlanRepositoryImpl(PlanLocalDatasource(ref.read(hiveServiceProvider))),
);

/// The answers of the two setup steps, kept while the person moves between them.
class PlanDraftNotifier extends Notifier<PlanPreferences> {
  @override
  PlanPreferences build() => const PlanPreferences();

  Set<T> _toggle<T>(Set<T> s, T v) => s.contains(v) ? ({...s}..remove(v)) : {...s, v};

  void setGoal(PlanGoal g) => state = state.copyWith(goal: g);
  void setLevel(ExperienceLevel l) => state = state.copyWith(level: l);
  void toggleDay(int weekday) => state = state.copyWith(weekdays: _toggle(state.weekdays, weekday));
  void setMinutes(int m) => state = state.copyWith(sessionMinutes: m);
  void setPlace(TrainingPlace p) => state = state.copyWith(place: p, equipment: p.defaultEquipment);
  void toggleEquipment(Equipment e) => state = state.copyWith(equipment: _toggle(state.equipment, e));
  void toggleFocus(MuscleGroup g) => state = state.copyWith(focus: _toggle(state.focus, g));
  void toggleAvoid(Joint j) => state = state.copyWith(avoid: _toggle(state.avoid, j));
  void clearAvoid() => state = state.copyWith(avoid: const {});
  void setTemplate(PlanTemplate t) => state = state.copyWith(template: t);
}

final planDraftProvider = NotifierProvider<PlanDraftNotifier, PlanPreferences>(PlanDraftNotifier.new);

/// The plan the person follows. Every edit is applied at once and saved behind it.
class ActivePlanNotifier extends AsyncNotifier<TrainingPlan?> {
  PlanRepository get _repo => ref.read(planRepositoryProvider);

  @override
  Future<TrainingPlan?> build() async {
    final r = await GetActivePlan(_repo)();
    return r.match((f) => throw StateError(f.message), (p) => p);
  }

  /// Generates a plan from the setup answers and makes it the active one.
  /// Returns an error message, or null on success.
  Future<String?> createFrom(PlanPreferences prefs) async {
    final r = await GeneratePlan(ref.read(exerciseRepositoryProvider))(GeneratePlanParams(prefs, ref.read(clockProvider)()));
    return r.match<Future<String?>>((f) async => f.message, _save);
  }

  Future<String?> _save(TrainingPlan plan) async {
    final before = state.value;
    state = AsyncData(plan);
    final r = await SavePlan(_repo)(plan);
    return r.match((f) {
      state = AsyncData(before);
      return f.message;
    }, (_) => null);
  }

  Future<String?> _edit(TrainingPlan Function(TrainingPlan) change) async {
    final p = state.value;
    if (p == null) return 'No plan yet.';
    return _save(change(p));
  }

  Future<String?> rename(String name) => _edit((p) => p.copyWith(name: name.trim()));
  Future<String?> updateDay(PlanDay d) => _edit((p) => p.updateDay(d));
  Future<String?> addDay(int weekday) => _edit((p) => p.addDay(weekday));
  Future<String?> removeDay(String id) => _edit((p) => p.removeDay(id));
  Future<String?> setLength({int? weeks, double? weeklyIncreaseKg}) =>
      _edit((p) => p.copyWith(weeks: weeks, weeklyIncreaseKg: weeklyIncreaseKg));

  /// Adds catalog exercises to a day with sets that suit them.
  Future<String?> addExercises(String dayId, List<String> exerciseIds) async {
    final byId = ref.read(exerciseByIdProvider);
    final p = state.value;
    final day = p?.dayById(dayId);
    if (p == null || day == null) return 'That day no longer exists.';
    final rest = day.exercises.isEmpty ? 90 : day.exercises.last.sets.last.restSeconds;
    final added = [
      for (final id in exerciseIds)
        if (byId[id] case final e?)
          PlannedExercise.from(e, List.filled(3, e.isTimed ? PlannedSet(seconds: e.seconds, restSeconds: rest) : PlannedSet(reps: e.reps, restSeconds: rest))),
    ];
    return updateDay(day.addExercises(added));
  }

  Future<void> delete() async {
    await DeletePlan(_repo)();
    state = const AsyncData(null);
  }
}

final activePlanProvider = AsyncNotifierProvider<ActivePlanNotifier, TrainingPlan?>(ActivePlanNotifier.new);
