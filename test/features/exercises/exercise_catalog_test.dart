import 'package:flutter_test/flutter_test.dart';
import 'package:kinetik/core/errors/exceptions.dart';
import 'package:kinetik/features/exercises/data/datasources/exercise_catalog_datasource.dart';
import 'package:kinetik/features/exercises/data/repositories/exercise_repository_impl.dart';
import 'package:kinetik/features/exercises/domain/entities/exercise.dart';
import 'package:kinetik/features/exercises/domain/entities/exercise_query.dart';

import '../../helpers/catalog.dart';

void main() {
  late List<Exercise> catalog;
  setUpAll(() async => catalog = await loadCatalog());

  test('the bundled catalog parses and every id is unique', () {
    expect(catalog.length, greaterThan(40));
    expect(catalog.map((e) => e.id).toSet().length, catalog.length);
  });

  test('every role and every trainable group has bodyweight exercises', () {
    for (final r in ExerciseRole.values) {
      expect(catalog.where((e) => e.roles.contains(r) && e.isBodyweight), isNotEmpty, reason: '$r');
    }
    for (final g in MuscleGroup.trainable) {
      expect(catalog.where((e) => e.works(g)), isNotEmpty, reason: '$g');
    }
  });

  test('query filters by text, group, equipment, joints and noise', () {
    final q = ExerciseQuery(group: MuscleGroup.chest, available: const {}, avoid: const {Joint.shoulders}, quietOnly: true);
    final r = catalog.where(q.matches).toList();
    expect(r.map((e) => e.id), contains('knee_push_up'));
    expect(r.map((e) => e.id), isNot(contains('push_up')), reason: 'push-ups load the shoulders');
    for (final e in r) {
      expect(e.works(MuscleGroup.chest), isTrue);
      expect(e.isBodyweight, isTrue);
      expect(e.joints.contains(Joint.shoulders), isFalse);
      expect(e.quiet, isTrue);
    }
    expect(catalog.where(const ExerciseQuery(text: 'BENCH').matches).map((e) => e.id), contains('bench_press'));
    expect(catalog.where(const ExerciseQuery(equipment: Equipment.bodyweight).matches).every((e) => e.isBodyweight), isTrue);
  });

  test('a broken catalog becomes a Failure, not a crash', () async {
    final repo = ExerciseRepositoryImpl(ExerciseCatalogDatasource(load: () async => '[{"id":"x","name":"X","group":"nope","kind":"compound","mode":"reps"}]'));
    final r = await repo.getAll();
    expect(r.isLeft(), isTrue);
  });

  test('unknown id is a NotFound failure', () async {
    final r = await ExerciseRepositoryImpl(catalogDatasource()).byId('does_not_exist');
    r.match((f) => expect(f.message, contains('not found')), (_) => fail('expected a failure'));
  });

  test('duplicate ids are rejected', () async {
    final ds = ExerciseCatalogDatasource(load: () async => '[{"id":"a","name":"A","group":"core","kind":"hold","mode":"time"},{"id":"a","name":"A","group":"core","kind":"hold","mode":"time"}]');
    expect(ds.all(), throwsA(isA<CacheException>()));
  });
}
