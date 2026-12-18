import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/training_plan.dart';
import '../../domain/repositories/plan_repository.dart';
import '../datasources/plan_local_datasource.dart';

class PlanRepositoryImpl implements PlanRepository {
  final PlanLocalDatasource _local;
  PlanRepositoryImpl(this._local);

  @override
  FutureEither<TrainingPlan?> getActive() => guard(() async => _local.active());

  @override
  FutureEither<Unit> saveActive(TrainingPlan plan) => guard(() async {
        await _local.saveActive(plan);
        return unit;
      });

  @override
  FutureEither<Unit> deleteActive() => guard(() async {
        await _local.deleteActive();
        return unit;
      });
}
