import 'dart:math' as math;
import 'dart:ui' show Offset;

import '../entities/pose.dart';

/// Body proportions in model units (a standing trainer is about 1.0 tall).
class Body {
  Body._();

  static const thigh = 0.23;
  static const shin = 0.23;
  static const upperArm = 0.15;
  static const forearm = 0.15;
  static const neck = 0.05;
  static const headRadius = 0.06;

  /// Half the shoulder and hip width, for the front view.
  static const shoulderHalf = 0.085;
  static const hipHalf = 0.055;
}

/// Every joint of one frame, solved.
class Skeleton {
  final Offset hipNear, hipFar, shoulderNear, shoulderFar, neckBase, head;
  final Offset kneeNear, kneeFar, ankleNear, ankleFar, toeNear, toeFar;
  final Offset elbowNear, elbowFar, handNear, handFar;

  /// Middle of the spine curve.
  final Offset spineControl;
  final Offset hip;

  const Skeleton({
    required this.hip,
    required this.hipNear,
    required this.hipFar,
    required this.shoulderNear,
    required this.shoulderFar,
    required this.neckBase,
    required this.head,
    required this.kneeNear,
    required this.kneeFar,
    required this.ankleNear,
    required this.ankleFar,
    required this.toeNear,
    required this.toeFar,
    required this.elbowNear,
    required this.elbowFar,
    required this.handNear,
    required this.handFar,
    required this.spineControl,
  });
}

/// Pose math: easing between keyframes and two-bone IK. Pure functions, unit-tested.
class PoseSolver {
  PoseSolver._();

  /// The pose at [phase] (0..1 through the loop). Keys are spread evenly and the loop
  /// returns to the first key, with smooth (cosine) easing so moves slow at each end.
  static Pose at(Motion m, double phase) {
    final keys = m.keys;
    if (keys.length == 1) return keys.first;
    final p = (phase % 1 + 1) % 1 * keys.length;
    final i = p.floor() % keys.length;
    final t = p - p.floor();
    final eased = 0.5 - 0.5 * math.cos(math.pi * t);
    return Pose.lerp(keys[i], keys[(i + 1) % keys.length], eased);
  }

  /// The middle joint of a two-bone limb from [root] toward [target].
  /// [ccw] picks the side the joint bends to (knees: counter-clockwise, elbows: clockwise,
  /// for a trainer facing right). An out-of-reach target is reached for in a straight line.
  static Offset joint(Offset root, Offset target, double l1, double l2, {required bool ccw}) {
    var v = target - root;
    var d = v.distance;
    if (d < 1e-6) {
      v = const Offset(0, -1);
      d = 1e-6;
    }
    final maxD = l1 + l2 - 1e-4;
    final minD = (l1 - l2).abs() + 1e-3;
    final dc = d.clamp(minD, maxD);
    final cosA = ((l1 * l1 + dc * dc - l2 * l2) / (2 * l1 * dc)).clamp(-1.0, 1.0);
    final a = math.acos(cosA) * (ccw ? 1 : -1);
    final u = v / d;
    final r = Offset(u.dx * math.cos(a) - u.dy * math.sin(a), u.dx * math.sin(a) + u.dy * math.cos(a));
    return root + r * l1;
  }

  /// End of a two-bone limb, pulled in to its reach.
  static Offset reach(Offset root, Offset target, double length) {
    final v = target - root;
    final d = v.distance;
    if (d <= length || d < 1e-6) return target;
    return root + v / d * length;
  }

  static Skeleton solve(Pose p, MotionView view) {
    final front = view == MotionView.front;
    final spine = p.shoulder - p.hip;
    final spineLen = spine.distance < 1e-6 ? 1e-6 : spine.distance;
    final up = spine / spineLen;
    // left of the spine direction, used to curve it
    final normal = Offset(-up.dy, up.dx);
    final spineControl = (p.hip + p.shoulder) / 2 + normal * p.spineBend;

    final side = front ? const Offset(1, 0) : Offset.zero;
    final hipNear = p.hip + side * Body.hipHalf;
    final hipFar = p.hip - side * Body.hipHalf;
    final shNear = p.shoulder + side * Body.shoulderHalf;
    final shFar = p.shoulder - side * Body.shoulderHalf;

    // the neck leaves the spine along its last part (the curve's end tangent)
    final tangent = p.shoulder - spineControl;
    final tLen = tangent.distance < 1e-6 ? 1.0 : tangent.distance;
    final headDir = _rotate(tangent / tLen, -p.headTilt * math.pi / 180);
    final neckTop = p.shoulder + headDir * Body.neck;
    final head = neckTop + headDir * Body.headRadius;

    // in the front view the far side is the mirror image, so it bends the other way
    final legL = Body.thigh + Body.shin;
    final armL = Body.upperArm + Body.forearm;
    final ankleNear = reach(hipNear, p.footNear, legL);
    final ankleFar = reach(hipFar, p.footFar, legL);
    final kneeNear = joint(hipNear, ankleNear, Body.thigh, Body.shin, ccw: true);
    final kneeFar = joint(hipFar, ankleFar, Body.thigh, Body.shin, ccw: !front);
    final handNear = reach(shNear, p.handNear, armL);
    final handFar = reach(shFar, p.handFar, armL);
    final elbowNear = joint(shNear, handNear, Body.upperArm, Body.forearm, ccw: false);
    final elbowFar = joint(shFar, handFar, Body.upperArm, Body.forearm, ccw: front);

    Offset toe(Offset knee, Offset ankle, {required bool mirror}) {
      if (front) return ankle + Offset(mirror ? -0.02 : 0.02, -0.01);
      final s = ankle - knee;
      final sl = s.distance < 1e-6 ? 1.0 : s.distance;
      // the foot points 90 degrees from the shin, toward the front of the body
      return ankle + _rotate(s / sl, math.pi / 2) * 0.075;
    }

    return Skeleton(
      hip: p.hip,
      hipNear: hipNear,
      hipFar: hipFar,
      shoulderNear: shNear,
      shoulderFar: shFar,
      neckBase: p.shoulder,
      head: head,
      kneeNear: kneeNear,
      kneeFar: kneeFar,
      ankleNear: ankleNear,
      ankleFar: ankleFar,
      toeNear: toe(kneeNear, ankleNear, mirror: false),
      toeFar: toe(kneeFar, ankleFar, mirror: true),
      elbowNear: elbowNear,
      elbowFar: elbowFar,
      handNear: handNear,
      handFar: handFar,
      spineControl: spineControl,
    );
  }

  static Offset _rotate(Offset v, double a) =>
      Offset(v.dx * math.cos(a) - v.dy * math.sin(a), v.dx * math.sin(a) + v.dy * math.cos(a));
}
