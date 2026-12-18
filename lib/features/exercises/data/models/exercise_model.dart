import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/exercise.dart';

/// "full_body" -> "fullBody", so catalog JSON can stay snake_case.
String _camel(String s) {
  final parts = s.split('_');
  return parts.first + parts.skip(1).map((p) => p.isEmpty ? '' : p[0].toUpperCase() + p.substring(1)).join();
}

T _byName<T extends Enum>(List<T> values, Object? raw, String field) {
  final name = _camel('$raw');
  for (final v in values) {
    if (v.name == name) return v;
  }
  throw CacheException('exercise catalog: unknown $field "$raw"');
}

Set<T> _setOf<T extends Enum>(List<T> values, Object? raw, String field) =>
    raw is List ? raw.map((e) => _byName(values, e, field)).toSet() : <T>{};

class ExerciseModel extends Exercise {
  const ExerciseModel({
    required super.id,
    required super.name,
    required super.group,
    super.also,
    super.equipment,
    required super.kind,
    required super.mode,
    super.reps,
    super.seconds,
    super.level,
    super.joints,
    super.quiet,
    super.roles,
    super.cue,
    super.video,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> j) {
    final roles = _setOf(ExerciseRole.values, j['roles'], 'role');
    return ExerciseModel(
      id: j['id'] as String,
      name: j['name'] as String,
      group: _byName(MuscleGroup.values, j['group'], 'group'),
      also: _setOf(MuscleGroup.values, j['also'], 'group').toList(),
      equipment: _setOf(Equipment.values, j['equipment'], 'equipment'),
      kind: _byName(ExerciseKind.values, j['kind'], 'kind'),
      mode: _byName(ExerciseMode.values, j['mode'], 'mode'),
      reps: (j['reps'] as num?)?.toInt() ?? 12,
      seconds: (j['seconds'] as num?)?.toInt() ?? 30,
      level: (j['level'] as num?)?.toInt() ?? 1,
      joints: _setOf(Joint.values, j['joints'], 'joint'),
      quiet: j['quiet'] as bool? ?? true,
      roles: roles.isEmpty ? const {ExerciseRole.main} : roles,
      cue: j['cue'] as String? ?? '',
      video: (j['video'] as String?)?.trim().isEmpty ?? true ? null : (j['video'] as String).trim(),
    );
  }
}
