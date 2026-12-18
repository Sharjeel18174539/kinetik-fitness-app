import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/clock_provider.dart';
import '../../../../core/utils/format.dart';
import '../../../history/domain/entities/workout_log.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../domain/engine/session_engine.dart';
import '../../domain/entities/session_plan.dart';
import '../../domain/entities/session_state.dart';

/// The running workout. Null when nothing is running.
/// A one-second timer drives [SessionEngine.tick]; every rule lives in the engine.
class SessionNotifier extends Notifier<SessionState?> {
  Timer? _timer;

  @override
  SessionState? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void start(SessionPlan plan) {
    _timer?.cancel();
    state = SessionState.start(plan, ref.read(clockProvider)());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _apply(SessionEngine.tick));
  }

  void done() => _apply(SessionEngine.advance);
  void skip() => _apply(SessionEngine.skip);
  void previous() => _apply(SessionEngine.previous);
  void togglePause() => _apply(SessionEngine.togglePause);
  void extendRest() => _apply((s) => SessionEngine.extendRest(s, 20));

  void _apply(SessionState Function(SessionState) f) {
    final s = state;
    if (s == null) return;
    final next = f(s);
    if (next.index != s.index && !next.finished) HapticFeedback.mediumImpact();
    state = next;
    if (next.finished) _timer?.cancel();
  }

  /// Ends the workout now (finished or not) and writes it to the history. Returns the log.
  Future<WorkoutLog?> finish() async {
    _timer?.cancel();
    final s = state;
    if (s == null) return null;
    final log = WorkoutLog(
      id: newId(),
      title: s.plan.title,
      source: s.plan.source,
      planDayId: s.plan.planDayId,
      startedAt: s.startedAt,
      durationSeconds: s.elapsed,
      movesDone: s.workDone,
      movesTotal: s.plan.workCount,
      kcal: (s.elapsed / 60 * AppConstants.kcalPerMinute).round(),
    );
    if (log.movesDone > 0) await ref.read(historyProvider.notifier).add(log);
    ref.read(lastLogIdProvider.notifier).set(log.id);
    state = null;
    return log;
  }

  /// Leaves without saving.
  void discard() {
    _timer?.cancel();
    state = null;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, SessionState?>(SessionNotifier.new);

/// The workout just finished, for the "Workout complete" screen.
class LastLogIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? id) => state = id;
}

final lastLogIdProvider = NotifierProvider<LastLogIdNotifier, String?>(LastLogIdNotifier.new);

final lastLogProvider = Provider<WorkoutLog?>((ref) {
  final id = ref.watch(lastLogIdProvider);
  if (id == null) return null;
  return ref.watch(historyProvider).where((l) => l.id == id).firstOrNull;
});
