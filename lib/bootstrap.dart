import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logger/logger.dart';

// ─── App-wide logger ──────────────────────────────────────────
// Release: off. Debug: full output.
final appLog = Logger(
  // ProductionFilter so profile builds log too; release stays silent via Level.off.
  filter: ProductionFilter(),
  level: kReleaseMode ? Level.off : Level.debug,
  printer: PrettyPrinter(methodCount: 0, dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart),
);

/// Where caught errors that did not crash the app are reported. Point this at
/// Crashlytics (or Sentry) once the app has a backend; until then it only logs.
void Function(Object error, StackTrace? stack, String reason) nonFatalReporter =
    (error, stack, reason) => appLog.w('non-fatal: $reason', error: error, stackTrace: stack);

void reportNonFatal(Object error, StackTrace? stack, String reason) => nonFatalReporter(error, stack, reason);

/// Blocking setup that must finish before runApp.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    appLog.e('Flutter error', error: details.exception, stackTrace: details.stack);
    if (kDebugMode) FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    appLog.e('Uncaught error', error: error, stackTrace: stack);
    return true;
  };

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}
