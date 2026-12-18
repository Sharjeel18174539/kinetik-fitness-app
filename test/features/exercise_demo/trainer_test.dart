import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetik/features/exercise_demo/data/datasources/motion_library.dart';
import 'package:kinetik/features/exercise_demo/domain/engine/pose_solver.dart';
import 'package:kinetik/features/exercise_demo/presentation/widgets/trainer_view.dart';
import 'package:kinetik/features/exercises/domain/entities/exercise.dart';

import '../../helpers/catalog.dart';

void main() {
  late List<Exercise> catalog;
  setUpAll(() async => catalog = await loadCatalog());

  test('every catalog exercise has its own animation', () {
    final missing = catalog.where((e) => MotionLibrary.byId(e.id) == null).map((e) => e.id).toList();
    expect(missing, isEmpty, reason: 'no motion for: $missing');
  });

  test('IK keeps bone lengths and bends the chosen way', () {
    const root = Offset(0, 0.49), target = Offset(0.02, 0.10);
    final knee = PoseSolver.joint(root, target, Body.thigh, Body.shin, ccw: true);
    expect((knee - root).distance, closeTo(Body.thigh, 1e-6));
    expect((target - knee).distance, closeTo(Body.shin, 1e-3));
    expect(knee.dx, greaterThan(0), reason: 'knees bend forward');
    final elbow = PoseSolver.joint(const Offset(0, 0.79), const Offset(0.1, 0.70), Body.upperArm, Body.forearm, ccw: false);
    expect(elbow.dx, lessThan(0.05), reason: 'elbows bend back');
  });

  test('out-of-reach targets are reached for, never stretched', () {
    final hand = PoseSolver.reach(const Offset(0, 0.79), const Offset(0, 2), Body.upperArm + Body.forearm);
    expect(hand.dy, closeTo(0.79 + 0.30, 1e-9));
  });

  test('every frame of every motion solves to finite joints above the floor', () {
    for (final id in MotionLibrary.ids) {
      final m = MotionLibrary.byId(id)!;
      for (var i = 0; i < 24; i++) {
        final s = PoseSolver.solve(PoseSolver.at(m, i / 24), m.view);
        for (final p in [s.head, s.kneeNear, s.kneeFar, s.elbowNear, s.elbowFar, s.handNear, s.handFar, s.toeNear, s.toeFar]) {
          expect(p.dx.isFinite && p.dy.isFinite, isTrue, reason: '$id frame $i');
          expect(p.dy, greaterThan(-0.05), reason: '$id frame $i goes through the floor');
        }
      }
    }
  });

  test('the loop is seamless: phase 1 is phase 0', () {
    final m = MotionLibrary.byId('squat')!;
    expect(PoseSolver.at(m, 1), PoseSolver.at(m, 0));
  });

  testWidgets('the trainer paints every motion without errors', (tester) async {
    for (final id in MotionLibrary.ids) {
      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(width: 200, height: 200, child: TrainerView(motion: MotionLibrary.byId(id)!, phase: 0.3)),
      ));
      expect(tester.takeException(), isNull, reason: id);
    }
  });

  testWidgets('a playing trainer animates and can be paused', (tester) async {
    final m = MotionLibrary.byId('jumping_jack')!;
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: 200, height: 200, child: TrainerView(motion: m))));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: 200, height: 200, child: TrainerView(motion: m, playing: false))));
    expect(tester.hasRunningAnimations, isFalse);
  });

  // Renders every motion at its key frames into build/trainer_sheet.png, to look at the poses.
  // Run with:  RENDER_SHEET=1 flutter test test/features/exercise_demo/trainer_test.dart
  testWidgets('contact sheet', (tester) async {
    final ids = MotionLibrary.ids.toList();
    const cell = 150.0, cols = 10;
    final frames = <(String, double)>[
      for (final id in ids)
        for (var k = 0; k < MotionLibrary.byId(id)!.keys.length.clamp(2, 4); k++) (id, k / MotionLibrary.byId(id)!.keys.length),
    ];
    final rows = (frames.length / cols).ceil();
    final key = GlobalKey();
    tester.view.physicalSize = Size(cols * cell, rows * cell);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: RepaintBoundary(
        key: key,
        child: Container(
          color: const Color(0xFF090A0F),
          child: Wrap(children: [
            for (final (id, phase) in frames)
              Container(
                width: cell,
                height: cell,
                decoration: BoxDecoration(border: Border.all(color: const Color(0x22FFFFFF))),
                child: TrainerView(motion: MotionLibrary.byId(id)!, phase: phase),
              ),
          ]),
        ),
      ),
    ));
    await tester.runAsync(() async {
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory('build').create(recursive: true);
      await File('build/trainer_sheet.png').writeAsBytes(bytes!.buffer.asUint8List());
      await File('build/trainer_sheet.txt').writeAsString([for (final (i, f) in frames.indexed) '${i ~/ cols},${i % cols}: ${f.$1} @ ${f.$2.toStringAsFixed(2)}'].join('\n'));
    });
  }, skip: Platform.environment['RENDER_SHEET'] != '1');
}
