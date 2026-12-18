import 'package:flutter_test/flutter_test.dart';
import 'package:kinetik/features/history/data/models/workout_log_model.dart';
import 'package:kinetik/features/history/domain/engine/streak_calculator.dart';
import 'package:kinetik/features/history/domain/entities/workout_log.dart';
import 'package:kinetik/features/workout_session/domain/entities/session_plan.dart';

WorkoutLog _log(DateTime at, {int minutes = 20}) => WorkoutLog(
      id: at.toIso8601String(),
      title: 'W',
      source: SessionSource.quick,
      startedAt: at,
      durationSeconds: minutes * 60,
      movesDone: 8,
      movesTotal: 8,
      kcal: 100,
    );

void main() {
  final today = DateTime(2026, 11, 28, 19); // Saturday

  test('streak counts back from today', () {
    final logs = [_log(DateTime(2026, 11, 28, 8)), _log(DateTime(2026, 11, 27)), _log(DateTime(2026, 11, 26)), _log(DateTime(2026, 11, 24))];
    expect(StreakCalculator.currentStreak(logs, today), 3);
  });

  test('a streak is kept until a whole day is missed', () {
    expect(StreakCalculator.currentStreak([_log(DateTime(2026, 11, 27)), _log(DateTime(2026, 11, 26))], today), 2);
    expect(StreakCalculator.currentStreak([_log(DateTime(2026, 11, 26))], today), 0);
  });

  test('two workouts on one day count once', () {
    expect(StreakCalculator.currentStreak([_log(DateTime(2026, 11, 28, 7)), _log(DateTime(2026, 11, 28, 18))], today), 1);
  });

  test('best streak', () {
    final logs = [for (var d = 1; d <= 5; d++) _log(DateTime(2026, 10, d)), _log(DateTime(2026, 11, 27))];
    expect(StreakCalculator.bestStreak(logs), 5);
  });

  test('best streak crosses a daylight-saving change', () {
    // 25-26 Oct 2026 is when much of Europe changes clocks
    final logs = [_log(DateTime(2026, 10, 24)), _log(DateTime(2026, 10, 25)), _log(DateTime(2026, 10, 26))];
    expect(StreakCalculator.bestStreak(logs), 3);
  });

  test('this week: days, count and minutes, Monday first', () {
    final logs = [_log(DateTime(2026, 11, 23), minutes: 30), _log(DateTime(2026, 11, 25), minutes: 22), _log(DateTime(2026, 11, 22))];
    final w = StreakCalculator.week(logs, today);
    expect(w.days, [true, false, true, false, false, false, false]);
    expect(w.workouts, 2);
    expect(w.minutes, 52);
  });

  test('log JSON round trip, including the feel', () {
    final l = _log(today).withFeel(Feel.tooHard);
    final back = WorkoutLogModel.fromJson(WorkoutLogModel.toJson(l));
    expect(back, l);
    expect(back.feel, Feel.tooHard);
    expect(back.startedAt, l.startedAt);
  });
}
