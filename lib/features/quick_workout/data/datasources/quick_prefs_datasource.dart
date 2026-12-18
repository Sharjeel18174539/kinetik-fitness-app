import '../../../../core/constants/storage_keys.dart';
import '../../../../core/storage/prefs_service.dart';

class QuickPrefsDatasource {
  final PrefsService _prefs;
  QuickPrefsDatasource(this._prefs);

  Map<String, dynamic>? read() => _prefs.getJson(StorageKeys.quickPrefs);

  Future<void> write(Map<String, dynamic> json) => _prefs.setJson(StorageKeys.quickPrefs, json);
}
