import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:kinetik/core/errors/failures.dart';
import 'package:kinetik/features/exercises/domain/entities/exercise.dart';
import 'package:kinetik/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:kinetik/features/history/domain/entities/workout_log.dart';
import 'package:kinetik/features/quick_workout/domain/engine/quick_workout_generator.dart';
import 'package:kinetik/features/quick_workout/domain/entities/quick_workout.dart';
import 'package:kinetik/features/quick_workout/domain/usecases/generate_quick_workout.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/catalog.dart';

class _MockExercises extends Mock implements ExerciseRepository {}

void main() {
  late List<Exercise> catalog;
  setUpAll(() async => catalog = await loadCatalog());

  List<Exercise> all(QuickWorkout w) => [for (final b in w.blocks) for (final m in b.moves) m.exercise];

  test('same request, same workout; shuffle changes it', () {
    const r = QuickRequest(minutes: 20);
    final a = QuickWorkoutGenerator.generate(r, catalog);
    expect(QuickWorkoutGenerator.generate(r, catalog), a);
    expect(QuickWorkoutGenerator.generate(r.copyWith(seed: 5), catalog).exerciseIds, isNot(a.exerciseIds));
  });

  for (final minutes in [5, 10, 20, 30, 45]) {
    test('$minutes min: roughly the time asked for, with warm-up and circuit', () {
      final w = QuickWorkoutGenerator.generate(QuickRequest(minutes: minutes), catalog);
      final actual = w.estimatedSeconds / 60;
      expect(actual, inInclusiveRange(minutes * 0.6, minutes * 1.3), reason: 'got $actual min');
      expect(w.blocks.map((b) => b.kind), contains(BlockKind.main));
      expect(w.blocks.first.kind, BlockKind.warmup);
      expect(w.title, isNotEmpty);
    });
  }

  test('no equipment selected means bodyweight only', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 30), catalog);
    expect(all(w).every((e) => e.isBodyweight), isTrue);
  });

  test('quiet mode never jumps', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 45, quietOnly: true), catalog);
    expect(all(w).every((e) => e.quiet), isTrue);
  });

  test('a focused workout trains the focus', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(focus: MuscleGroup.core), catalog);
    final main = w.blocks.firstWhere((b) => b.kind == BlockKind.main);
    expect(main.moves.every((m) => m.exercise.works(MuscleGroup.core)), isTrue);
    expect(w.title, 'Core Crusher');
  });

  test('a stretch session is all stretching', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(focus: MuscleGroup.mobility, minutes: 10), catalog);
    expect(w.blocks.single.kind, BlockKind.main);
    expect(all(w).every((e) => e.kind == ExerciseKind.stretch), isTrue);
  });

  test('"too hard" last time gives easier moves and fewer reps', () {
    final normal = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 30), catalog);
    final easier = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 30, lastFeel: Feel.tooHard), catalog);
    expect(all(easier).every((e) => e.level == 1), isTrue);
    expect(easier.intensity, lessThan(normal.intensity));
  });

  test('full body spreads across groups (no two of the same group in a row)', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 30), catalog);
    final main = w.blocks.firstWhere((b) => b.kind == BlockKind.main).moves.map((m) => m.exercise.group).toList();
    for (var i = 1; i < main.length; i++) {
      expect(main[i], isNot(main[i - 1]));
    }
  });

  test('swap brings a new exercise for the same muscle', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 20, focus: MuscleGroup.legs), catalog);
    final bi = w.blocks.indexWhere((b) => b.kind == BlockKind.main);
    final before = w.blocks[bi].moves.first.exercise;
    final next = QuickWorkoutGenerator.swap(w, bi, 0, catalog, 1)!;
    expect(w.exerciseIds.contains(next.exercise.id), isFalse);
    expect(next.exercise.works(before.group), isTrue);
  });

  test('the session alternates work and rest and starts with the warm-up', () {
    final w = QuickWorkoutGenerator.generate(const QuickRequest(minutes: 20), catalog);
    final s = w.toSession();
    expect(s.steps.first.block, 'Warm-up');
    expect(s.steps.last.isWork, isTrue);
    expect(s.workCount, w.moveCount);
  });

  test('use case passes a catalog failure through', () async {
    final repo = _MockExercises();
    when(repo.getAll).thenAnswer((_) async => const Left(CacheFailure('broken')));
    final r = await GenerateQuickWorkout(repo)(const QuickRequest());
    expect(r, const Left<Failure, QuickWorkout>(CacheFailure('broken')));
  });
}
