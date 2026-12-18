import 'package:fpdart/fpdart.dart';

import '../../../../core/usecase/usecase.dart';
import '../entities/quick_workout.dart';

/// Remembers the last time, focus, rest and equipment chosen on the quick home screen.
abstract class QuickPrefsRepository {
  /// Synchronous: the first frame of the home screen needs it.
  QuickRequest load();
  FutureEither<Unit> save(QuickRequest request);
}
