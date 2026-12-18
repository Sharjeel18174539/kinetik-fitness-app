import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../history/domain/entities/workout_log.dart';
import '../../../workout_session/domain/entities/session_plan.dart';

/// What the person asked for on the quick home screen.
class QuickRequest extends Equatable {
  final int minutes;

  /// [MuscleGroup.fullBody] for a balanced workout.
  final MuscleGroup focus;
  final int restSeconds;

  /// What they have at hand; bodyweight is always possible.
  final Set<Equipment> equipment;
  final bool quietOnly;

  /// How the last quick workout felt; the next one is made easier or harder.
  final Feel? lastFeel;

  /// Changes the exercise pick ("shuffle").
  final int seed;

  const QuickRequest({
    this.minutes = AppConstants.defaultQuickMinutes,
    this.focus = MuscleGroup.fullBody,
    this.restSeconds = AppConstants.defaultQuickRest,
    this.equipment = const {},
    this.quietOnly = false,
    this.lastFeel,
    this.seed = 0,
  });

  QuickRequest copyWith({int? minutes, MuscleGroup? focus, int? restSeconds, Set<Equipment>? equipment, bool? quietOnly, Feel? Function()? lastFeel, int? seed}) =>
      QuickRequest(
        minutes: minutes ?? this.minutes,
        focus: focus ?? this.focus,
        restSeconds: restSeconds ?? this.restSeconds,
        equipment: equipment ?? this.equipment,
        quietOnly: quietOnly ?? this.quietOnly,
        lastFeel: lastFeel != null ? lastFeel() : this.lastFeel,
        seed: seed ?? this.seed,
      );

  @override
  List<Object?> get props => [minutes, focus, restSeconds, equipment, quietOnly, lastFeel, seed];
}

class QuickMove extends Equatable {
  final Exercise exercise;
  final int? reps;
  final int? seconds;

  const QuickMove({required this.exercise, this.reps, this.seconds});

  int get workSeconds => seconds ?? (reps ?? 10) * 3;

  /// "15 reps · legs, glutes" / "40 sec · core"
  String get label {
    final amount = seconds != null ? '$seconds sec' : '$reps reps';
    final muscles = [exercise.group, ...exercise.also.take(1)].map((g) => g.label.toLowerCase()).join(', ');
    return '$amount · $muscles';
  }

  @override
  List<Object?> get props => [exercise, reps, seconds];
}

enum BlockKind {
  warmup('Warm-up'),
  main('Main circuit'),
  cooldown('Cool-down');

  final String label;
  const BlockKind(this.label);
}

class WorkoutBlock extends Equatable {
  final BlockKind kind;
  final int rounds;
  final List<QuickMove> moves;

  const WorkoutBlock({required this.kind, this.rounds = 1, required this.moves});

  WorkoutBlock withMoves(List<QuickMove> m) => WorkoutBlock(kind: kind, rounds: rounds, moves: m);

  /// "MAIN CIRCUIT × 2"
  String get title => rounds > 1 ? '${kind.label} × $rounds' : kind.label;

  @override
  List<Object?> get props => [kind, rounds, moves];
}

class QuickWorkout extends Equatable {
  final String title;
  final QuickRequest request;
  final List<WorkoutBlock> blocks;

  /// 1 easy .. 3 hard.
  final int intensity;

  const QuickWorkout({required this.title, required this.request, required this.blocks, required this.intensity});

  int get moveCount => blocks.fold(0, (a, b) => a + b.moves.length * b.rounds);
  Set<String> get exerciseIds => {for (final b in blocks) for (final m in b.moves) m.exercise.id};
  bool get needsEquipment => blocks.any((b) => b.moves.any((m) => !m.exercise.isBodyweight));
  bool get isQuiet => blocks.every((b) => b.moves.every((m) => m.exercise.quiet));

  int get estimatedSeconds => toSession().estimatedSeconds;

  int get estimatedKcal {
    final perMinute = request.focus == MuscleGroup.mobility ? 3 : AppConstants.kcalPerMinute;
    return (estimatedSeconds / 60 * perMinute).round();
  }

  /// The player's steps: warm-up straight through, the circuit with rests, then the cool-down.
  SessionPlan toSession() {
    final steps = <SessionStep>[];
    for (final b in blocks) {
      for (var r = 1; r <= b.rounds; r++) {
        final label = b.kind == BlockKind.main && b.rounds > 1 ? 'Round $r of ${b.rounds}' : b.kind.label;
        for (final m in b.moves) {
          steps.add(SessionStep(
            kind: StepKind.work,
            exerciseId: m.exercise.id,
            name: m.exercise.name,
            seconds: m.seconds,
            reps: m.reps,
            detail: m.seconds != null ? '${m.seconds} sec' : '${m.reps} reps',
            block: label,
            cue: m.exercise.cue,
          ));
          if (b.kind == BlockKind.main) steps.add(SessionStep.rest(seconds: request.restSeconds, block: label));
        }
        if (b.kind == BlockKind.main && r < b.rounds) {
          steps.add(SessionStep.rest(seconds: request.restSeconds * 2, block: 'Round ${r + 1} next'));
        }
      }
    }
    return SessionPlan(title: title, source: SessionSource.quick, steps: SessionPlan.tidy(steps));
  }

  QuickWorkout replaceMove(int block, int move, QuickMove next) {
    final b = [...blocks];
    final moves = [...b[block].moves]..[move] = next;
    b[block] = b[block].withMoves(moves);
    return QuickWorkout(title: title, request: request, blocks: b, intensity: intensity);
  }

  @override
  List<Object?> get props => [title, request, blocks, intensity];
}
