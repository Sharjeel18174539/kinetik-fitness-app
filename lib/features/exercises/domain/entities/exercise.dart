import 'package:equatable/equatable.dart';

enum MuscleGroup {
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  arms('Arms'),
  legs('Legs'),
  glutes('Glutes'),
  core('Core'),
  fullBody('Full body'),
  cardio('Cardio'),
  mobility('Stretch');

  final String label;
  const MuscleGroup(this.label);

  /// Groups a person can train with weights, for "focus more on".
  static const trainable = [chest, back, shoulders, arms, legs, glutes, core];
}

enum Equipment {
  bodyweight('Bodyweight'),
  dumbbells('Dumbbells'),
  barbell('Barbell'),
  bench('Bench'),
  cable('Cable machine'),
  machine('Machines'),
  pullUpBar('Pull-up bar'),
  bands('Bands'),
  kettlebell('Kettlebell');

  final String label;
  const Equipment(this.label);

  /// A full gym has everything.
  static Set<Equipment> get gym => Equipment.values.toSet();
}

/// Joints an exercise loads; a person with pain there is shown other moves.
enum Joint {
  knees('Knees'),
  lowerBack('Lower back'),
  shoulders('Shoulders'),
  wrists('Wrists');

  final String label;
  const Joint(this.label);
}

enum ExerciseKind { compound, isolation, hold, cardio, stretch }

enum ExerciseMode { reps, time }

/// Where an exercise may go in a generated workout.
enum ExerciseRole { warmup, main, cooldown }

class Exercise extends Equatable {
  final String id;
  final String name;
  final MuscleGroup group;
  final List<MuscleGroup> also;

  /// Everything needed. Empty means bodyweight only.
  final Set<Equipment> equipment;
  final ExerciseKind kind;
  final ExerciseMode mode;
  final int reps;
  final int seconds;

  /// 1 beginner, 2 intermediate, 3 advanced.
  final int level;
  final Set<Joint> joints;

  /// No jumping: fine for flats and late evenings.
  final bool quiet;
  final Set<ExerciseRole> roles;
  final String cue;

  /// A demo video on the web. Null: a bundled video (`assets/videos/<id>.mp4`) or the animated trainer is shown.
  final String? video;

  const Exercise({
    required this.id,
    required this.name,
    required this.group,
    this.also = const [],
    this.equipment = const {},
    required this.kind,
    required this.mode,
    this.reps = 12,
    this.seconds = 30,
    this.level = 1,
    this.joints = const {},
    this.quiet = true,
    this.roles = const {ExerciseRole.main},
    this.cue = '',
    this.video,
  });

  bool get isTimed => mode == ExerciseMode.time;
  bool get isBodyweight => equipment.isEmpty;
  bool get usesLoad => equipment.any((e) => e != Equipment.bench && e != Equipment.pullUpBar && e != Equipment.bands);

  /// Can be done with [available] equipment (bodyweight is always available).
  bool doableWith(Set<Equipment> available) => available.containsAll(equipment);

  bool loads(Set<Joint> avoid) => joints.any(avoid.contains);

  bool works(MuscleGroup g) => group == g || also.contains(g);

  /// "Chest · Barbell · Compound"
  String get summary {
    final gear = equipment.isEmpty ? 'Bodyweight' : equipment.where((e) => e != Equipment.bench).map((e) => e.label).join(', ');
    final k = switch (kind) {
      ExerciseKind.compound => 'Compound',
      ExerciseKind.isolation => 'Isolation',
      ExerciseKind.hold => 'Hold',
      ExerciseKind.cardio => 'Cardio',
      ExerciseKind.stretch => 'Stretch',
    };
    return '${group.label} · ${gear.isEmpty ? 'Bench' : gear} · $k';
  }

  /// Rough seconds one set takes, without rest.
  int get workSeconds => isTimed ? seconds : reps * 3;

  @override
  List<Object?> get props => [id];
}
