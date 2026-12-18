import '../../../../core/errors/exceptions.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/exercise_query.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../datasources/exercise_catalog_datasource.dart';

class ExerciseRepositoryImpl implements ExerciseRepository {
  final ExerciseCatalogDatasource _catalog;
  ExerciseRepositoryImpl(this._catalog);

  @override
  FutureEither<List<Exercise>> getAll() => guard(_catalog.all);

  @override
  FutureEither<Exercise> byId(String id) => guard(() async {
        final all = await _catalog.all();
        for (final e in all) {
          if (e.id == id) return e;
        }
        throw NotFoundException('Exercise "$id" not found.');
      });

  @override
  FutureEither<List<Exercise>> search(ExerciseQuery query) =>
      guard(() async => (await _catalog.all()).where(query.matches).toList());
}
