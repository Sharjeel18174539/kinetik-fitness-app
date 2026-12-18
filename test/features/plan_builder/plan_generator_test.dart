import 'package:flutter_test/flutter_test.dart';
import 'package:kinetik/core/errors/failures.dart';
import 'package:kinetik/features/exercises/data/repositories/exercise_repository_impl.dart';
import 'package:kinetik/features/exercises/domain/entities/exercise.dart';
import 'package:kinetik/features/plan_builder/data/models/training_plan_model.dart';
import 'package:kinetik/features/plan_builder/domain/engine/plan_generator.dart';
import 'package:kinetik/features/plan_builder/domain/entities/plan_preferences.dart';
import 'package:kinetik/features/plan_builder/domain/entities/training_plan.dart';
import 'package:kinetik/features/plan_builder/domain/usecases/plan_usecases.dart';

import '../../helpers/catalog.dart';

void main() {
  late List<Exercise> catalog;
  late Map<String, Exercise> byId;
  setUpAll(() async {
    catalog = await loadCatalog();
    byId = {for (final e in catalog) e.id: e};
  });

  var n = 0;
  String ids() => 'id${n++}';
  final start = DateTime(2026, 11, 23); // a Monday

  TrainingPlan gen(PlanPreferences p) => PlanGenerator.generate(p, catalog, start: start, id: ids);

  test('one plan day per chosen weekday, in weekday order', () {
    final p = gen(const PlanPreferences(weekdays: {5, 1, 3}));
    expect(p.days.map((d) => d.weekday), [1, 3, 5]);
    expect(p.dayOn(2), isNull);
  });

  test('smart split: 3 days intermediate muscle = PPL, 4 = upper/lower, 2 = full body', () {
    expect(gen(const PlanPreferences(weekdays: {1, 3, 5})).name, 'Push · Pull · Legs');
    expect(gen(const PlanPreferences(weekdays: {1, 2, 4, 5})).name, 'Upper · Lower');
    expect(gen(const PlanPreferences(weekdays: {2, 5})).name, 'Full Body');
    expect(gen(const PlanPreferences(weekdays: {1, 3, 5}, level: ExperienceLevel.beginner)).name, 'Full Body');
  });

  test('repeated full body days get different names and different exercises', () {
    final p = gen(const PlanPreferences(weekdays: {1, 3, 5}, template: PlanTemplate.fullBody));
    expect(p.days.map((d) => d.name), ['Full body', 'Full body B', 'Full body C']);
    final a = p.days[0].exercises.map((e) => e.exerciseId).toSet();
    final b = p.days[1].exercises.map((e) => e.exerciseId).toSet();
    expect(a.difference(b), isNotEmpty);
  });

  test('only uses the equipment chosen and avoids painful joints', () {
    const prefs = PlanPreferences(
      weekdays: {1, 3, 5},
      place: TrainingPlace.home,
      equipment: {Equipment.dumbbells},
      avoid: {Joint.knees, Joint.lowerBack},
    );
    for (final d in gen(prefs).days) {
      expect(d.exercises, isNotEmpty, reason: d.name);
      for (final x in d.exercises) {
        final e = byId[x.exerciseId]!;
        expect(e.doableWith({Equipment.dumbbells}), isTrue, reason: e.id);
        expect(e.loads({Joint.knees, Joint.lowerBack}), isFalse, reason: e.id);
      }
    }
  });

  test('with weights at hand the main lifts are loaded, not bodyweight', () {
    for (final d in gen(const PlanPreferences(goal: PlanGoal.getStronger)).days) {
      expect(byId[d.exercises.first.exerciseId]!.usesLoad, isTrue, reason: '${d.name}: ${d.exercises.first.name}');
    }
  });

  test('session length caps the exercises per day; no exercise twice in a day', () {
    final short = gen(const PlanPreferences(sessionMinutes: 30));
    for (final d in short.days) {
      expect(d.exercises.length, lessThanOrEqualTo(PlanGenerator.exercisesFor(30)));
      expect(d.exercises.map((e) => e.exerciseId).toSet().length, d.exercises.length);
    }
  });

  test('goal decides reps and rest; strength gets a warm-up set and progression', () {
    final strength = gen(const PlanPreferences(goal: PlanGoal.getStronger));
    final first = strength.days.first.exercises.first;
    expect(first.sets.first.kind, SetKind.warmup);
    expect(first.sets.last.reps, 5);
    expect(strength.weeklyIncreaseKg, 2.5);
    expect(strength.deloadWeek, 5);
    final fit = gen(const PlanPreferences(goal: PlanGoal.stayFit));
    expect(fit.weeklyIncreaseKg, 0);
    expect(fit.days.first.exercises.first.sets.every((s) => s.kind == SetKind.normal), isTrue);
  });

  test('blank template gives empty days to fill', () {
    final p = gen(const PlanPreferences(template: PlanTemplate.blank, weekdays: {2, 4}));
    expect(p.name, 'My Plan');
    expect(p.days.every((d) => d.exercises.isEmpty), isTrue);
  });

  test('GeneratePlan refuses a plan with no days', () async {
    final r = await GeneratePlan(ExerciseRepositoryImpl(catalogDatasource()))(GeneratePlanParams(const PlanPreferences(weekdays: {}), start));
    r.match((f) => expect(f, isA<ValidationFailure>()), (_) => fail('expected a failure'));
  });

  group('editing', () {
    late PlanDay day;
    setUp(() => day = gen(const PlanPreferences()).days.first);

    test('superset alternates the two exercises and rests after the pair', () {
      final linked = day.toggleSuperset(0);
      final steps = linked.toSession('P').steps;
      final a = linked.exercises[0].exerciseId, b = linked.exercises[1].exerciseId;
      final firstFour = steps.take(4).map((s) => s.exerciseId).toList();
      // a warm-up set may lead: then a(warm-up), b(set 1), rest, a(set 1)...
      expect(firstFour.where((x) => x != null).toSet(), {a, b});
      expect(steps[1].isWork, isTrue, reason: 'no rest between the pair');
    });

    test('add, remove and reorder', () {
      final e = day.exercises.first;
      final more = day.updateExercise(e.addSet());
      expect(more.exercises.first.sets.length, e.sets.length + 1);
      final fewer = more.updateExercise(more.exercises.first.removeSet(0));
      expect(fewer.exercises.first.sets.length, e.sets.length);
      final moved = day.moveExercise(0, 2);
      expect(moved.exercises[2].id, e.id);
      expect(day.removeExercise(e.id).exercises.length, day.exercises.length - 1);
    });

    test('a removed last exercise does not leave a dangling superset', () {
      final linked = day.toggleSuperset(day.exercises.length - 2);
      final cut = linked.removeExercise(linked.exercises.last.id);
      expect(cut.exercises.last.supersetWithNext, isFalse);
    });

    test('rest weekdays can become training days and back', () {
      final plan = gen(const PlanPreferences(weekdays: {1}));
      final more = plan.addDay(6);
      expect(more.dayOn(6), isNotNull);
      expect(more.removeDay(more.dayOn(6)!.id).dayOn(6), isNull);
    });
  });

  test('week of the plan, kept within its length', () {
    final p = gen(const PlanPreferences());
    expect(p.weekOf(start), 1);
    expect(p.weekOf(DateTime(2026, 12, 1)), 2);
    expect(p.weekOf(DateTime(2027, 6, 1)), p.weeks);
  });

  test('JSON round trip keeps everything', () {
    final p = gen(const PlanPreferences(goal: PlanGoal.getStronger)).updateDay(gen(const PlanPreferences()).days.first.toggleSuperset(0));
    final back = TrainingPlanModel.fromJson(TrainingPlanModel.toJson(p));
    expect(back, p);
  });
}
