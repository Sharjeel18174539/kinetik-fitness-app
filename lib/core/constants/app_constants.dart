class AppConstants {
  AppConstants._();

  static const appName = 'KINETIK';

  /// Minutes a quick workout can be.
  static const quickDurations = [5, 10, 20, 30, 45];
  static const defaultQuickMinutes = 20;

  /// Rest choices between moves in a quick workout, seconds.
  static const quickRests = [15, 20, 30];
  static const defaultQuickRest = 20;

  /// Session lengths offered when building a plan, minutes.
  static const sessionLengths = [30, 45, 60, 75];

  /// Weight step used by the +/- buttons in the day editor, kg.
  static const weightStep = 2.5;

  /// Rough calories per minute of mixed bodyweight work, for the estimate on cards.
  static const kcalPerMinute = 9;
}
