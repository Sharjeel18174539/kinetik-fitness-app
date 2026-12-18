import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/workout_log.dart';
import '../repositories/history_repository.dart';

class GetHistory implements UseCaseNoParams<List<WorkoutLog>> {
  final HistoryRepository repo;
  GetHistory(this.repo);
  @override
  FutureEither<List<WorkoutLog>> call() => repo.getAll();
}

class LogWorkout implements UseCase<Unit, WorkoutLog> {
  final HistoryRepository repo;
  LogWorkout(this.repo);
  @override
  FutureEither<Unit> call(WorkoutLog log) => repo.save(log);
}
