import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/workout_log.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/history_local_datasource.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryLocalDatasource _local;
  HistoryRepositoryImpl(this._local);

  @override
  FutureEither<List<WorkoutLog>> getAll() => guard(() async => _local.all());

  @override
  FutureEither<Unit> save(WorkoutLog log) => guard(() async {
        await _local.put(log);
        return unit;
      });

  @override
  FutureEither<Unit> delete(String id) => guard(() async {
        await _local.delete(id);
        return unit;
      });
}
