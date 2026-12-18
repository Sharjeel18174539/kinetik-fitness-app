import 'package:equatable/equatable.dart';

import '../../../exercises/domain/entities/exercise.dart';

/// Sets, reps and rest a goal calls for.
class RepScheme {
  final int sets;

  /// Reps for compound lifts.
  final int compoundReps;

  /// Reps for isolation moves.
  final int isolationReps;
  final int restSeconds;
  const RepScheme(this.sets, this.compoundReps, this.isolationReps, this.restSeconds);
}

enum PlanGoal {
  buildMuscle('Build muscle', 'Bigger, fuller muscles', RepScheme(3, 8, 12, 90)),
  loseFat('Lose fat', 'Burn fat, keep muscle', RepScheme(3, 12, 15, 45)),
  getStronger('Get stronger', 'Lift heavier over time', RepScheme(4, 5, 8, 150)),
  stayFit('Stay fit', 'Balanced all-rounder', RepScheme(3, 10, 12, 60)),
  endurance('Endurance', 'Run and last longer', RepScheme(3, 15, 20, 30)),
  flexibility('Flexibility', 'Mobility and stretching', RepScheme(2, 10, 10, 20));

  final String label;
  final String blurb;
  final RepScheme scheme;
  const PlanGoal(this.label, this.blurb, this.scheme);

  /// Goals where adding weight week by week makes sense.
  bool get progressesLoad => this == buildMuscle || this == getStronger;
}

enum ExperienceLevel {
  beginner('Beginner'),
  intermediate('Intermediate'),
  advanced('Advanced');

  final String label;
  const ExperienceLevel(this.label);

  /// Highest exercise level offered.
  int get maxExerciseLevel => index + 1;
}

enum TrainingPlace {
  home('Home'),
  gym('Gym'),
  both('Both');

  final String label;
  const TrainingPlace(this.label);

  /// What we assume is there before the person changes it.
  Set<Equipment> get defaultEquipment => switch (this) {
        TrainingPlace.home => {Equipment.dumbbells},
        TrainingPlace.gym || TrainingPlace.both => Equipment.gym,
      };
}

enum PlanTemplate {
  smart('Smart plan', 'Built from your answers'),
  pushPullLegs('Push / Pull / Legs', 'Classic 3-day split'),
  upperLower('Upper / Lower', '2 or 4 days'),
  fullBody('Full body', 'Every session hits it all'),
  blank('Start blank', 'I add everything');

  final String label;
  final String blurb;
  const PlanTemplate(this.label, this.blurb);
}

/// Everything asked in the two setup steps.
class PlanPreferences extends Equatable {
  final PlanGoal goal;
  final ExperienceLevel level;

  /// ISO weekdays, 1 = Monday.
  final Set<int> weekdays;
  final int sessionMinutes;
  final TrainingPlace place;
  final Set<Equipment> equipment;
  final Set<MuscleGroup> focus;
  final Set<Joint> avoid;
  final PlanTemplate template;

  const PlanPreferences({
    this.goal = PlanGoal.buildMuscle,
    this.level = ExperienceLevel.intermediate,
    this.weekdays = const {1, 3, 5},
    this.sessionMinutes = 45,
    this.place = TrainingPlace.gym,
    this.equipment = const {
      Equipment.dumbbells,
      Equipment.barbell,
      Equipment.bench,
      Equipment.cable,
      Equipment.machine,
      Equipment.pullUpBar,
    },
    this.focus = const {},
    this.avoid = const {},
    this.template = PlanTemplate.smart,
  });

  /// Null when the preferences can make a plan, else why not.
  String? get problem => weekdays.isEmpty ? 'Pick at least one training day.' : null;

  PlanPreferences copyWith({
    PlanGoal? goal,
    ExperienceLevel? level,
    Set<int>? weekdays,
    int? sessionMinutes,
    TrainingPlace? place,
    Set<Equipment>? equipment,
    Set<MuscleGroup>? focus,
    Set<Joint>? avoid,
    PlanTemplate? template,
  }) =>
      PlanPreferences(
        goal: goal ?? this.goal,
        level: level ?? this.level,
        weekdays: weekdays ?? this.weekdays,
        sessionMinutes: sessionMinutes ?? this.sessionMinutes,
        place: place ?? this.place,
        equipment: equipment ?? this.equipment,
        focus: focus ?? this.focus,
        avoid: avoid ?? this.avoid,
        template: template ?? this.template,
      );

  @override
  List<Object?> get props => [goal, level, weekdays, sessionMinutes, place, equipment, focus, avoid, template];
}
