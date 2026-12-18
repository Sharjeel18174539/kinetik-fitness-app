import '../../../../core/utils/format.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../entities/plan_preferences.dart';
import '../entities/training_plan.dart';

/// One exercise slot in a split day: a muscle group and the kind of move wanted there.
class _Slot {
  final MuscleGroup group;

  /// Null = any kind.
  final ExerciseKind? kind;
  const _Slot(this.group, [this.kind]);
}

class _SplitDay {
  final String name;
  final String focus;
  final List<_Slot> slots;
  const _SplitDay(this.name, this.focus, this.slots);
}

const _c = ExerciseKind.compound, _i = ExerciseKind.isolation;

const _push = _SplitDay('Push', 'Chest, Shoulders, Triceps', [
  _Slot(MuscleGroup.chest, _c), _Slot(MuscleGroup.shoulders, _c), _Slot(MuscleGroup.chest, _c),
  _Slot(MuscleGroup.shoulders, _i), _Slot(MuscleGroup.arms, _i), _Slot(MuscleGroup.chest, _i),
]);
const _pull = _SplitDay('Pull', 'Back, Biceps', [
  _Slot(MuscleGroup.back, _c), _Slot(MuscleGroup.back, _c), _Slot(MuscleGroup.back, _c),
  _Slot(MuscleGroup.shoulders, _i), _Slot(MuscleGroup.arms, _i), _Slot(MuscleGroup.arms, _i),
]);
const _legs = _SplitDay('Legs', 'Quads, Hamstrings, Glutes', [
  _Slot(MuscleGroup.legs, _c), _Slot(MuscleGroup.glutes, _c), _Slot(MuscleGroup.legs, _c),
  _Slot(MuscleGroup.legs, _i), _Slot(MuscleGroup.legs, _i), _Slot(MuscleGroup.core),
]);
const _upper = _SplitDay('Upper', 'Chest, Back, Shoulders, Arms', [
  _Slot(MuscleGroup.chest, _c), _Slot(MuscleGroup.back, _c), _Slot(MuscleGroup.shoulders, _c),
  _Slot(MuscleGroup.back, _c), _Slot(MuscleGroup.arms, _i), _Slot(MuscleGroup.arms, _i),
]);
const _lower = _SplitDay('Lower', 'Legs, Glutes, Core', [
  _Slot(MuscleGroup.legs, _c), _Slot(MuscleGroup.glutes, _c), _Slot(MuscleGroup.legs, _c),
  _Slot(MuscleGroup.legs, _i), _Slot(MuscleGroup.core), _Slot(MuscleGroup.legs, _i),
]);
const _full = _SplitDay('Full body', 'Legs, Chest, Back, Core', [
  _Slot(MuscleGroup.legs, _c), _Slot(MuscleGroup.chest, _c), _Slot(MuscleGroup.back, _c),
  _Slot(MuscleGroup.shoulders, _c), _Slot(MuscleGroup.core), _Slot(MuscleGroup.arms, _i),
]);
const _mobility = _SplitDay('Mobility', 'Hips, Spine, Hamstrings', [
  _Slot(MuscleGroup.mobility), _Slot(MuscleGroup.mobility), _Slot(MuscleGroup.mobility),
  _Slot(MuscleGroup.mobility), _Slot(MuscleGroup.core), _Slot(MuscleGroup.mobility),
]);

/// Turns the setup answers into a first weekly plan, which the person then edits freely.
/// Pure: the same preferences and catalog always give the same plan.
class PlanGenerator {
  PlanGenerator._();

  static TrainingPlan generate(PlanPreferences p, List<Exercise> catalog, {required DateTime start, String Function()? id}) {
    final makeId = id ?? newId;
    final weekdays = p.weekdays.toList()..sort();
    final (name, split) = _split(p, weekdays.length);
    final usage = <String, int>{};

    final days = <PlanDay>[];
    for (final (n, weekday) in weekdays.indexed) {
      if (split.isEmpty) {
        days.add(PlanDay(id: makeId(), weekday: weekday, name: 'Workout ${n + 1}'));
        continue;
      }
      final template = split[n % split.length];
      // the second Full body day of the week is "Full body B", with other exercises
      final repeat = split.length < weekdays.length ? (n ~/ split.length) : 0;
      final dayName = repeat == 0 ? template.name : '${template.name} ${String.fromCharCode(65 + repeat)}';
      final exercises = _fill(template, p, catalog, usage);
      days.add(PlanDay(id: makeId(), weekday: weekday, name: dayName, focus: template.focus, exercises: exercises));
    }

    return TrainingPlan(
      id: makeId(),
      name: name,
      weeks: 8,
      weeklyIncreaseKg: p.goal.progressesLoad ? 2.5 : 0,
      deloadWeek: p.goal.progressesLoad ? 5 : null,
      startDate: start,
      days: days,
    );
  }

