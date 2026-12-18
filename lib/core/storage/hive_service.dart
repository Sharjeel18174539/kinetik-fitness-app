import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../bootstrap.dart';
import '../constants/storage_keys.dart';

/// Opens the Hive boxes and offers a TTL-aware JSON get/put.
/// Values are stored as JSON strings, so no Hive adapters are needed.
class HiveService {
  Box? _plansBox;
  Box? _historyBox;

  /// [path] is for tests (a temp folder); the app uses the platform's documents folder.
  Future<void> init({String? path}) async {
    path == null ? await Hive.initFlutter() : Hive.init(path);
    _plansBox = await _open(StorageKeys.plansBox);
    _historyBox = await _open(StorageKeys.historyBox);
  }

  /// A box that cannot be read must never keep the app from opening: it is started again,
  /// and if even that fails the launch runs on an in-memory box.
  Future<Box> _open(String name) async {
    try {
      return await Hive.openBox(name);
    } catch (e, st) {
      appLog.e('[hive] could not open "$name"', error: e, stackTrace: st);
      reportNonFatal(e, st, 'hive: could not open $name');
    }
    try {
      await Hive.deleteBoxFromDisk(name);
      return await Hive.openBox(name);
    } catch (e, st) {
      appLog.e('[hive] "$name" kept in memory for this launch', error: e, stackTrace: st);
      return Hive.openBox(name, bytes: Uint8List(0));
    }
  }

  // ─── GENERIC TTL-AWARE GET/PUT ───────────────────────────────

  Future<void> put(String key, Object? value, Box box, {Duration? ttl}) async {
    await box.put(key, jsonEncode(value));
    final ttlKey = '$key${StorageKeys.ttlSuffix}';
    if (ttl != null) {
      await box.put(ttlKey, DateTime.now().add(ttl).millisecondsSinceEpoch);
    } else {
      await box.delete(ttlKey);
    }
  }

  /// Returns null when missing, expired or unreadable.
  T? get<T>(String key, Box box, T Function(dynamic json) fromJson, {bool allowExpired = false}) {
    final raw = box.get(key);
    if (raw == null) return null;
    final expiryMs = box.get('$key${StorageKeys.ttlSuffix}') as int?;
    if (!allowExpired && expiryMs != null && DateTime.now().millisecondsSinceEpoch > expiryMs) {
      return null;
    }
    try {
      return fromJson(jsonDecode(raw as String));
    } catch (_) {
      return null;
    }
  }

  /// Every value in [box] that parses, skipping TTL markers and plain keys.
  List<T> all<T>(Box box, T Function(dynamic json) fromJson, {Set<String> skip = const {}}) {
    final out = <T>[];
    for (final key in box.keys) {
      final k = key.toString();
      if (k.endsWith(StorageKeys.ttlSuffix) || skip.contains(k)) continue;
      final v = get<T>(k, box, fromJson);
      if (v != null) out.add(v);
    }
    return out;
  }

  Future<void> delete(String key, Box box) async {
    await box.delete(key);
    await box.delete('$key${StorageKeys.ttlSuffix}');
  }

  // ─── BOX ACCESSORS ──────────────────────────────────────────

  Box get plansBox => _ensure(_plansBox);
  Box get historyBox => _ensure(_historyBox);

  Box _ensure(Box? b) {
    assert(b != null, 'Call HiveService.init() in main() before runApp');
    return b!;
  }
}

/// Overridden in main() with the initialised instance.
final hiveServiceProvider = Provider<HiveService>(
  (_) => throw UnimplementedError('hiveServiceProvider not overridden'),
);
