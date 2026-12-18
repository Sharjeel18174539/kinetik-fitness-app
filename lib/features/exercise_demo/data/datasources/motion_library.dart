import 'dart:ui' show Offset;

import '../../../exercises/domain/entities/exercise.dart';
import '../../domain/entities/pose.dart';

typedef _O = Offset;

/// Hand-keyed animations for every exercise in the catalog. Positions are in model
/// units (ground y = 0, standing height ~1.0, the trainer faces right in side view).
class MotionLibrary {
  MotionLibrary._();

  // ─── base poses ─────────────────────────────────────────────

  static const _stand = Pose(
    hip: _O(0, 0.49),
    shoulder: _O(0, 0.79),
    handNear: _O(0.03, 0.51),
    handFar: _O(-0.01, 0.51),
    footNear: _O(0.03, 0.03),
    footFar: _O(-0.02, 0.03),
  );

  static const _standFront = Pose(
    hip: _O(0, 0.49),
    shoulder: _O(0, 0.79),
    handNear: _O(0.11, 0.50),
    handFar: _O(-0.11, 0.50),
    footNear: _O(0.07, 0.03),
    footFar: _O(-0.07, 0.03),
  );

  /// Straight-arm plank on the hands, head right.
  static const _plankHigh = Pose(
    hip: _O(-0.03, 0.22),
    shoulder: _O(0.25, 0.32),
    handNear: _O(0.26, 0.02),
    handFar: _O(0.24, 0.02),
    footNear: _O(-0.47, 0.05),
    footFar: _O(-0.45, 0.05),
  );

  /// Lying on the back, head left, knees bent.
  static const _supine = Pose(
    hip: _O(0.02, 0.07),
    shoulder: _O(-0.28, 0.07),
    // arms long on the floor (a short reach would bend the elbow down through it)
    handNear: _O(0.0, 0.035),
    handFar: _O(-0.02, 0.035),
    footNear: _O(0.30, 0.03),
    footFar: _O(0.28, 0.03),
  );

  /// Lying on the front, head right.
  static const _prone = Pose(
    hip: _O(0, 0.06),
    shoulder: _O(0.30, 0.06),
    handNear: _O(0.58, 0.05),
    handFar: _O(0.56, 0.05),
    footNear: _O(-0.46, 0.04),
    footFar: _O(-0.44, 0.04),
  );

  /// Hands and knees.
  static const _quadruped = Pose(
    hip: _O(-0.02, 0.28),
    shoulder: _O(0.28, 0.30),
    handNear: _O(0.29, 0.02),
    handFar: _O(0.27, 0.02),
    footNear: _O(-0.26, 0.03),
    footFar: _O(-0.24, 0.03),
  );

  static const _mat = Prop(PropKind.mat, _O(-0.6, 0), _O(0.65, 0));

  /// Breathing: a held pose rising and settling a little.
  static List<Pose> _breathe(Pose p, [double amount = 0.006]) => [p, p.copyWith(hip: p.hip + _O(0, amount), shoulder: p.shoulder + _O(0, amount * 1.4))];

  /// Alternates near and far limbs: the second key mirrors the first.
  static Pose _swapLegs(Pose p) => p.copyWith(footNear: p.footFar, footFar: p.footNear);
  static Pose _swapArms(Pose p) => p.copyWith(handNear: p.handFar, handFar: p.handNear);

  // ─── motions ───────────────────────────────────────────────

  static final _squatBottom = _stand.copyWith(hip: const _O(-0.17, 0.27), shoulder: const _O(0.0, 0.53));

