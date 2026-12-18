import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetik/features/exercise_demo/data/datasources/motion_library.dart';
import 'package:kinetik/features/exercise_demo/presentation/widgets/trainer_view.dart';

/// Writes the frames of some motions to build/demo_frames/ so they can be turned into GIF previews.
/// Run with:  RENDER_FRAMES=1 flutter test test/features/exercise_demo/render_frames_test.dart
/// Optional:  RENDER_IDS=squat,push_up  (default: a sample)
void main() {
  testWidgets('render demo frames', (tester) async {
    final ids = (Platform.environment['RENDER_IDS'] ?? 'squat,push_up,jumping_jack,bench_press,pull_up,glute_bridge,lateral_raise,mountain_climber,deadlift,plank')
        .split(',')
        .where((id) => MotionLibrary.byId(id) != null)
        .toList();
    const size = 360.0, fps = 20;
    final key = GlobalKey();
    tester.view.physicalSize = const Size(size, size);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final out = Directory('build/demo_frames');
    if (out.existsSync()) out.deleteSync(recursive: true);
    out.createSync(recursive: true);

    for (final id in ids) {
      final m = MotionLibrary.byId(id)!;
      final count = (m.seconds * fps).round();
      for (var f = 0; f < count; f++) {
        await tester.pumpWidget(Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: key,
            child: Container(color: const Color(0xFF090A0F), child: TrainerView(motion: m, phase: f / count)),
          ),
        ));
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('${out.path}/${id}_${f.toString().padLeft(3, '0')}.png').writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
    }
  }, skip: Platform.environment['RENDER_FRAMES'] != '1', timeout: const Timeout(Duration(minutes: 10)));
}
