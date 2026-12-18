import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'bootstrap.dart';
import 'core/storage/hive_service.dart';
import 'core/storage/prefs_service.dart';

Future<void> main() async {
  await bootstrap();

  // Storage is needed before the first frame (the saved training mode decides the first screen).
  final hiveService = HiveService();
  await hiveService.init();
  final prefsService = PrefsService(await SharedPreferences.getInstance());

  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hiveService),
        prefsServiceProvider.overrideWithValue(prefsService),
      ],
      child: const App(),
    ),
  );
}
