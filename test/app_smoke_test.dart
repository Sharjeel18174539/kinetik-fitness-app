import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:kinetik/app.dart';
import 'package:kinetik/core/storage/hive_service.dart';
import 'package:kinetik/core/storage/prefs_service.dart';
import 'package:kinetik/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:kinetik/features/exercises/data/datasources/exercise_catalog_datasource.dart';
import 'package:kinetik/features/exercises/data/repositories/exercise_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory dir;
  late HiveService hive;
  late String catalogJson;

  // read with real IO once; inside the widget test the catalog then loads without waiting on the disk
  setUpAll(() async => catalogJson = await File(ExerciseCatalogDatasource.assetPath).readAsString());

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('kinetik_test');
    hive = HiveService();
    await hive.init(path: dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Future<void> pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final sp = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hive),
        prefsServiceProvider.overrideWithValue(PrefsService(sp)),
        exerciseRepositoryProvider.overrideWithValue(ExerciseRepositoryImpl(ExerciseCatalogDatasource(load: () async => catalogJson))),
      ],
      child: const App(),
    ));
  }

  testWidgets('first launch asks how to train, and "just work out" opens the quick home', (tester) async {
    await tester.runAsync(() => pumpApp(tester, {}));
    await tester.pumpAndSettle();
    expect(find.text('How do you want\nto train?'), findsOneWidget);

    await tester.tap(find.text('Start training now'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.text('Ready to move?'), findsOneWidget);
    expect(find.text('Start workout'), findsOneWidget);
  });

  testWidgets('someone who chose a plan opens on "My plan"', (tester) async {
    await tester.runAsync(() => pumpApp(tester, {'training_mode': 'plan'}));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(find.text('Build your own plan'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
