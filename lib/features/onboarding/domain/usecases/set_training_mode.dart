import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/training_mode.dart';
import '../repositories/onboarding_repository.dart';

class SetTrainingMode implements UseCase<Unit, TrainingMode> {
  final OnboardingRepository repo;
  SetTrainingMode(this.repo);
  @override
  FutureEither<Unit> call(TrainingMode mode) => repo.setMode(mode);
}
