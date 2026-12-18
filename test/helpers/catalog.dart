import 'dart:io';

import 'package:kinetik/features/exercises/data/datasources/exercise_catalog_datasource.dart';
import 'package:kinetik/features/exercises/domain/entities/exercise.dart';

/// The real bundled catalog, read from disk (tests run from the package root).
ExerciseCatalogDatasource catalogDatasource() =>
    ExerciseCatalogDatasource(load: () => File(ExerciseCatalogDatasource.assetPath).readAsString());

Future<List<Exercise>> loadCatalog() => catalogDatasource().all();