  static (String, List<_SplitDay>) _split(PlanPreferences p, int dayCount) {
    if (p.goal == PlanGoal.flexibility && p.template == PlanTemplate.smart) return ('Mobility Flow', const [_mobility]);
    switch (p.template) {
      case PlanTemplate.blank:
        return ('My Plan', const []);
      case PlanTemplate.pushPullLegs:
        return ('Push · Pull · Legs', const [_push, _pull, _legs]);
      case PlanTemplate.upperLower:
        return ('Upper · Lower', const [_upper, _lower]);
      case PlanTemplate.fullBody:
        return ('Full Body', const [_full]);
      case PlanTemplate.smart:
        final heavyGoal = p.goal == PlanGoal.buildMuscle || p.goal == PlanGoal.getStronger;
        if (dayCount >= 5 || (dayCount == 3 && heavyGoal && p.level != ExperienceLevel.beginner)) {
          return ('Push · Pull · Legs', const [_push, _pull, _legs]);
        }
        if (dayCount == 4) return ('Upper · Lower', const [_upper, _lower]);
        return ('Full Body', const [_full]);
    }
  }

  /// How many exercises fit the session length.
  static int exercisesFor(int minutes) => (minutes / 9).round().clamp(3, 8);

  static List<PlannedExercise> _fill(_SplitDay day, PlanPreferences p, List<Exercise> catalog, Map<String, int> usage) {
    final max = exercisesFor(p.sessionMinutes);
    final slots = [...day.slots];
    // "focus more on": one extra isolation move for each focus group this day already trains
    for (final g in p.focus) {
      if (slots.any((s) => s.group == g)) slots.insert(slots.length - 1, _Slot(g, _i));
    }
    // cardio finisher for fat loss and endurance
    if (p.goal == PlanGoal.loseFat || p.goal == PlanGoal.endurance) slots.add(const _Slot(MuscleGroup.cardio));

    // stretches are warm-up/cool-down moves in the catalog, but they are the main work of a mobility day
    final usable = catalog
        .where((e) => e.doableWith(p.equipment) && !e.loads(p.avoid))
        .where((e) => e.roles.contains(ExerciseRole.main) || e.group == MuscleGroup.mobility)
        .toList();
    final today = <String>{};
    final out = <PlannedExercise>[];
    for (final slot in slots) {
      if (out.length >= max) break;
      final e = _choose(slot, usable, p.level.maxExerciseLevel, today, usage, preferLoad: _hasLoad(p.equipment));
      if (e == null) continue;
      today.add(e.id);
      usage[e.id] = (usage[e.id] ?? 0) + 1;
      out.add(PlannedExercise.from(e, _sets(e, p, firstLoaded: out.every((x) => !_loaded(x, catalog)))));
    }
    return out;
  }

  static bool _loaded(PlannedExercise x, List<Exercise> catalog) =>
      catalog.where((e) => e.id == x.exerciseId).firstOrNull?.usesLoad ?? false;

  /// Has something to add weight with (a bench or a bar alone does not count).
  static bool _hasLoad(Set<Equipment> eq) =>
      eq.any((e) => const {Equipment.dumbbells, Equipment.barbell, Equipment.cable, Equipment.machine, Equipment.kettlebell}.contains(e));

  /// Tightest match first, then relaxes kind, then level, then "also works the group".
  /// With weights at hand, a loaded exercise beats a bodyweight one (no push-ups as the main lift in a gym).
  static Exercise? _choose(_Slot slot, List<Exercise> pool, int maxLevel, Set<String> today, Map<String, int> usage, {required bool preferLoad}) {
    final fresh = pool.where((e) => !today.contains(e.id)).toList();
    final tries = <bool Function(Exercise)>[
      (e) => e.group == slot.group && (slot.kind == null || e.kind == slot.kind) && e.level <= maxLevel,
      (e) => e.group == slot.group && e.level <= maxLevel,
      (e) => e.group == slot.group,
      (e) => e.works(slot.group) && e.level <= maxLevel,
    ];
    for (final t in tries) {
      final c = fresh.where(t).toList();
      if (c.isEmpty) continue;
      // least used across the week first, so "Full body B" differs from "A"; then loaded before bodyweight;
      // catalog order breaks ties (List.sort is not stable, so the index is compared explicitly)
      final order = {for (final (i, e) in pool.indexed) e.id: i};
      int loadRank(Exercise e) => preferLoad && e.usesLoad ? 0 : 1;
      c.sort((a, b) {
        final u = (usage[a.id] ?? 0).compareTo(usage[b.id] ?? 0);
        if (u != 0) return u;
        final l = loadRank(a).compareTo(loadRank(b));
        if (l != 0) return l;
        return order[a.id]!.compareTo(order[b.id]!);
      });
      return c.first;
    }
    return null;
  }

  static List<PlannedSet> _sets(Exercise e, PlanPreferences p, {required bool firstLoaded}) {
    final s = p.goal.scheme;
    final count = (s.sets - (p.level == ExperienceLevel.beginner ? 1 : 0)).clamp(2, 5);
    final compound = e.kind == ExerciseKind.compound;
    final rest = compound ? s.restSeconds : (s.restSeconds * 0.66).round();
    final work = e.isTimed
        ? PlannedSet(seconds: e.seconds, restSeconds: rest)
        : PlannedSet(reps: compound ? s.compoundReps : s.isolationReps, restSeconds: rest);
    return [
      // one lighter set before the first loaded lift of the day
      if (firstLoaded && e.usesLoad && compound && p.goal.progressesLoad) const PlannedSet(kind: SetKind.warmup, reps: 10, restSeconds: 60),
      for (var i = 0; i < count; i++) work,
    ];
  }
}
