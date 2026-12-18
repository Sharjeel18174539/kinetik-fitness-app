import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/exercise_catalog_datasource.dart';
import '../../data/repositories/exercise_repository_impl.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/exercise_query.dart';
import '../../domain/repositories/exercise_repository.dart';
import '../../domain/usecases/exercise_usecases.dart';

final exerciseRepositoryProvider = Provider<ExerciseRepository>(
  (_) => ExerciseRepositoryImpl(ExerciseCatalogDatasource()),
);

/// The whole catalog. Errors surface as the failure's message.
final exerciseCatalogProvider = FutureProvider<List<Exercise>>((ref) async {
  final r = await GetExercises(ref.watch(exerciseRepositoryProvider))();
  return r.match((f) => throw StateError(f.message), (list) => list);
});

/// Lookup by id once the catalog is loaded; null while loading or for an unknown id.
final exerciseByIdProvider = Provider<Map<String, Exercise>>((ref) {
  final list = ref.watch(exerciseCatalogProvider).value ?? const <Exercise>[];
  return {for (final e in list) e.id: e};
});

/// The library screen's filter.
class LibraryFilterNotifier extends Notifier<ExerciseQuery> {
  @override
  ExerciseQuery build() => const ExerciseQuery();

  void setText(String t) => state = state.copyWith(text: t);
  void setGroup(MuscleGroup? g) => state = state.copyWith(group: () => g);
  void setEquipment(Equipment? e) => state = state.copyWith(equipment: () => e);
}

final libraryFilterProvider = NotifierProvider.autoDispose<LibraryFilterNotifier, ExerciseQuery>(LibraryFilterNotifier.new);

/// Filtered in memory on every keystroke; the catalog is small and already loaded.
final libraryResultsProvider = Provider.autoDispose<AsyncValue<List<Exercise>>>((ref) {
  final q = ref.watch(libraryFilterProvider);
  return ref.watch(exerciseCatalogProvider).whenData((all) => all.where(q.matches).toList());
});
