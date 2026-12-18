import '../../../../core/utils/clock_provider.dart';
import '../entities/workout_log.dart';

class WeekSummary {
  /// Monday..Sunday: was there a workout that day.
  final List<bool> days;
  final int workouts;
  final int minutes;
  const WeekSummary(this.days, this.workouts, this.minutes);
}

/// Streaks and weekly totals from the workout log. Pure, so it is unit-tested.
class StreakCalculator {
  StreakCalculator._();

  /// Days in a row with a workout, ending today, or yesterday when today has none yet
  /// (the streak is not lost until a whole day is missed).
  static int currentStreak(Iterable<WorkoutLog> logs, DateTime today) {
    final days = logs.map((l) => dateOnly(l.startedAt)).toSet();
    var day = dateOnly(today);
    if (!days.contains(day)) day = addDays(day, -1);
    var n = 0;
    while (days.contains(day)) {
      n++;
      day = addDays(day, -1);
    }
    return n;
  }

  /// The longest run of days in a row ever.
  static int bestStreak(Iterable<WorkoutLog> logs) {
    final days = logs.map((l) => dateOnly(l.startedAt)).toSet().toList()..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      run = (prev != null && addDays(prev, 1) == d) ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  static WeekSummary week(Iterable<WorkoutLog> logs, DateTime today) {
    final start = startOfWeek(today);
    final end = addDays(start, 7);
    final inWeek = logs.where((l) => !l.startedAt.isBefore(start) && l.startedAt.isBefore(end)).toList();
    final days = List.generate(7, (i) {
      final d = addDays(start, i);
      return inWeek.any((l) => dateOnly(l.startedAt) == d);
    });
    return WeekSummary(days, inWeek.length, inWeek.fold(0, (a, l) => a + l.minutes));
  }
}
