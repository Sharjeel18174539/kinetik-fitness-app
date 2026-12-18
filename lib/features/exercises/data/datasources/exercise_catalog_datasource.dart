import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/exercise_model.dart';

/// Reads the bundled catalog (assets/data/exercises.json) once and keeps it in memory.
class ExerciseCatalogDatasource {
  static const assetPath = 'assets/data/exercises.json';

  final Future<String> Function() _load;
  List<ExerciseModel>? _cache;

  ExerciseCatalogDatasource({Future<String> Function()? load}) : _load = load ?? (() => rootBundle.loadString(assetPath));

  Future<List<ExerciseModel>> all() async {
    final cached = _cache;
    if (cached != null) return cached;
    final raw = await _load();
    final decoded = jsonDecode(raw);
    if (decoded is! List) throw const CacheException('exercise catalog is not a list');
    final list = List<ExerciseModel>.unmodifiable(decoded.map((e) => ExerciseModel.fromJson(e as Map<String, dynamic>)));
    final ids = <String>{};
    for (final e in list) {
      if (!ids.add(e.id)) throw CacheException('exercise catalog: duplicate id "${e.id}"');
    }
    return _cache = list;
  }
}
