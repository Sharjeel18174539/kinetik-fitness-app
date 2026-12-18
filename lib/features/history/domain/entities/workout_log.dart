import 'package:equatable/equatable.dart';

import '../../../workout_session/domain/entities/session_plan.dart';

/// How the person said the workout felt; the next quick workout adapts to it.
enum Feel {
  tooEasy('Too easy'),
  justRight('Just right'),
  tooHard('Too hard');

  final String label;
  const Feel(this.label);
}

class WorkoutLog extends Equatable {
  final String id;
  final String title;
  final SessionSource source;
  final String? planDayId;
  final DateTime startedAt;
  final int durationSeconds;
  final int movesDone;
  final int movesTotal;
  final int kcal;
  final Feel? feel;

  const WorkoutLog({
    required this.id,
    required this.title,
    required this.source,
    this.planDayId,
    required this.startedAt,
    required this.durationSeconds,
    required this.movesDone,
    required this.movesTotal,
    required this.kcal,
    this.feel,
  });

  int get minutes => (durationSeconds / 60).round();

  /// 0..1 share of the planned moves done.
  double get completion => movesTotal == 0 ? 1 : movesDone / movesTotal;

  WorkoutLog withFeel(Feel f) => WorkoutLog(
        id: id,
        title: title,
        source: source,
        planDayId: planDayId,
        startedAt: startedAt,
        durationSeconds: durationSeconds,
        movesDone: movesDone,
        movesTotal: movesTotal,
        kcal: kcal,
        feel: f,
      );

  @override
  List<Object?> get props => [id, feel];
}
