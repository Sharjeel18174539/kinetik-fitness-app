import '../../../../core/usecase/usecase.dart';
import '../../../exercises/domain/repositories/exercise_repository.dart';
import '../engine/quick_workout_generator.dart';
import '../entities/quick_workout.dart';

class GenerateQuickWorkout implements UseCase<QuickWorkout, QuickRequest> {
  final ExerciseRepository exercises;
  GenerateQuickWorkout(this.exercises);

  @override
  FutureEither<QuickWorkout> call(QuickRequest request) async =>
      (await exercises.getAll()).map((catalog) => QuickWorkoutGenerator.generate(request, catalog));
}
