# KINETIK

A fitness app with two ways to train:

- **Quick mode**: pick how much time you have (5–45 min) and a body part, then press start. The app builds the workout.
- **Custom plan**: choose a goal, training days, equipment, focus muscles and joints to avoid. The app drafts a weekly plan, and you can edit every exercise, set, kg, rep and rest, plus supersets and warm-up and drop sets.

## Architecture

The layout copies Al Hidayah: feature-first clean architecture.

```
lib/
  main.dart            storage opened before the first frame, ProviderScope overrides
  bootstrap.dart       logger, global error handlers, non-fatal reporter hook
  app.dart             MaterialApp.router
  core/
    constants/         app constants, storage keys
    errors/            exceptions (datasources) → failures (UI), ErrorMapper
    usecase/           UseCase / UseCaseNoParams, FutureEither, guard()
    storage/           HiveService (JSON + TTL), PrefsService
    routing/           go_router: tabs in a StatefulShellRoute, full-screen pages on the root navigator
    theme/             AppColors (ThemeExtension), spacing, typography, theme
    utils/             clockProvider (testable "now"), formatting, context extensions
    widgets/           buttons, cards, inputs, layout, feedback
  features/<feature>/
    domain/            entities, repositories (abstract), usecases, engine/ (pure logic)
    data/              models (JSON), datasources (Hive / prefs / assets), repositories (impl)
    presentation/      providers (Riverpod), screens, widgets
```

| Feature | What it does |
|---|---|
| `onboarding` | First-launch choice of quick mode or custom plan (saved in prefs; decides the first screen) |
| `exercises` | Catalog in `assets/data/exercises.json`, library and picker, filters |
| `quick_workout` | Seeded generator: time + focus + equipment + quiet mode + last feel → warm-up, circuit, cool-down; swap and shuffle |
| `workout_session` | The player: a pure `SessionEngine` (tick / done / skip / previous / pause / extra rest) driven by a 1-second timer |
| `plan_builder` | Setup flow, `PlanGenerator` (PPL / Upper-Lower / Full body / Mobility / blank), week and day editors, supersets |
| `history` | Workout log in Hive, streaks, weekly summary, progress screen |
| `exercise_demo` | How each exercise moves: a real video when there is one, otherwise an animated, shaded trainer (keyframed poses + two-bone IK, drawn with CustomPainter) |

### Exercise demos

Each exercise picks its demo in this order:
1. A bundled video: `assets/videos/<exercise id>.mp4` (looped, muted).
2. A web video: `"video": "https://..."` on the exercise in `assets/data/exercises.json`.
3. The animated trainer: every catalog exercise has its own motion in `motion_library.dart`.

A video that fails to load falls back to the trainer. To export trainer GIFs:

```
RENDER_FRAMES=1 flutter test test/features/exercise_demo/render_frames_test.dart
python tool/frames_to_gif.py ../demo_previews
```

To get a contact sheet of every motion, run `RENDER_SHEET=1 flutter test test/features/exercise_demo/trainer_test.dart` (it writes `build/trainer_sheet.png`).

Rules:
- Datasources throw; repositories catch with `guard()` and return `Either<Failure, T>`. The UI never sees an exception.
- Logic that decides anything (generators, the session engine, streaks) lives in `domain/engine` as pure functions, so it is unit-tested without Flutter.
- Features depend on other features only through their `domain` (for example, `quick_workout` uses `ExerciseRepository`).

## Run

```
flutter pub get
flutter analyze
flutter test
flutter run
```
