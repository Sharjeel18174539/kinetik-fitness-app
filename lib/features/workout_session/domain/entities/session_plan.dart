import 'package:equatable/equatable.dart';

enum StepKind { work, rest }

enum SessionSource { quick, plan }

/// One screen of the player: an exercise to do, or a rest.
class SessionStep extends Equatable {
  final StepKind kind;
  final String? exerciseId;
  final String name;

  /// Countdown length. Null for rep-based work: the person taps "Done".
  final int? seconds;
  final int? reps;

  /// "Set 2 of 4 · 60 kg", "15 reps".
  final String detail;

  /// "Warm-up", "Round 1 of 2", "Bench press".
  final String block;
  final String cue;

  const SessionStep({
    required this.kind,
    this.exerciseId,
    required this.name,
    this.seconds,
    this.reps,
    this.detail = '',
    this.block = '',
    this.cue = '',
  });

  const SessionStep.rest({required int this.seconds, this.block = ''})
      : kind = StepKind.rest,
        exerciseId = null,
        name = 'Rest',
        reps = null,
        detail = '',
        cue = '';

  bool get isWork => kind == StepKind.work;
  bool get isTimed => seconds != null;

  /// Seconds the step is expected to take (rep-based work: 3 s a rep).
  int get expectedSeconds => seconds ?? (reps ?? 10) * 3;

  @override
  List<Object?> get props => [kind, exerciseId, name, seconds, reps, detail, block];
}

/// Everything the player needs to run one workout.
class SessionPlan extends Equatable {
  final String title;
  final SessionSource source;

  /// The plan day this runs, for the history log.
  final String? planDayId;
  final List<SessionStep> steps;

  const SessionPlan({required this.title, required this.source, this.planDayId, required this.steps});

  int get workCount => steps.where((s) => s.isWork).length;
  int get estimatedSeconds => steps.fold(0, (a, s) => a + s.expectedSeconds);

  /// Number of the work step at [index], 1-based ("Exercise 4 of 8").
  int workNumberAt(int index) => steps.take(index + 1).where((s) => s.isWork).length;

  /// The next work step after [index], to show "Up next".
  SessionStep? nextWorkAfter(int index) {
    for (var i = index + 1; i < steps.length; i++) {
      if (steps[i].isWork) return steps[i];
    }
    return null;
  }

  /// Joins consecutive rests and drops a rest that would end the workout.
  static List<SessionStep> tidy(List<SessionStep> steps) {
    final out = <SessionStep>[];
    for (final s in steps) {
      if (!s.isWork && (out.isEmpty || !out.last.isWork)) continue;
      out.add(s);
    }
    while (out.isNotEmpty && !out.last.isWork) {
      out.removeLast();
    }
    return out;
  }

  @override
  List<Object?> get props => [title, source, planDayId, steps];
}
