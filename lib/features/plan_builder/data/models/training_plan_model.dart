import '../../../exercises/domain/entities/exercise.dart';
import '../../domain/entities/training_plan.dart';

/// JSON for plans. Version 1; a plan saved by a newer app version that this one cannot read is skipped.
class TrainingPlanModel {
  TrainingPlanModel._();

  static const version = 1;

  static Map<String, dynamic> toJson(TrainingPlan p) => {
        'v': version,
        'id': p.id,
        'name': p.name,
        'weeks': p.weeks,
        'weeklyIncreaseKg': p.weeklyIncreaseKg,
        'deloadWeek': p.deloadWeek,
        'startDate': p.startDate.toIso8601String(),
        'days': p.days.map(_dayToJson).toList(),
      };

  static TrainingPlan fromJson(Map<String, dynamic> j) => TrainingPlan(
        id: j['id'] as String,
        name: j['name'] as String? ?? 'My Plan',
        weeks: (j['weeks'] as num?)?.toInt() ?? 8,
        weeklyIncreaseKg: (j['weeklyIncreaseKg'] as num?)?.toDouble() ?? 0,
        deloadWeek: (j['deloadWeek'] as num?)?.toInt(),
        startDate: DateTime.tryParse(j['startDate'] as String? ?? '') ?? DateTime.now(),
        days: [for (final d in j['days'] as List? ?? const []) _dayFromJson(d as Map<String, dynamic>)]
          ..sort((a, b) => a.weekday.compareTo(b.weekday)),
      );

  static Map<String, dynamic> _dayToJson(PlanDay d) => {
        'id': d.id,
        'weekday': d.weekday,
        'name': d.name,
        'focus': d.focus,
        'exercises': d.exercises.map(_exToJson).toList(),
      };

  static PlanDay _dayFromJson(Map<String, dynamic> j) => PlanDay(
        id: j['id'] as String,
        weekday: ((j['weekday'] as num?)?.toInt() ?? 1).clamp(1, 7),
        name: j['name'] as String? ?? 'Workout',
        focus: j['focus'] as String? ?? '',
        exercises: [for (final e in j['exercises'] as List? ?? const []) _exFromJson(e as Map<String, dynamic>)],
      );

  static Map<String, dynamic> _exToJson(PlannedExercise e) => {
        'id': e.id,
        'exerciseId': e.exerciseId,
        'name': e.name,
        'group': e.group.name,
        'superset': e.supersetWithNext,
        'note': e.note,
        'sets': e.sets.map(_setToJson).toList(),
      };

  static PlannedExercise _exFromJson(Map<String, dynamic> j) => PlannedExercise(
        id: j['id'] as String,
        exerciseId: j['exerciseId'] as String,
        name: j['name'] as String? ?? '',
        group: MuscleGroup.values.where((g) => g.name == j['group']).firstOrNull ?? MuscleGroup.fullBody,
        supersetWithNext: j['superset'] == true,
        note: j['note'] as String? ?? '',
        sets: [for (final s in j['sets'] as List? ?? const []) _setFromJson(s as Map<String, dynamic>)],
      );

  static Map<String, dynamic> _setToJson(PlannedSet s) => {
        'kind': s.kind.name,
        'kg': s.weightKg,
        'reps': s.reps,
        'sec': s.seconds,
        'rest': s.restSeconds,
      };

  static PlannedSet _setFromJson(Map<String, dynamic> j) => PlannedSet(
        kind: SetKind.values.where((k) => k.name == j['kind']).firstOrNull ?? SetKind.normal,
        weightKg: (j['kg'] as num?)?.toDouble(),
        reps: (j['reps'] as num?)?.toInt(),
        seconds: (j['sec'] as num?)?.toInt(),
        restSeconds: (j['rest'] as num?)?.toInt() ?? 90,
      );
}
