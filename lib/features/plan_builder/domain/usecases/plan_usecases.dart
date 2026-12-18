import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../exercises/domain/repositories/exercise_repository.dart';
import '../engine/plan_generator.dart';
import '../entities/plan_preferences.dart';
import '../entities/training_plan.dart';
import '../repositories/plan_repository.dart';

class GetActivePlan implements UseCaseNoParams<TrainingPlan?> {
  final PlanRepository repo;
  GetActivePlan(this.repo);
  @override
  FutureEither<TrainingPlan?> call() => repo.getActive();
}

class SavePlan implements UseCase<Unit, TrainingPlan> {
  final PlanRepository repo;
  SavePlan(this.repo);
  @override
  FutureEither<Unit> call(TrainingPlan plan) {
    if (plan.name.trim().isEmpty) return Future.value(const Left(ValidationFailure('The plan needs a name.')));
    return repo.saveActive(plan);
  }
}

class DeletePlan implements UseCaseNoParams<Unit> {
  final PlanRepository repo;
  DeletePlan(this.repo);
  @override
  FutureEither<Unit> call() => repo.deleteActive();
}

class GeneratePlanParams {
  final PlanPreferences preferences;
  final DateTime start;
  const GeneratePlanParams(this.preferences, this.start);
}

/// Builds a plan from the setup answers. It is not saved: the person reviews it first.
class GeneratePlan implements UseCase<TrainingPlan, GeneratePlanParams> {
  final ExerciseRepository exercises;
  GeneratePlan(this.exercises);

  @override
  FutureEither<TrainingPlan> call(GeneratePlanParams p) async {
    final problem = p.preferences.problem;
    if (problem != null) return Left(ValidationFailure(problem));
    return (await exercises.getAll()).map((catalog) => PlanGenerator.generate(p.preferences, catalog, start: p.start));
  }
}
