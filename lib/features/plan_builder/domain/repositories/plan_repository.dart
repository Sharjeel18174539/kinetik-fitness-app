import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/training_plan.dart';

abstract class PlanRepository {
  /// The plan the person follows; Right(null) when they have none.
  FutureEither<TrainingPlan?> getActive();

  /// Saves [plan] and makes it the active one.
  FutureEither<Unit> saveActive(TrainingPlan plan);
  FutureEither<Unit> deleteActive();
}
