import 'dart:math';

import '../../../exercises/domain/entities/exercise.dart';
import '../../../history/domain/entities/workout_log.dart';
import '../entities/quick_workout.dart';

/// Builds a ready-to-run workout from "how much time" and "which body part".
/// Pure and seeded, so the same request always gives the same workout.
class QuickWorkoutGenerator {
  QuickWorkoutGenerator._();

  static const _titles = {
    MuscleGroup.core: 'Core Crusher',
    MuscleGroup.arms: 'Arm Pump',
    MuscleGroup.legs: 'Leg Day Express',
    MuscleGroup.chest: 'Chest Builder',
    MuscleGroup.back: 'Back & Posture',
    MuscleGroup.shoulders: 'Shoulder Shaper',
    MuscleGroup.glutes: 'Glute Burner',
    MuscleGroup.cardio: 'Cardio Sweat',
    MuscleGroup.mobility: 'Stretch & Unwind',
  };

  static const _fullBodyTitles = {5: 'Wake-Up Blast', 10: 'Quick Full Body', 20: 'Full Body Burn', 30: 'Strength Circuit', 45: 'Total Body Sweat'};

  /// Group order a full-body circuit cycles through, so it never stacks two leg moves.
  static const _fullBodyCycle = [MuscleGroup.legs, MuscleGroup.chest, MuscleGroup.core, MuscleGroup.back, MuscleGroup.cardio, MuscleGroup.glutes, MuscleGroup.shoulders, MuscleGroup.arms];

  static String titleFor(QuickRequest r) =>
      r.focus == MuscleGroup.fullBody ? (_fullBodyTitles[r.minutes] ?? 'Full Body ${r.minutes}') : _titles[r.focus] ?? '${r.focus.label} workout';

  static int moveCountFor(int minutes) => (minutes / 4).round().clamp(4, 8);

  static QuickWorkout generate(QuickRequest r, List<Exercise> catalog) {
    final rng = Random(r.seed * 31 + r.minutes * 7 + r.focus.index);
    final maxLevel = switch (r.lastFeel) { Feel.tooHard => 1, Feel.tooEasy => 3, _ => 2 };
    bool ok(Exercise e) => e.doableWith(r.equipment) && e.level <= maxLevel && (!r.quietOnly || e.quiet);

    final stretchOnly = r.focus == MuscleGroup.mobility;
    final total = r.minutes * 60;
    final blocks = <WorkoutBlock>[];

    // warm-up and cool-down (a stretching session is all stretching, so it has neither)
    var reserved = 0;
    if (!stretchOnly) {
      final warmCount = r.minutes >= 10 ? 2 : 1;
      final warm = _pick(catalog.where((e) => e.roles.contains(ExerciseRole.warmup) && ok(e)).toList(), warmCount, rng)
          .map((e) => QuickMove(exercise: e, seconds: r.minutes >= 10 ? 45 : 30))
          .toList();
      if (warm.isNotEmpty) blocks.add(WorkoutBlock(kind: BlockKind.warmup, moves: warm));
      reserved += warm.fold(0, (a, m) => a + m.workSeconds);
    }
    WorkoutBlock? cool;
    if (!stretchOnly && r.minutes >= 10) {
      final pool = catalog.where((e) => e.roles.contains(ExerciseRole.cooldown) && ok(e)).toList();
      final long = pool.where((e) => e.seconds >= 120).toList();
      final e = r.minutes >= 20 && long.isNotEmpty ? long.first : _pick(pool, 1, rng).firstOrNull;
      if (e != null) {
        cool = WorkoutBlock(kind: BlockKind.cooldown, moves: [QuickMove(exercise: e, seconds: r.minutes >= 20 ? e.seconds : 45)]);
        reserved += cool.moves.first.workSeconds;
      }
    }

    // the circuit
    final mainPool = catalog.where((e) {
      if (!ok(e)) return false;
      if (stretchOnly) return e.kind == ExerciseKind.stretch;
      if (!e.roles.contains(ExerciseRole.main) || e.group == MuscleGroup.mobility) return false;
      return r.focus == MuscleGroup.fullBody || e.works(r.focus);
    }).toList();
    final count = moveCountFor(r.minutes);
    final picked = r.focus == MuscleGroup.fullBody ? _pickSpread(mainPool, count, rng) : _pickFocused(mainPool, r.focus, count, rng);
    final moves = picked.map((e) => _dose(e, r.lastFeel)).toList();
    if (moves.isNotEmpty) {
      final rest = stretchOnly ? 0 : r.restSeconds;
      final roundSeconds = moves.fold(0, (a, m) => a + m.workSeconds + rest);
      final rounds = ((total - reserved) / roundSeconds).floor().clamp(1, 5);
      blocks.add(WorkoutBlock(kind: BlockKind.main, rounds: rounds, moves: moves));
    }
    if (cool != null) blocks.add(cool);

    final intensity = switch (r.lastFeel) { Feel.tooHard => 1, Feel.tooEasy => 3, _ => stretchOnly ? 1 : 2 };
    return QuickWorkout(title: titleFor(r), request: r, blocks: blocks, intensity: intensity);
  }

