import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/training_mode.dart';

abstract class OnboardingRepository {
  /// Null until the person has chosen. Synchronous: it decides the first screen.
  TrainingMode? mode();
  FutureEither<Unit> setMode(TrainingMode mode);
}
