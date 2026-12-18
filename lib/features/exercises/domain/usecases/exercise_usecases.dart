import '../../../../core/usecase/usecase.dart';
import '../entities/exercise.dart';
import '../entities/exercise_query.dart';
import '../repositories/exercise_repository.dart';

class GetExercises implements UseCaseNoParams<List<Exercise>> {
  final ExerciseRepository repo;
  GetExercises(this.repo);
  @override
  FutureEither<List<Exercise>> call() => repo.getAll();
}

class SearchExercises implements UseCase<List<Exercise>, ExerciseQuery> {
  final ExerciseRepository repo;
  SearchExercises(this.repo);
  @override
  FutureEither<List<Exercise>> call(ExerciseQuery q) => repo.search(q);
}
