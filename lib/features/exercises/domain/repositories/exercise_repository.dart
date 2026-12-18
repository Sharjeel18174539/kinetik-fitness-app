import '../../../../core/usecase/usecase.dart';
import '../entities/exercise.dart';
import '../entities/exercise_query.dart';

abstract class ExerciseRepository {
  /// The whole catalog, in catalog order.
  FutureEither<List<Exercise>> getAll();
  FutureEither<Exercise> byId(String id);
  FutureEither<List<Exercise>> search(ExerciseQuery query);
}