  static final Map<String, Motion> _byId = {
    'idle': Motion(id: 'idle', keys: _breathe(_stand), seconds: 3, hold: true),

    // legs
    'squat': Motion(id: 'squat', keys: [
      _stand.hands(const _O(0.08, 0.53)),
      _squatBottom.hands(const _O(0.30, 0.52)),
    ]),
    'goblet_squat': Motion(id: 'goblet_squat', scene: const [Prop(PropKind.kettlebell)], keys: [
      _stand.hands(const _O(0.13, 0.66)),
      _squatBottom.hands(const _O(0.15, 0.44)),
    ]),
    'back_squat': Motion(id: 'back_squat', seconds: 2.8, scene: const [Prop(PropKind.barbell)], keys: [
      _stand.hands(const _O(0.03, 0.80)),
      _squatBottom.copyWith(shoulder: const _O(0.02, 0.54)).hands(const _O(0.05, 0.55)),
    ]),
    'wall_sit': Motion(id: 'wall_sit', hold: true, scene: const [Prop(PropKind.wall, _O(-0.26, 0))], keys: _breathe(const Pose(
      hip: _O(-0.20, 0.27),
      shoulder: _O(-0.20, 0.57),
      handNear: _O(0.02, 0.29),
      handFar: _O(0.0, 0.29),
      footNear: _O(0.04, 0.03),
      footFar: _O(0.01, 0.03),
    ))),
    'reverse_lunge': Motion(id: 'reverse_lunge', seconds: 2.6, keys: [
      _stand.hands(const _O(0.04, 0.52)),
      const Pose(
        hip: _O(-0.06, 0.30),
        shoulder: _O(-0.05, 0.60),
        handNear: _O(0.0, 0.33),
        handFar: _O(-0.03, 0.33),
        footNear: _O(0.12, 0.03),
        footFar: _O(-0.38, 0.03),
      ),
    ]),
    'calf_raise': Motion(id: 'calf_raise', seconds: 1.8, keys: [_stand, _stand.shift(const _O(0, 0.05)).feet(const _O(0.03, 0.08))]),
    'leg_press': Motion(id: 'leg_press', seconds: 2.6, scene: const [Prop(PropKind.inclineBench, _O(-0.45, 0.22), _O(-0.1, 0.30)), Prop(PropKind.pad, _O(0.36, 0.55))], keys: [
      const Pose(hip: _O(-0.10, 0.30), shoulder: _O(-0.38, 0.45), handNear: _O(-0.06, 0.28), handFar: _O(-0.08, 0.28), footNear: _O(0.12, 0.40), footFar: _O(0.10, 0.40)),
      const Pose(hip: _O(-0.10, 0.30), shoulder: _O(-0.38, 0.45), handNear: _O(-0.06, 0.28), handFar: _O(-0.08, 0.28), footNear: _O(0.30, 0.56), footFar: _O(0.28, 0.56)),
    ]),
    'leg_curl': Motion(id: 'leg_curl', scene: const [Prop(PropKind.bench, _O(-0.35, 0.28), _O(0.40, 0.28))], keys: [
      const Pose(hip: _O(0, 0.33), shoulder: _O(0.30, 0.35), handNear: _O(0.38, 0.29), handFar: _O(0.36, 0.29), footNear: _O(-0.45, 0.34), footFar: _O(-0.43, 0.34)),
      const Pose(hip: _O(0, 0.33), shoulder: _O(0.30, 0.35), handNear: _O(0.38, 0.29), handFar: _O(0.36, 0.29), footNear: _O(-0.12, 0.56), footFar: _O(-0.10, 0.56)),
    ]),
    'leg_extension': Motion(id: 'leg_extension', scene: const [Prop(PropKind.bench, _O(-0.12, 0.36), _O(0.12, 0.36))], keys: [
      const Pose(hip: _O(0, 0.40), shoulder: _O(-0.03, 0.70), handNear: _O(0.0, 0.38), handFar: _O(-0.02, 0.38), footNear: _O(0.12, 0.12), footFar: _O(0.10, 0.12)),
      const Pose(hip: _O(0, 0.40), shoulder: _O(-0.03, 0.70), handNear: _O(0.0, 0.38), handFar: _O(-0.02, 0.38), footNear: _O(0.45, 0.36), footFar: _O(0.43, 0.36)),
    ]),

    // hinge
    'deadlift': Motion(id: 'deadlift', seconds: 3, scene: const [Prop(PropKind.barbell)], keys: [
      _stand.hands(const _O(0.05, 0.50)),
      _stand.copyWith(hip: const _O(-0.18, 0.37), shoulder: const _O(0.08, 0.52)).hands(const _O(0.07, 0.12)),
    ]),
    'db_rdl': Motion(id: 'db_rdl', seconds: 3, scene: const [Prop(PropKind.dumbbells)], keys: [
      _stand.hands(const _O(0.05, 0.50)),
      _stand.copyWith(hip: const _O(-0.15, 0.45), shoulder: const _O(0.13, 0.57)).hands(const _O(0.10, 0.28)),
    ]),
    'kb_swing': Motion(id: 'kb_swing', seconds: 1.6, scene: const [Prop(PropKind.kettlebell)], keys: [
      _stand.copyWith(hip: const _O(-0.14, 0.43), shoulder: const _O(0.12, 0.59)).hands(const _O(-0.04, 0.32)).feet(const _O(0.06, 0.03), const _O(-0.04, 0.03)),
      _stand.hands(const _O(0.32, 0.76)).feet(const _O(0.06, 0.03), const _O(-0.04, 0.03)),
    ]),
    'glute_bridge': Motion(id: 'glute_bridge', scene: const [_mat], keys: [
      _supine,
      _supine.copyWith(hip: const _O(0.02, 0.25)),
    ]),
    'hip_thrust': Motion(id: 'hip_thrust', seconds: 2.6, scene: const [Prop(PropKind.bench, _O(-0.55, 0.27), _O(-0.25, 0.27)), Prop(PropKind.barbell)], keys: [
      const Pose(hip: _O(0.0, 0.12), shoulder: _O(-0.28, 0.30), handNear: _O(0.02, 0.16), handFar: _O(0.0, 0.16), footNear: _O(0.30, 0.03), footFar: _O(0.28, 0.03)),
      const Pose(hip: _O(0.02, 0.33), shoulder: _O(-0.28, 0.31), handNear: _O(0.03, 0.37), handFar: _O(0.01, 0.37), footNear: _O(0.30, 0.03), footFar: _O(0.28, 0.03)),
    ]),

    // push
    'push_up': Motion(id: 'push_up', scene: const [_mat], keys: [
      _plankHigh,
      _plankHigh.copyWith(hip: const _O(-0.03, 0.10), shoulder: const _O(0.27, 0.13)),
    ]),
    'knee_push_up': Motion(id: 'knee_push_up', scene: const [_mat], keys: [
      const Pose(hip: _O(0.0, 0.23), shoulder: _O(0.27, 0.33), handNear: _O(0.28, 0.02), handFar: _O(0.26, 0.02), footNear: _O(-0.34, 0.14), footFar: _O(-0.32, 0.14)),
      const Pose(hip: _O(0.0, 0.12), shoulder: _O(0.29, 0.13), handNear: _O(0.28, 0.02), handFar: _O(0.26, 0.02), footNear: _O(-0.34, 0.14), footFar: _O(-0.32, 0.14)),
    ]),
    'bench_dip': Motion(id: 'bench_dip', scene: const [Prop(PropKind.bench, _O(-0.40, 0.30), _O(-0.08, 0.30))], keys: [
      const Pose(hip: _O(-0.04, 0.33), shoulder: _O(-0.10, 0.62), handNear: _O(-0.12, 0.31), handFar: _O(-0.14, 0.31), footNear: _O(0.36, 0.03), footFar: _O(0.34, 0.03)),
      const Pose(hip: _O(-0.03, 0.17), shoulder: _O(-0.08, 0.46), handNear: _O(-0.12, 0.31), handFar: _O(-0.14, 0.31), footNear: _O(0.36, 0.03), footFar: _O(0.34, 0.03)),
    ]),
    'bench_press': _benchPress('bench_press', PropKind.barbell),
    'db_bench': _benchPress('db_bench', PropKind.dumbbells),
    'incline_db_press': Motion(id: 'incline_db_press', scene: const [Prop(PropKind.inclineBench, _O(0.12, 0.30), _O(-0.30, 0.55)), Prop(PropKind.dumbbells)], keys: [
      const Pose(hip: _O(0.06, 0.34), shoulder: _O(-0.20, 0.52), handNear: _O(-0.16, 0.83), handFar: _O(-0.18, 0.83), footNear: _O(0.34, 0.03), footFar: _O(0.32, 0.03)),
      const Pose(hip: _O(0.06, 0.34), shoulder: _O(-0.20, 0.52), handNear: _O(-0.15, 0.58), handFar: _O(-0.17, 0.58), footNear: _O(0.34, 0.03), footFar: _O(0.32, 0.03)),
    ]),
    'db_fly': Motion(id: 'db_fly', seconds: 2.8, scene: const [Prop(PropKind.bench, _O(-0.45, 0.30), _O(0.20, 0.30)), Prop(PropKind.dumbbells)], keys: [
      _benchTop.hands(const _O(-0.19, 0.66)),
      _benchTop.hands(const _O(-0.10, 0.40), const _O(-0.30, 0.40)),
    ]),
    'pec_deck': _frontHug('pec_deck', const []),
    'cable_fly': _frontHug('cable_fly', const [Prop(PropKind.cable, _O(0.55, 1.05))]),
    'db_shoulder_press': _overheadPress('db_shoulder_press', PropKind.dumbbells),
    'overhead_press': _overheadPress('overhead_press', PropKind.barbell),
    'lateral_raise': Motion(id: 'lateral_raise', view: MotionView.front, scene: const [Prop(PropKind.dumbbells)], keys: [
      _standFront.hands(const _O(0.13, 0.52), const _O(-0.13, 0.52)),
      _standFront.hands(const _O(0.38, 0.78), const _O(-0.38, 0.78)),
    ]),
    'overhead_extension': Motion(id: 'overhead_extension', scene: const [Prop(PropKind.dumbbells)], keys: [
      _stand.hands(const _O(0.02, 1.08)),
      _stand.hands(const _O(-0.10, 0.80)),
    ]),
    'triceps_pushdown': Motion(id: 'triceps_pushdown', scene: const [Prop(PropKind.cable, _O(0.18, 1.15))], keys: [
      _stand.hands(const _O(0.17, 0.68)),
      _stand.hands(const _O(0.10, 0.48)),
    ]),

    // pull
    'pull_up': Motion(id: 'pull_up', seconds: 2.8, scene: const [Prop(PropKind.pullUpBar, _O(0, 1.12))], keys: [
      const Pose(hip: _O(0, 0.54), shoulder: _O(0, 0.84), handNear: _O(0.06, 1.12), handFar: _O(0.04, 1.12), footNear: _O(-0.06, 0.11), footFar: _O(-0.08, 0.11)),
      const Pose(hip: _O(0, 0.75), shoulder: _O(0.01, 1.04), handNear: _O(0.06, 1.12), handFar: _O(0.04, 1.12), footNear: _O(-0.07, 0.32), footFar: _O(-0.09, 0.32), headTilt: -10),
    ]),
    'lat_pulldown': Motion(id: 'lat_pulldown', scene: const [Prop(PropKind.bench, _O(-0.12, 0.27), _O(0.12, 0.27)), Prop(PropKind.cable, _O(0.05, 1.25))], keys: [
      const Pose(hip: _O(0, 0.31), shoulder: _O(0.02, 0.61), handNear: _O(0.07, 1.02), handFar: _O(0.05, 1.02), footNear: _O(0.28, 0.03), footFar: _O(0.26, 0.03)),
      const Pose(hip: _O(0, 0.31), shoulder: _O(-0.01, 0.61), handNear: _O(0.08, 0.68), handFar: _O(0.06, 0.68), footNear: _O(0.28, 0.03), footFar: _O(0.26, 0.03), headTilt: -8),
    ]),
    'cable_row': Motion(id: 'cable_row', scene: const [Prop(PropKind.bench, _O(-0.30, 0.20), _O(0.05, 0.20)), Prop(PropKind.cable, _O(0.70, 0.40)), Prop(PropKind.pad, _O(0.40, 0.12))], keys: [
      const Pose(hip: _O(-0.10, 0.24), shoulder: _O(0.02, 0.51), handNear: _O(0.32, 0.38), handFar: _O(0.30, 0.38), footNear: _O(0.37, 0.12), footFar: _O(0.35, 0.12)),
      const Pose(hip: _O(-0.10, 0.24), shoulder: _O(-0.06, 0.54), handNear: _O(0.04, 0.37), handFar: _O(0.02, 0.37), footNear: _O(0.37, 0.12), footFar: _O(0.35, 0.12)),
    ]),
    'db_row': Motion(id: 'db_row', scene: const [Prop(PropKind.bench, _O(0.10, 0.34), _O(0.45, 0.34)), Prop(PropKind.dumbbells)], keys: [
      const Pose(hip: _O(-0.12, 0.50), shoulder: _O(0.17, 0.55), handNear: _O(0.16, 0.26), handFar: _O(0.24, 0.35), footNear: _O(-0.02, 0.03), footFar: _O(-0.22, 0.03)),
      const Pose(hip: _O(-0.12, 0.50), shoulder: _O(0.17, 0.56), handNear: _O(0.01, 0.46), handFar: _O(0.24, 0.35), footNear: _O(-0.02, 0.03), footFar: _O(-0.22, 0.03)),
    ]),
    'barbell_row': Motion(id: 'barbell_row', scene: const [Prop(PropKind.barbell)], keys: [
      _stand.copyWith(hip: const _O(-0.14, 0.45), shoulder: const _O(0.10, 0.63)).hands(const _O(0.13, 0.35)),
      _stand.copyWith(hip: const _O(-0.14, 0.45), shoulder: const _O(0.10, 0.64)).hands(const _O(0.02, 0.48)),
    ]),
    'superman': Motion(id: 'superman', hold: true, scene: const [_mat], keys: [
      _prone,
      _prone.copyWith(shoulder: const _O(0.30, 0.11), handNear: const _O(0.58, 0.17), handFar: const _O(0.56, 0.17), footNear: const _O(-0.45, 0.13), footFar: const _O(-0.43, 0.13), headTilt: -10),
    ]),
    'face_pull': Motion(id: 'face_pull', scene: const [Prop(PropKind.cable, _O(0.75, 0.88))], keys: [
      _stand.hands(const _O(0.40, 0.82)),
      _stand.hands(const _O(0.10, 0.92)),
    ]),
    'band_pull_apart': Motion(id: 'band_pull_apart', view: MotionView.front, scene: const [Prop(PropKind.band)], keys: [
      _standFront.hands(const _O(0.10, 0.78), const _O(-0.10, 0.78)),
      _standFront.hands(const _O(0.40, 0.79), const _O(-0.40, 0.79)),
    ]),

    // arms
    'bicep_curl': _curl('bicep_curl'),
    'hammer_curl': _curl('hammer_curl'),

    // core
    'plank': Motion(id: 'plank', hold: true, scene: const [_mat], keys: _breathe(const Pose(
      hip: _O(-0.03, 0.17),
      shoulder: _O(0.25, 0.17),
      handNear: _O(0.40, 0.02),
      handFar: _O(0.38, 0.02),
      footNear: _O(-0.48, 0.05),
      footFar: _O(-0.46, 0.05),
    ))),
    'side_plank': Motion(id: 'side_plank', hold: true, scene: const [_mat], keys: _breathe(const Pose(
      hip: _O(-0.03, 0.21),
      shoulder: _O(0.25, 0.25),
      handNear: _O(0.40, 0.02),
      handFar: _O(0.26, 0.55),
      footNear: _O(-0.48, 0.05),
      footFar: _O(-0.46, 0.08),
    ))),
    'crunch': Motion(id: 'crunch', scene: const [_mat], keys: [
      _supine.hands(const _O(-0.36, 0.12)),
      _supine.copyWith(shoulder: const _O(-0.25, 0.18), spineBend: -0.03, headTilt: 15).hands(const _O(-0.31, 0.25)),
    ]),
    'bicycle': Motion(id: 'bicycle', seconds: 1.8, scene: const [_mat], keys: [
      _supine.copyWith(shoulder: const _O(-0.25, 0.17), spineBend: -0.03, headTilt: 15, footNear: const _O(0.12, 0.30), footFar: const _O(0.42, 0.16)).hands(const _O(-0.31, 0.24)),
      _supine.copyWith(shoulder: const _O(-0.25, 0.17), spineBend: -0.03, headTilt: 15, footNear: const _O(0.42, 0.16), footFar: const _O(0.12, 0.30)).hands(const _O(-0.31, 0.24)),
    ]),
    'leg_raise': Motion(id: 'leg_raise', seconds: 2.8, scene: const [_mat], keys: [
      _supine.feet(const _O(0.47, 0.06)),
      _supine.feet(const _O(0.08, 0.50)),
    ]),

    // cardio
    'jumping_jack': Motion(id: 'jumping_jack', view: MotionView.front, seconds: 1.0, keys: [
      _standFront,
      _standFront.copyWith(hip: const _O(0, 0.50), shoulder: const _O(0, 0.80)).feet(const _O(0.21, 0.03), const _O(-0.21, 0.03)).hands(const _O(0.13, 1.06), const _O(-0.13, 1.06)),
    ]),
    'step_jack': Motion(id: 'step_jack', view: MotionView.front, seconds: 2.0, keys: [
      _standFront,
      _standFront.feet(const _O(0.22, 0.03), const _O(-0.07, 0.03)).hands(const _O(0.14, 1.05), const _O(-0.14, 1.05)),
      _standFront,
      _standFront.feet(const _O(0.07, 0.03), const _O(-0.22, 0.03)).hands(const _O(0.14, 1.05), const _O(-0.14, 1.05)),
    ]),
    'high_knees': Motion(id: 'high_knees', seconds: 0.9, keys: [
      _highKnee,
      _swapArms(_swapLegs(_highKnee)),
    ]),
    'mountain_climber': Motion(id: 'mountain_climber', seconds: 0.9, scene: const [_mat], keys: [
      _plankHigh.feet(const _O(0.0, 0.12), const _O(-0.45, 0.05)),
      _plankHigh.feet(const _O(-0.47, 0.05), const _O(-0.02, 0.12)),
    ]),
    'burpee': Motion(id: 'burpee', seconds: 3.2, keys: [
      _stand,
      _squatBottom.copyWith(shoulder: const _O(0.10, 0.45)).hands(const _O(0.24, 0.02)),
      _plankHigh,
      _squatBottom.copyWith(shoulder: const _O(0.10, 0.45)).hands(const _O(0.24, 0.02)),
      _stand.shift(const _O(0, 0.10)).hands(const _O(0.06, 1.18)),
    ]),
    'inchworm': Motion(id: 'inchworm', seconds: 4.4, keys: [
      _stand,
      _stand.copyWith(hip: const _O(-0.06, 0.48), shoulder: const _O(0.10, 0.22), headTilt: 20).hands(const _O(0.20, 0.02)),
      _plankHigh.copyWith(footNear: const _O(-0.20, 0.04), footFar: const _O(-0.18, 0.04)).shift(const _O(0.26, 0)),
      _stand.copyWith(hip: const _O(-0.06, 0.48), shoulder: const _O(0.10, 0.22), headTilt: 20).hands(const _O(0.20, 0.02)),
    ]),

    // mobility
    'arm_circles': Motion(id: 'arm_circles', view: MotionView.front, seconds: 1.6, keys: [
      _standFront.hands(const _O(0.39, 0.84), const _O(-0.39, 0.84)),
      _standFront.hands(const _O(0.42, 0.79), const _O(-0.42, 0.79)),
      _standFront.hands(const _O(0.39, 0.74), const _O(-0.39, 0.74)),
      _standFront.hands(const _O(0.35, 0.79), const _O(-0.35, 0.79)),
    ]),
    'cat_cow': Motion(id: 'cat_cow', seconds: 4, scene: const [_mat], keys: [
      _quadruped.copyWith(hip: const _O(-0.02, 0.30), shoulder: const _O(0.28, 0.32), spineBend: 0.05, headTilt: 35),
      _quadruped.copyWith(hip: const _O(-0.02, 0.27), shoulder: const _O(0.28, 0.28), spineBend: -0.04, headTilt: -30),
    ]),
    'child_pose': Motion(id: 'child_pose', hold: true, scene: const [_mat], keys: _breathe(const Pose(
      // sitting back on the heels: ankles just under the hips puts the knees on the floor in front
      hip: _O(-0.20, 0.11),
      shoulder: _O(0.07, 0.07),
      handNear: _O(0.36, 0.02),
      handFar: _O(0.34, 0.02),
      footNear: _O(-0.20, 0.03),
      footFar: _O(-0.18, 0.03),
      headTilt: 20,
      spineBend: 0.04,
    ), 0.01)),
    'hip_opener': Motion(id: 'hip_opener', seconds: 4, scene: const [_mat], keys: [
      const Pose(hip: _O(-0.10, 0.22), shoulder: _O(0.14, 0.40), handNear: _O(0.13, 0.06), handFar: _O(0.20, 0.02), footNear: _O(0.20, 0.03), footFar: _O(-0.46, 0.05)),
      const Pose(hip: _O(-0.10, 0.23), shoulder: _O(0.12, 0.44), handNear: _O(0.14, 0.82), handFar: _O(0.20, 0.02), footNear: _O(0.20, 0.03), footFar: _O(-0.46, 0.05), headTilt: -25),
    ]),
    'hamstring_stretch': Motion(id: 'hamstring_stretch', seconds: 4, keys: [
      _stand.hands(const _O(0.05, 0.50)),
      _stand.copyWith(hip: const _O(-0.07, 0.49), shoulder: const _O(0.17, 0.32), headTilt: 15).hands(const _O(0.12, 0.10)),
    ]),
    'full_body_stretch': Motion(id: 'full_body_stretch', view: MotionView.front, seconds: 5, keys: [
      _standFront.hands(const _O(0.08, 1.10), const _O(-0.08, 1.10)),
      _standFront.copyWith(shoulder: const _O(-0.08, 0.78)).hands(const _O(-0.12, 1.04), const _O(-0.28, 0.98)),
      _standFront.hands(const _O(0.08, 1.10), const _O(-0.08, 1.10)),
      _standFront.copyWith(shoulder: const _O(0.08, 0.78)).hands(const _O(0.28, 0.98), const _O(0.12, 1.04)),
    ]),
  };

