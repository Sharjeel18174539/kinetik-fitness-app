import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../domain/entities/quick_workout.dart';
import '../../domain/repositories/quick_prefs_repository.dart';
import '../datasources/quick_prefs_datasource.dart';

class QuickPrefsRepositoryImpl implements QuickPrefsRepository {
  final QuickPrefsDatasource _local;
  QuickPrefsRepositoryImpl(this._local);

  @override
  QuickRequest load() {
    final j = _local.read();
    if (j == null) return const QuickRequest();
    final minutes = (j['minutes'] as num?)?.toInt();
    final rest = (j['rest'] as num?)?.toInt();
    return QuickRequest(
      minutes: AppConstants.quickDurations.contains(minutes) ? minutes! : AppConstants.defaultQuickMinutes,
      focus: MuscleGroup.values.where((g) => g.name == j['focus']).firstOrNull ?? MuscleGroup.fullBody,
      restSeconds: AppConstants.quickRests.contains(rest) ? rest! : AppConstants.defaultQuickRest,
      equipment: {
        for (final n in (j['equipment'] as List? ?? const []))
          ...Equipment.values.where((e) => e.name == n),
      },
      quietOnly: j['quiet'] == true,
    );
  }

  @override
  FutureEither<Unit> save(QuickRequest r) => guard(() async {
        await _local.write({
          'minutes': r.minutes,
          'focus': r.focus.name,
          'rest': r.restSeconds,
          'equipment': r.equipment.map((e) => e.name).toList(),
          'quiet': r.quietOnly,
        });
        return unit;
      });
}
