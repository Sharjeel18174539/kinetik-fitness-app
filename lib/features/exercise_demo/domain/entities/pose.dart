import 'dart:ui' show Offset;

import 'package:equatable/equatable.dart';

/// Side view: the trainer faces right (+x). Front view: x is left/right of the body.
enum MotionView { side, front }

/// One frame of the trainer, in model units: the ground is y = 0, y grows upward,
/// a standing trainer is about 1.0 tall. Elbows and knees are not stored; they are
/// solved from where the hands and feet are (two-bone IK), so poses stay valid.
class Pose extends Equatable {
  final Offset hip;

  /// Base of the neck.
  final Offset shoulder;
  final Offset handNear, handFar;
  final Offset footNear, footFar;

  /// Extra head angle in degrees (positive = chin toward chest).
  final double headTilt;

  /// How far the spine curves away from a straight line (cat-cow, crunch), model units.
  final double spineBend;

  const Pose({
    required this.hip,
    required this.shoulder,
    required this.handNear,
    required this.handFar,
    required this.footNear,
    required this.footFar,
    this.headTilt = 0,
    this.spineBend = 0,
  });

  Pose copyWith({Offset? hip, Offset? shoulder, Offset? handNear, Offset? handFar, Offset? footNear, Offset? footFar, double? headTilt, double? spineBend}) => Pose(
        hip: hip ?? this.hip,
        shoulder: shoulder ?? this.shoulder,
        handNear: handNear ?? this.handNear,
        handFar: handFar ?? this.handFar,
        footNear: footNear ?? this.footNear,
        footFar: footFar ?? this.footFar,
        headTilt: headTilt ?? this.headTilt,
        spineBend: spineBend ?? this.spineBend,
      );

  /// Both hands at [p] (offset a little for the far one, so both stay visible).
  Pose hands(Offset near, [Offset? far]) => copyWith(handNear: near, handFar: far ?? near + const Offset(-0.02, 0));
  Pose feet(Offset near, [Offset? far]) => copyWith(footNear: near, footFar: far ?? near + const Offset(-0.03, 0));

  /// The whole body moved by [d].
  Pose shift(Offset d) => Pose(
        hip: hip + d,
        shoulder: shoulder + d,
        handNear: handNear + d,
        handFar: handFar + d,
        footNear: footNear + d,
        footFar: footFar + d,
        headTilt: headTilt,
        spineBend: spineBend,
      );

  static Pose lerp(Pose a, Pose b, double t) => Pose(
        hip: Offset.lerp(a.hip, b.hip, t)!,
        shoulder: Offset.lerp(a.shoulder, b.shoulder, t)!,
        handNear: Offset.lerp(a.handNear, b.handNear, t)!,
        handFar: Offset.lerp(a.handFar, b.handFar, t)!,
        footNear: Offset.lerp(a.footNear, b.footNear, t)!,
        footFar: Offset.lerp(a.footFar, b.footFar, t)!,
        headTilt: a.headTilt + (b.headTilt - a.headTilt) * t,
        spineBend: a.spineBend + (b.spineBend - a.spineBend) * t,
      );

  @override
  List<Object?> get props => [hip, shoulder, handNear, handFar, footNear, footFar, headTilt, spineBend];
}

enum PropKind {
  /// Floor mat under the trainer.
  mat,

  /// Flat bench: [Prop.a] = left end at seat height, [Prop.b] = right end.
  bench,

  /// A bench from [Prop.a] (low end) to [Prop.b] (high end).
  inclineBench,

  /// Pull-up bar at height [Prop.a].dy.
  pullUpBar,

  /// A wall at x = [Prop.a].dx.
  wall,

  /// Cable from the hands to the anchor [Prop.a].
  cable,

  /// Held at the hands.
  dumbbells,
  barbell,
  kettlebell,

  /// Elastic band between the hands.
  band,

  /// A foot platform or pad at [Prop.a] (leg press, leg curl).
  pad,
}

class Prop extends Equatable {
  final PropKind kind;
  final Offset a;
  final Offset b;
  const Prop(this.kind, [this.a = Offset.zero, this.b = Offset.zero]);

  @override
  List<Object?> get props => [kind, a, b];
}

/// A looping exercise animation: poses spread evenly over [seconds], eased between.
class Motion extends Equatable {
  final String id;
  final List<Pose> keys;
  final double seconds;
  final MotionView view;
  final List<Prop> scene;

  /// A held position (plank, wall sit): the keys only breathe, so the loop is gentle.
  final bool hold;

  const Motion({required this.id, required this.keys, this.seconds = 2.4, this.view = MotionView.side, this.scene = const [], this.hold = false});

  @override
  List<Object?> get props => [id, keys, seconds, view, scene, hold];
}