  static const _highKnee = Pose(
    hip: _O(0, 0.51),
    shoulder: _O(0.02, 0.81),
    handNear: _O(-0.13, 0.62),
    handFar: _O(0.16, 0.66),
    footNear: _O(0.20, 0.29),
    footFar: _O(0.0, 0.05),
  );

  /// Lying on a flat bench, head left.
  static const _benchTop = Pose(
    hip: _O(0.08, 0.35),
    shoulder: _O(-0.20, 0.35),
    handNear: _O(-0.19, 0.65),
    handFar: _O(-0.21, 0.65),
    footNear: _O(0.32, 0.03),
    footFar: _O(0.30, 0.03),
  );

  static Motion _benchPress(String id, PropKind weight) => Motion(id: id, seconds: 2.6, scene: [const Prop(PropKind.bench, _O(-0.45, 0.30), _O(0.20, 0.30)), Prop(weight)], keys: [
        _benchTop,
        _benchTop.hands(const _O(-0.15, 0.42)),
      ]);

  static Motion _overheadPress(String id, PropKind weight) => Motion(id: id, scene: [Prop(weight)], keys: [
        _stand.hands(const _O(0.07, 0.82)),
        _stand.hands(const _O(0.03, 1.09)),
      ]);

  static Motion _curl(String id) => Motion(id: id, scene: const [Prop(PropKind.dumbbells)], keys: [
        _stand.hands(const _O(0.05, 0.52)),
        _stand.hands(const _O(0.12, 0.76)),
      ]);

  static Motion _frontHug(String id, List<Prop> extra) => Motion(id: id, view: MotionView.front, scene: extra, keys: [
        _standFront.hands(const _O(0.42, 0.80), const _O(-0.42, 0.80)),
        _standFront.hands(const _O(0.05, 0.78), const _O(-0.05, 0.78)),
      ]);

  /// Ids of every motion, for tests and previews.
  static Iterable<String> get ids => _byId.keys;

  static Motion? byId(String id) => _byId[id];

  /// The motion for an exercise: its own when keyed, else one for its muscle group.
  static Motion forExercise(Exercise e) =>
      _byId[e.id] ??
      switch (e.group) {
        MuscleGroup.legs || MuscleGroup.glutes => _byId['squat']!,
        MuscleGroup.chest => _byId['push_up']!,
        MuscleGroup.back => _byId['barbell_row']!,
        MuscleGroup.shoulders => _byId['db_shoulder_press']!,
        MuscleGroup.arms => _byId['bicep_curl']!,
        MuscleGroup.core => _byId['plank']!,
        MuscleGroup.cardio => _byId['jumping_jack']!,
        MuscleGroup.mobility => _byId['hamstring_stretch']!,
        MuscleGroup.fullBody => _byId['burpee']!,
      };
}
