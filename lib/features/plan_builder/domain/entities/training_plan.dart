import 'package:equatable/equatable.dart';

import '../../../../core/utils/clock_provider.dart';
import '../../../../core/utils/format.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../workout_session/domain/entities/session_plan.dart';

enum SetKind {
  warmup('W'),
  normal(''),
  drop('D');

  final String tag;
  const SetKind(this.tag);

  SetKind get next => SetKind.values[(index + 1) % SetKind.values.length];
}

class PlannedSet extends Equatable {
  final SetKind kind;

  /// Null for bodyweight or "not set yet".
  final double? weightKg;
  final int? reps;

  /// For holds and timed moves instead of reps.
  final int? seconds;
  final int restSeconds;

  const PlannedSet({this.kind = SetKind.normal, this.weightKg, this.reps, this.seconds, this.restSeconds = 90});

  bool get isTimed => seconds != null;
  int get workSeconds => seconds ?? (reps ?? 10) * 3;

  PlannedSet copyWith({SetKind? kind, double? Function()? weightKg, int? reps, int? seconds, int? restSeconds}) => PlannedSet(
        kind: kind ?? this.kind,
        weightKg: weightKg != null ? weightKg() : this.weightKg,
        reps: reps ?? this.reps,
        seconds: seconds ?? this.seconds,
        restSeconds: restSeconds ?? this.restSeconds,
      );

  @override
  List<Object?> get props => [kind, weightKg, reps, seconds, restSeconds];
}

class PlannedExercise extends Equatable {
  /// This entry's own id (the same exercise can appear twice in a day).
  final String id;
  final String exerciseId;
  final String name;
  final MuscleGroup group;
  final List<PlannedSet> sets;

  /// Done back to back with the next exercise, resting only after both.
  final bool supersetWithNext;
  final String note;

  const PlannedExercise({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.group,
    required this.sets,
    this.supersetWithNext = false,
    this.note = '',
  });

  factory PlannedExercise.from(Exercise e, List<PlannedSet> sets) =>
      PlannedExercise(id: newId(), exerciseId: e.id, name: e.name, group: e.group, sets: sets);

  int get workingSets => sets.where((s) => s.kind != SetKind.warmup).length;

  /// "4 × 8 · 60 kg", "3 × 40s"
  String get summary {
    final working = sets.where((s) => s.kind != SetKind.warmup).toList();
    if (working.isEmpty) return '${sets.length} sets';
    final top = working.first;
    final amount = top.isTimed ? '${top.seconds}s' : '${top.reps}';
    final weight = top.weightKg == null || top.weightKg == 0 ? '' : ' · ${fmtKg(top.weightKg!)} kg';
    return '${working.length} × $amount$weight';
  }

  /// Total kg moved across the working sets.
  double get volume => sets.where((s) => s.kind != SetKind.warmup).fold(0, (a, s) => a + (s.weightKg ?? 0) * (s.reps ?? 0));

  int get seconds => sets.fold(0, (a, s) => a + s.workSeconds + s.restSeconds);

  PlannedExercise copyWith({List<PlannedSet>? sets, bool? supersetWithNext, String? note}) => PlannedExercise(
        id: id,
        exerciseId: exerciseId,
        name: name,
        group: group,
        sets: sets ?? this.sets,
        supersetWithNext: supersetWithNext ?? this.supersetWithNext,
        note: note ?? this.note,
      );

  PlannedExercise updateSet(int i, PlannedSet s) => copyWith(sets: [...sets]..[i] = s);

  /// Adds a set like the last one.
  PlannedExercise addSet() => copyWith(sets: [...sets, sets.isEmpty ? const PlannedSet(reps: 10) : sets.last.copyWith(kind: SetKind.normal)]);

  PlannedExercise removeSet(int i) => sets.length <= 1 ? this : copyWith(sets: [...sets]..removeAt(i));

  @override
  List<Object?> get props => [id, exerciseId, sets, supersetWithNext, note];
}

class PlanDay extends Equatable {
  final String id;

  /// ISO weekday, 1 = Monday.
  final int weekday;
  final String name;

  /// "Chest, Shoulders, Triceps"
  final String focus;
  final List<PlannedExercise> exercises;

  const PlanDay({required this.id, required this.weekday, required this.name, this.focus = '', this.exercises = const []});

  int get setCount => exercises.fold(0, (a, e) => a + e.sets.length);
  int get estimatedMinutes => (exercises.fold(0, (a, e) => a + e.seconds) / 60).round();
  double get volume => exercises.fold(0, (a, e) => a + e.volume);

  /// "6 exercises · 18 sets · ~55 min"
  String get summary => exercises.isEmpty
      ? 'No exercises yet'
      : '${exercises.length} exercise${exercises.length == 1 ? '' : 's'} · $setCount sets · ~$estimatedMinutes min';

  PlanDay copyWith({int? weekday, String? name, String? focus, List<PlannedExercise>? exercises}) => PlanDay(
        id: id,
        weekday: weekday ?? this.weekday,
        name: name ?? this.name,
        focus: focus ?? this.focus,
        exercises: exercises ?? this.exercises,
      );

  PlanDay updateExercise(PlannedExercise e) => copyWith(exercises: [for (final x in exercises) x.id == e.id ? e : x]);

  PlanDay addExercises(List<PlannedExercise> list) => copyWith(exercises: [...exercises, ...list]);

