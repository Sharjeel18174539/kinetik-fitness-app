import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../bootstrap.dart';

/// Where bundled demo videos live: `assets/videos/<exercise id>.mp4`
const videoAssetDir = 'assets/videos/';

/// Exercise ids that have a bundled video, read once from the asset manifest.
final bundledVideosProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return {
      for (final a in manifest.listAssets())
        if (a.startsWith(videoAssetDir) && a.endsWith('.mp4')) a.substring(videoAssetDir.length, a.length - 4),
    };
  } catch (e, st) {
    appLog.w('[demo] asset manifest unreadable', error: e, stackTrace: st);
    return const {};
  }
});
