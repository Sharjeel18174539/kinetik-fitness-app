import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/workout_log.dart';
import '../models/workout_log_model.dart';

class HistoryLocalDatasource {
  final HiveService _hive;
  HistoryLocalDatasource(this._hive);

  List<WorkoutLog> all() {
    final list = _hive.all(_hive.historyBox, (j) => WorkoutLogModel.fromJson(j as Map<String, dynamic>));
    return list..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  Future<void> put(WorkoutLog log) => _hive.put(log.id, WorkoutLogModel.toJson(log), _hive.historyBox);

  Future<void> delete(String id) => _hive.delete(id, _hive.historyBox);
}
