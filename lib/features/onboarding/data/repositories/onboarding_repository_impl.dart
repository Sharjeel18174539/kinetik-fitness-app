import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/training_mode.dart';
import '../../domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  final PrefsService _prefs;
  OnboardingRepositoryImpl(this._prefs);

  @override
  TrainingMode? mode() {
    final raw = _prefs.getString(StorageKeys.trainingMode);
    return TrainingMode.values.where((m) => m.name == raw).firstOrNull;
  }

  @override
  FutureEither<Unit> setMode(TrainingMode mode) => guard(() async {
        await _prefs.setString(StorageKeys.trainingMode, mode.name);
        return unit;
      });
}
