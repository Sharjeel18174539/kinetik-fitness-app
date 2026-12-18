import '../../../workout_session/domain/entities/session_plan.dart';
import '../../domain/entities/workout_log.dart';

class WorkoutLogModel {
  WorkoutLogModel._();

  static WorkoutLog fromJson(Map<String, dynamic> j) => WorkoutLog(
        id: j['id'] as String,
        title: j['title'] as String? ?? 'Workout',
        source: SessionSource.values.firstWhere((s) => s.name == j['source'], orElse: () => SessionSource.quick),
        planDayId: j['planDayId'] as String?,
        startedAt: DateTime.tryParse(j['startedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
        durationSeconds: (j['durationSeconds'] as num?)?.toInt() ?? 0,
        movesDone: (j['movesDone'] as num?)?.toInt() ?? 0,
        movesTotal: (j['movesTotal'] as num?)?.toInt() ?? 0,
        kcal: (j['kcal'] as num?)?.toInt() ?? 0,
        feel: Feel.values.where((f) => f.name == j['feel']).firstOrNull,
      );

  static Map<String, dynamic> toJson(WorkoutLog l) => {
        'id': l.id,
        'title': l.title,
        'source': l.source.name,
        'planDayId': l.planDayId,
        'startedAt': l.startedAt.toIso8601String(),
        'durationSeconds': l.durationSeconds,
        'movesDone': l.movesDone,
        'movesTotal': l.movesTotal,
        'kcal': l.kcal,
        'feel': l.feel?.name,
      };
}
