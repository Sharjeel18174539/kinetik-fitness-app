import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_service.dart';
import '../../data/repositories/onboarding_repository_impl.dart';
import '../../domain/entities/training_mode.dart';
import '../../domain/repositories/onboarding_repository.dart';
import '../../domain/usecases/set_training_mode.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepositoryImpl(ref.read(prefsServiceProvider)),
);

class TrainingModeNotifier extends Notifier<TrainingMode?> {
  @override
  TrainingMode? build() => ref.read(onboardingRepositoryProvider).mode();

  Future<void> choose(TrainingMode mode) async {
    state = mode;
    await SetTrainingMode(ref.read(onboardingRepositoryProvider))(mode);
  }
}

final trainingModeProvider = NotifierProvider<TrainingModeNotifier, TrainingMode?>(TrainingModeNotifier.new);
