import 'package:equatable/equatable.dart';

import 'exercise.dart';

/// A filter over the exercise catalog. Null fields do not filter.
class ExerciseQuery extends Equatable {
  final String text;
  final MuscleGroup? group;
  final Equipment? equipment;

  /// Only exercises doable with this set. Null = anything.
  final Set<Equipment>? available;
  final Set<Joint> avoid;
  final Set<ExerciseRole> roles;
  final int? maxLevel;
  final bool quietOnly;

  const ExerciseQuery({
    this.text = '',
    this.group,
    this.equipment,
    this.available,
    this.avoid = const {},
    this.roles = const {},
    this.maxLevel,
    this.quietOnly = false,
  });

  bool matches(Exercise e) {
    final t = text.trim().toLowerCase();
    if (t.isNotEmpty && !e.name.toLowerCase().contains(t) && !e.group.label.toLowerCase().contains(t)) return false;
    if (group != null && !e.works(group!)) return false;
    if (equipment != null) {
      if (equipment == Equipment.bodyweight ? !e.isBodyweight : !e.equipment.contains(equipment)) return false;
    }
    if (available != null && !e.doableWith(available!)) return false;
    if (avoid.isNotEmpty && e.loads(avoid)) return false;
    if (roles.isNotEmpty && !e.roles.any(roles.contains)) return false;
    if (maxLevel != null && e.level > maxLevel!) return false;
    if (quietOnly && !e.quiet) return false;
    return true;
  }

  ExerciseQuery copyWith({String? text, MuscleGroup? Function()? group, Equipment? Function()? equipment}) => ExerciseQuery(
        text: text ?? this.text,
        group: group != null ? group() : this.group,
        equipment: equipment != null ? equipment() : this.equipment,
        available: available,
        avoid: avoid,
        roles: roles,
        maxLevel: maxLevel,
        quietOnly: quietOnly,
      );

  @override
  List<Object?> get props => [text, group, equipment, available, avoid, roles, maxLevel, quietOnly];
}