  /// Another exercise for the same slot: same main muscle when possible, never one already in the workout.
  static QuickMove? swap(QuickWorkout w, int block, int move, List<Exercise> catalog, int seed) {
    final current = w.blocks[block].moves[move].exercise;
    final used = w.exerciseIds;
    final r = w.request;
    final candidates = catalog
        .where((e) => !used.contains(e.id) && e.doableWith(r.equipment) && (!r.quietOnly || e.quiet) && e.roles.any(current.roles.contains))
        .toList();
    final same = candidates.where((e) => e.group == current.group).toList();
    final pool = same.isNotEmpty ? same : candidates.where((e) => e.works(current.group)).toList();
    if (pool.isEmpty) return null;
    final e = pool[Random(seed).nextInt(pool.length)];
    final kept = w.blocks[block].moves[move];
    return w.blocks[block].kind == BlockKind.main
        ? _dose(e, r.lastFeel)
        : QuickMove(exercise: e, seconds: kept.seconds ?? e.seconds);
  }

  static QuickMove _dose(Exercise e, Feel? feel) {
    final d = switch (feel) { Feel.tooEasy => 1, Feel.tooHard => -1, _ => 0 };
    return e.isTimed
        ? QuickMove(exercise: e, seconds: (e.seconds + d * 10).clamp(20, 120))
        : QuickMove(exercise: e, reps: (e.reps + d * 3).clamp(5, 30));
  }

  static List<Exercise> _pick(List<Exercise> pool, int n, Random rng) => ([...pool]..shuffle(rng)).take(n).toList();

  static List<Exercise> _pickSpread(List<Exercise> pool, int n, Random rng) {
    final byGroup = <MuscleGroup, List<Exercise>>{};
    for (final e in [...pool]..shuffle(rng)) {
      byGroup.putIfAbsent(e.group, () => []).add(e);
    }
    final out = <Exercise>[];
    var guard = 0;
    while (out.length < n && guard++ < n * _fullBodyCycle.length) {
      for (final g in _fullBodyCycle) {
        if (out.length >= n) break;
        final list = byGroup[g];
        if (list != null && list.isNotEmpty) out.add(list.removeAt(0));
      }
      if (byGroup.values.every((l) => l.isEmpty)) break;
    }
    return out;
  }

  /// Moves whose main muscle is the focus first, then ones that also work it.
  static List<Exercise> _pickFocused(List<Exercise> pool, MuscleGroup focus, int n, Random rng) {
    final shuffled = [...pool]..shuffle(rng);
    final primary = shuffled.where((e) => e.group == focus);
    final secondary = shuffled.where((e) => e.group != focus);
    return [...primary, ...secondary].take(n).toList();
  }
}
