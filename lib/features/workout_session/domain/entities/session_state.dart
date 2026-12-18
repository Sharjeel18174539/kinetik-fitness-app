import 'package:equatable/equatable.dart';

import 'session_plan.dart';

/// Where the player is in a [SessionPlan].
class SessionState extends Equatable {
  final SessionPlan plan;
  final int index;

  /// Seconds left on the current timed step.
  final int remaining;
  final int elapsed;
  final bool paused;
  final bool finished;
  final int workDone;
  final DateTime startedAt;

  const SessionState({
    required this.plan,
    required this.index,
    required this.remaining,
    required this.elapsed,
    required this.paused,
    required this.finished,
    required this.workDone,
    required this.startedAt,
  });

  factory SessionState.start(SessionPlan plan, DateTime now) => SessionState(
        plan: plan,
        index: 0,
        remaining: plan.steps.isEmpty ? 0 : (plan.steps.first.seconds ?? 0),
        elapsed: 0,
        paused: false,
        finished: plan.steps.isEmpty,
        workDone: 0,
        startedAt: now,
      );

  SessionStep get step => plan.steps[index];
  bool get isFirst => index == 0;

  /// 0..1 for the countdown ring of a timed step.
  double get stepProgress {
    final total = step.seconds;
    if (total == null || total == 0) return 0;
    return 1 - remaining / total;
  }

  /// 0..1 across the whole workout, by step.
  double get overallProgress => plan.steps.isEmpty ? 1 : index / plan.steps.length;

  SessionState copyWith({int? index, int? remaining, int? elapsed, bool? paused, bool? finished, int? workDone}) => SessionState(
        plan: plan,
        index: index ?? this.index,
        remaining: remaining ?? this.remaining,
        elapsed: elapsed ?? this.elapsed,
        paused: paused ?? this.paused,
        finished: finished ?? this.finished,
        workDone: workDone ?? this.workDone,
        startedAt: startedAt,
      );

  @override
  List<Object?> get props => [plan, index, remaining, elapsed, paused, finished, workDone, startedAt];
}
