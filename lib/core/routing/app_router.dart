import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/exercises/presentation/screens/exercise_library_screen.dart';
import '../../features/history/presentation/screens/progress_screen.dart';
import '../../features/onboarding/domain/entities/training_mode.dart';
import '../../features/onboarding/presentation/providers/onboarding_providers.dart';
import '../../features/onboarding/presentation/screens/choose_path_screen.dart';
import '../../features/plan_builder/presentation/screens/day_editor_screen.dart';
import '../../features/plan_builder/presentation/screens/plan_goal_screen.dart';
import '../../features/plan_builder/presentation/screens/plan_home_screen.dart';
import '../../features/plan_builder/presentation/screens/plan_setup_screen.dart';
import '../../features/plan_builder/presentation/screens/plan_week_screen.dart';
import '../../features/quick_workout/presentation/screens/quick_home_screen.dart';
import '../../features/quick_workout/presentation/screens/quick_preview_screen.dart';
import '../../features/workout_session/presentation/screens/player_screen.dart';
import '../../features/workout_session/presentation/screens/workout_complete_screen.dart';
import 'app_shell.dart';
import 'route_names.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// A full-screen route pushed above the tab shell.
GoRoute _page(String path, Widget Function(GoRouterState s) build, {List<RouteBase> routes = const []}) =>
    GoRoute(path: path, parentNavigatorKey: rootNavigatorKey, builder: (_, s) => build(s), routes: routes);

/// Where the app opens: the path chooser on first launch, else the tab for the chosen mode.
String initialLocationFor(TrainingMode? mode) => switch (mode) {
      null => RouteNames.welcome,
      TrainingMode.quick => RouteNames.home,
      TrainingMode.plan => RouteNames.plan,
    };

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    // read, not watch: changing mode later must not rebuild the router and lose the stack
    initialLocation: initialLocationFor(ref.read(trainingModeProvider)),
    routes: [
      _page(RouteNames.welcome, (_) => const ChoosePathScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: RouteNames.home, builder: (_, _) => const QuickHomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: RouteNames.explore, builder: (_, _) => const ExerciseLibraryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: RouteNames.progress, builder: (_, _) => const ProgressScreen())]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: RouteNames.plan,
              builder: (_, _) => const PlanHomeScreen(),
              routes: [
                _page('week', (s) => PlanWeekScreen(fromSetup: s.uri.queryParameters['setup'] == '1')),
                _page('day/:id', (s) => DayEditorScreen(dayId: s.pathParameters['id']!)),
              ],
            ),
          ]),
        ],
      ),
      _page(RouteNames.quickPreview, (_) => const QuickPreviewScreen()),
      _page(RouteNames.session, (_) => const PlayerScreen()),
      _page(RouteNames.sessionDone, (_) => const WorkoutCompleteScreen()),
      _page(RouteNames.planGoal, (_) => const PlanGoalScreen()),
      _page(RouteNames.planEquipment, (_) => const PlanSetupScreen()),
      _page(RouteNames.pickExercisesPath, (s) => ExerciseLibraryScreen(pickFor: s.uri.queryParameters['for'] ?? 'this day')),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
