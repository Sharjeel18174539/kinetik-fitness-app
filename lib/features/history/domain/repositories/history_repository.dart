import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/workout_log.dart';

abstract class HistoryRepository {
  /// Newest first.
  FutureEither<List<WorkoutLog>> getAll();

  /// Adds or replaces a log by id.
  FutureEither<Unit> save(WorkoutLog log);
  FutureEither<Unit> delete(String id);
}
