class RouteNames {
  RouteNames._();

  // First launch: choose quick workouts or a custom plan
  static const welcome = '/welcome';

  // Tabs
  static const home = '/';
  static const explore = '/explore';
  static const progress = '/progress';
  static const plan = '/plan';

  // Quick mode
  static const quickPreview = '/quick';

  // The player, for both modes
  static const session = '/session';
  static const sessionDone = '/done';

  // Plan builder
  static const planGoal = '/plan-setup/goal';
  static const planEquipment = '/plan-setup/equipment';
  static const planWeek = '/plan/week';

  /// The week screen as step 3 of the setup flow.
  static const planWeekAfterSetup = '/plan/week?setup=1';
  static String planDay(String dayId) => '/plan/day/$dayId';

  /// The exercise library in pick mode; pops with the chosen ids.
  static String pickExercises(String forLabel) => '/exercises/pick?for=${Uri.encodeQueryComponent(forLabel)}';
  static const pickExercisesPath = '/exercises/pick';
}