  PlanDay removeExercise(String id) {
    final list = [...exercises];
    final i = list.indexWhere((e) => e.id == id);
    if (i < 0) return this;
    list.removeAt(i);
    // the one before can no longer superset into a removed or missing next exercise
    if (i > 0 && (i >= list.length) && list[i - 1].supersetWithNext) list[i - 1] = list[i - 1].copyWith(supersetWithNext: false);
    return copyWith(exercises: list);
  }

  /// Moves the exercise at [oldIndex] so it ends up at [newIndex].
  PlanDay moveExercise(int oldIndex, int newIndex) {
    final list = [...exercises];
    final item = list.removeAt(oldIndex);
    list.insert(newIndex.clamp(0, list.length), item);
    if (list.isNotEmpty && list.last.supersetWithNext) list[list.length - 1] = list.last.copyWith(supersetWithNext: false);
    return copyWith(exercises: list);
  }

  /// Links exercise [i] with the next one (or unlinks it).
  PlanDay toggleSuperset(int i) {
    if (i < 0 || i >= exercises.length - 1) return this;
    final list = [...exercises];
    list[i] = list[i].copyWith(supersetWithNext: !list[i].supersetWithNext);
    return copyWith(exercises: list);
  }

  /// The exercises in superset groups: [[A], [B, C], [D]].
  List<List<PlannedExercise>> get groups {
    final out = <List<PlannedExercise>>[];
    var current = <PlannedExercise>[];
    for (final e in exercises) {
      current.add(e);
      if (!e.supersetWithNext) {
        out.add(current);
        current = [];
      }
    }
    if (current.isNotEmpty) out.add(current);
    return out;
  }

  /// The player's steps. A superset alternates its exercises set by set, resting after each pass.
  SessionPlan toSession(String planName) {
    final steps = <SessionStep>[];
    for (final group in groups) {
      final rounds = group.fold(0, (a, e) => e.sets.length > a ? e.sets.length : a);
      for (var i = 0; i < rounds; i++) {
        PlannedSet? last;
        for (final e in group) {
          if (i >= e.sets.length) continue;
          final s = e.sets[i];
          last = s;
          final weight = s.weightKg == null || s.weightKg == 0 ? '' : ' · ${fmtKg(s.weightKg!)} kg';
          final kind = s.kind == SetKind.warmup ? 'Warm-up set' : 'Set ${i + 1} of ${e.sets.length}';
          steps.add(SessionStep(
            kind: StepKind.work,
            exerciseId: e.exerciseId,
            name: e.name,
            seconds: s.seconds,
            reps: s.reps,
            detail: '${s.isTimed ? '${s.seconds}s' : '${s.reps} reps'} · $kind$weight',
            block: group.length > 1 ? 'Superset' : e.name,
            cue: e.note,
          ));
        }
        if (last != null) steps.add(SessionStep.rest(seconds: last.restSeconds, block: 'Rest'));
      }
    }
    return SessionPlan(title: '$planName · $name', source: SessionSource.plan, planDayId: id, steps: SessionPlan.tidy(steps));
  }

  @override
  List<Object?> get props => [id, weekday, name, focus, exercises];
}

class TrainingPlan extends Equatable {
  final String id;
  final String name;
  final int weeks;

  /// Suggested load added each week, kg (0 = none).
  final double weeklyIncreaseKg;

  /// An easier week, 1-based; null for none.
  final int? deloadWeek;
  final DateTime startDate;

  /// Training days only, in weekday order. Every other weekday is a rest day.
  final List<PlanDay> days;

  const TrainingPlan({
    required this.id,
    required this.name,
    this.weeks = 8,
    this.weeklyIncreaseKg = 0,
    this.deloadWeek,
    required this.startDate,
    required this.days,
  });

  PlanDay? dayOn(int weekday) => days.where((d) => d.weekday == weekday).firstOrNull;
  PlanDay? dayById(String id) => days.where((d) => d.id == id).firstOrNull;

  /// 1-based week of the plan [today] is in, kept within the plan's length.
  int weekOf(DateTime today) {
    final diff = dateOnly(today).difference(dateOnly(startDate)).inDays;
    return (diff ~/ 7 + 1).clamp(1, weeks);
  }

  double progressOn(DateTime today) => weekOf(today) / weeks;

  TrainingPlan copyWith({String? name, int? weeks, double? weeklyIncreaseKg, int? Function()? deloadWeek, List<PlanDay>? days}) {
    final list = [...(days ?? this.days)]..sort((a, b) => a.weekday.compareTo(b.weekday));
    return TrainingPlan(
      id: id,
      name: name ?? this.name,
      weeks: weeks ?? this.weeks,
      weeklyIncreaseKg: weeklyIncreaseKg ?? this.weeklyIncreaseKg,
      deloadWeek: deloadWeek != null ? deloadWeek() : this.deloadWeek,
      startDate: startDate,
      days: list,
    );
  }

  TrainingPlan updateDay(PlanDay d) => copyWith(days: [for (final x in days) x.id == d.id ? d : x]);

  /// Adds an empty workout on a rest weekday.
  TrainingPlan addDay(int weekday) {
    if (dayOn(weekday) != null) return this;
    return copyWith(days: [...days, PlanDay(id: newId(), weekday: weekday, name: 'Workout ${days.length + 1}')]);
  }

  TrainingPlan removeDay(String id) => copyWith(days: days.where((d) => d.id != id).toList());

  @override
  List<Object?> get props => [id, name, weeks, weeklyIncreaseKg, deloadWeek, startDate, days];
}
