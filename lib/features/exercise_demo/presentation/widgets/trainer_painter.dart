import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../domain/engine/pose_solver.dart';
import '../../domain/entities/pose.dart';

/// Colours of the trainer and its scene.
class TrainerStyle {
  final Color skin, shirt, shorts, shoes, prop, glow, floor;
  const TrainerStyle({
    required this.skin,
    required this.shirt,
    required this.shorts,
    required this.shoes,
    required this.prop,
    required this.glow,
    required this.floor,
  });

  static const dark = TrainerStyle(
    skin: Color(0xFFD9C2B0),
    shirt: Color(0xFF7C4DFF),
    shorts: Color(0xFF2B3042),
    shoes: Color(0xFFB9FF66),
    prop: Color(0xFF5B6275),
    glow: Color(0x557C4DFF),
    floor: Color(0xFF1A1E2A),
  );
}

/// Where the motion sits in model space, so it fills the frame without being cut.
class MotionBounds {
  final Rect rect;
  const MotionBounds(this.rect);

  factory MotionBounds.of(Motion m) {
    final pts = <Offset>[const Offset(0, 0)];
    for (var i = 0; i < m.keys.length * 4; i++) {
      final s = PoseSolver.solve(PoseSolver.at(m, i / (m.keys.length * 4)), m.view);
      pts.addAll([s.head, s.handNear, s.handFar, s.toeNear, s.toeFar, s.ankleNear, s.ankleFar, s.kneeNear, s.kneeFar, s.elbowNear, s.elbowFar, s.hip]);
    }
    for (final p in m.scene) {
      if (p.kind == PropKind.mat || p.kind == PropKind.wall) continue;
      if (p.a != Offset.zero) pts.add(p.a);
      if (p.b != Offset.zero) pts.add(p.b);
    }
    var r = Rect.fromPoints(pts.first, pts.first);
    for (final p in pts) {
      r = r.expandToInclude(Rect.fromCircle(center: p, radius: 0.001));
    }
    // head room above, a little floor below
    return MotionBounds(Rect.fromLTRB(r.left - 0.1, -0.06, r.right + 0.1, r.bottom + Body.headRadius + 0.08));
  }
}

/// Paints one frame of the trainer: a shaded mannequin with depth (far limbs darker and
/// drawn first), a soft floor shadow, and the exercise's equipment.
class TrainerPainter extends CustomPainter {
  final Motion motion;
  final MotionBounds bounds;
  final Animation<double>? animation;
  final double phase;
  final TrainerStyle style;

  TrainerPainter({required this.motion, required this.bounds, this.animation, this.phase = 0, this.style = TrainerStyle.dark})
      : super(repaint: animation);

  late double _s;
  late Offset _origin;

  /// Model (y up) to canvas (y down).
  Offset _p(Offset m) => Offset(_origin.dx + m.dx * _s, _origin.dy - m.dy * _s);

  @override
  void paint(Canvas canvas, Size size) {
    final b = bounds.rect;
    _s = math.min(size.width / b.width, size.height / b.height);
    final usedW = b.width * _s, usedH = b.height * _s;
    _origin = Offset((size.width - usedW) / 2 - b.left * _s, size.height - (size.height - usedH) / 2 + b.top * _s);

    final pose = PoseSolver.at(motion, animation?.value ?? phase);
    final k = PoseSolver.solve(pose, motion.view);
    final front = motion.view == MotionView.front;

    _backdrop(canvas, size, k);
    for (final p in motion.scene) {
      _backProp(canvas, p);
    }

    final farShade = front ? 0.9 : 0.62;
    _leg(canvas, k.hipFar, k.kneeFar, k.ankleFar, k.toeFar, farShade);
    if (!front) _arm(canvas, k.shoulderFar, k.elbowFar, k.handFar, farShade);
    _torso(canvas, k, pose);
    _leg(canvas, k.hipNear, k.kneeNear, k.ankleNear, k.toeNear, 1);
    if (front) _arm(canvas, k.shoulderFar, k.elbowFar, k.handFar, farShade);
    _arm(canvas, k.shoulderNear, k.elbowNear, k.handNear, 1);

    for (final p in motion.scene) {
      _frontProp(canvas, p, k);
    }
  }

  // ─── scene ────────────────────────────────────────────────

  void _backdrop(Canvas canvas, Size size, Skeleton k) {
    final ground = _p(Offset.zero).dy;
    final center = _p(Offset(k.hip.dx, 0.5));
    canvas.drawCircle(
      center,
      size.shortestSide * 0.55,
      Paint()..shader = ui.Gradient.radial(center, size.shortestSide * 0.55, [style.glow, style.glow.withValues(alpha: 0)]),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, ground, size.width, size.height),
      Paint()..shader = ui.Gradient.linear(Offset(0, ground), Offset(0, size.height), [style.floor, style.floor.withValues(alpha: 0)]),
    );
    // contact shadow under whatever touches the floor
    final low = [k.ankleNear, k.ankleFar, k.handNear, k.handFar, k.hip, k.kneeNear].where((p) => p.dy < 0.2).toList();
    final xs = (low.isEmpty ? [k.hip] : low).map((p) => p.dx).toList();
    final minX = xs.reduce(math.min) - 0.08, maxX = xs.reduce(math.max) + 0.08;
    canvas.drawOval(
      Rect.fromLTRB(_p(Offset(minX, 0)).dx, ground - 0.02 * _s, _p(Offset(maxX, 0)).dx, ground + 0.025 * _s),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.45)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.02 * _s),
    );
  }

  void _backProp(Canvas canvas, Prop p) {
    final paint = Paint()..color = style.prop;
    switch (p.kind) {
      case PropKind.mat:
        final r = RRect.fromLTRBR(_p(Offset(p.a.dx, 0.018)).dx, _p(const Offset(0, 0.018)).dy, _p(Offset(p.b.dx, 0)).dx, _p(Offset.zero).dy, Radius.circular(0.01 * _s));
        canvas.drawRRect(r, Paint()..color = style.shirt.withValues(alpha: 0.35));
      case PropKind.wall:
        canvas.drawRect(Rect.fromLTRB(_p(Offset(p.a.dx - 0.08, 1.3)).dx, _p(const Offset(0, 1.3)).dy, _p(Offset(p.a.dx, 0)).dx, _p(Offset.zero).dy),
            Paint()..shader = ui.Gradient.linear(_p(Offset(p.a.dx - 0.08, 0)), _p(Offset(p.a.dx, 0)), [style.prop.withValues(alpha: 0.4), style.prop]));
      case PropKind.bench:
        final top = p.a.dy;
        for (final x in [p.a.dx + 0.05, p.b.dx - 0.05]) {
          canvas.drawRect(Rect.fromLTRB(_p(Offset(x - 0.015, top)).dx, _p(Offset(0, top)).dy, _p(Offset(x + 0.015, 0)).dx, _p(Offset.zero).dy), Paint()..color = _shade(style.prop, 0.6));
        }
        _pad(canvas, p.a + const Offset(0, -0.02), p.b + const Offset(0, -0.02), 0.045);
      case PropKind.inclineBench:
        final mid = Offset.lerp(p.a, p.b, 0.5)!;
        canvas.drawLine(_p(mid), _p(Offset(mid.dx, 0)), paint..strokeWidth = 0.03 * _s);
        canvas.drawLine(_p(p.a), _p(Offset(p.a.dx, 0)), paint..strokeWidth = 0.025 * _s);
        _pad(canvas, p.a + const Offset(0, -0.025), p.b + const Offset(0.02, -0.025), 0.045);
      case PropKind.pullUpBar:
        final y = p.a.dy;
        for (final x in [-0.38, 0.38]) {
          canvas.drawLine(_p(Offset(x, 0)), _p(Offset(x, y)), Paint()
            ..color = _shade(style.prop, 0.7)
            ..strokeWidth = 0.025 * _s);
        }
        canvas.drawLine(_p(Offset(-0.4, y)), _p(Offset(0.4, y)), Paint()
          ..color = const Color(0xFFB8BECC)
          ..strokeWidth = 0.02 * _s
          ..strokeCap = StrokeCap.round);
      case PropKind.pad:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: _p(p.a), width: 0.06 * _s, height: 0.16 * _s), Radius.circular(0.02 * _s)),
          Paint()..color = style.prop,
        );
      case PropKind.cable:
        canvas.drawCircle(_p(p.a), 0.025 * _s, Paint()..color = style.prop);
      case PropKind.dumbbells || PropKind.barbell || PropKind.kettlebell || PropKind.band:
        break;
    }
  }

  void _frontProp(Canvas canvas, Prop p, Skeleton k) {
    final front = motion.view == MotionView.front;
    switch (p.kind) {
      case PropKind.cable:
        final hands = Offset.lerp(k.handNear, k.handFar, 0.5)!;
        canvas.drawLine(_p(hands), _p(p.a), Paint()
          ..color = const Color(0xFFB8BECC)
          ..strokeWidth = 0.006 * _s);
        canvas.drawCircle(_p(hands), 0.018 * _s, Paint()..color = _shade(style.prop, 0.8));
      case PropKind.dumbbells:
        if (front) {
          _dumbbellFront(canvas, k.handNear);
          _dumbbellFront(canvas, k.handFar);
        } else {
          _plate(canvas, k.handFar, 0.042, 0.6);
          _plate(canvas, k.handNear, 0.042, 1);
        }
      case PropKind.barbell:
        if (front) {
          final a = k.handFar + const Offset(-0.2, 0), b = k.handNear + const Offset(0.2, 0);
          canvas.drawLine(_p(a), _p(b), Paint()
            ..color = const Color(0xFFB8BECC)
            ..strokeWidth = 0.014 * _s
            ..strokeCap = StrokeCap.round);
        } else {
          _plate(canvas, k.handNear, 0.09, 1);
        }
      case PropKind.kettlebell:
        final c = Offset.lerp(k.handNear, k.handFar, 0.5)! + const Offset(0, -0.065);
        canvas.drawArc(Rect.fromCircle(center: _p(c + const Offset(0, 0.045)), radius: 0.03 * _s), math.pi, math.pi, false, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.012 * _s
          ..color = const Color(0xFF3A3F50));
        _ball(canvas, c, 0.055, const Color(0xFF3A3F50));
      case PropKind.band:
        canvas.drawLine(_p(k.handNear), _p(k.handFar), Paint()
          ..color = style.shoes.withValues(alpha: 0.9)
          ..strokeWidth = 0.012 * _s
          ..strokeCap = StrokeCap.round);
      case PropKind.mat || PropKind.bench || PropKind.inclineBench || PropKind.pullUpBar || PropKind.wall || PropKind.pad:
        break;
    }
  }

  // ─── body ─────────────────────────────────────────────────

  void _leg(Canvas canvas, Offset hip, Offset knee, Offset ankle, Offset toe, double shade) {
    final shortsEnd = Offset.lerp(hip, knee, 0.5)!;
    _limb(canvas, knee, ankle, 0.062, _shade(style.skin, shade));
    _limb(canvas, hip, knee, 0.085, _shade(style.skin, shade));
    _limb(canvas, hip, shortsEnd, 0.092, _shade(style.shorts, shade));
    _limb(canvas, ankle, toe, 0.05, _shade(style.shoes, shade));
  }

  void _arm(Canvas canvas, Offset shoulder, Offset elbow, Offset hand, double shade) {
    _limb(canvas, elbow, hand, 0.048, _shade(style.skin, shade));
    _limb(canvas, shoulder, elbow, 0.06, _shade(style.skin, shade));
    _limb(canvas, shoulder, Offset.lerp(shoulder, elbow, 0.45)!, 0.066, _shade(style.shirt, shade));
    _ball(canvas, hand, 0.03, _shade(style.skin, shade));
  }

  void _torso(Canvas canvas, Skeleton k, Pose pose) {
    final front = motion.view == MotionView.front;
    // pelvis
    _ball(canvas, k.hip, front ? 0.075 : 0.06, style.shorts);
    // chest/back as a thick curved stroke, shaded across its width
    final a = _p(k.hip), c = _p(k.spineControl), b = _p(k.neckBase);
    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy);
    final dir = b - a;
    final n = _lightNormal(dir);
    final w = (front ? 0.17 : 0.115) * _s;
    final mid = (a + b) / 2;
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = w
        ..shader = ui.Gradient.linear(mid + n * (w / 2), mid - n * (w / 2), [_shade(style.shirt, 1.35), style.shirt, _shade(style.shirt, 0.6)], [0, 0.45, 1]),
    );
    // shoulders read as a wider top in the front view
    if (front) _limb(canvas, k.shoulderFar, k.shoulderNear, 0.08, style.shirt);
    // neck and head
    final headDir = k.head - k.neckBase;
    _limb(canvas, k.neckBase, k.neckBase + headDir * 0.45, 0.04, _shade(style.skin, 0.85));
    _ball(canvas, k.head, Body.headRadius, style.skin);
    // hair cap on the back of the head (side view) or the top (front view)
    final hp = _p(k.head);
    final r = Body.headRadius * _s;
    // canvas angle the head points to; the hair starts a quarter turn behind it and sweeps over the crown
    final back = math.atan2(-headDir.dy, headDir.dx) - math.pi / 2 - 0.2;
    canvas.drawArc(Rect.fromCircle(center: hp, radius: r * 1.02), front ? math.pi * 1.08 : back, front ? math.pi * 0.84 : math.pi * 0.8, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.45
          ..color = const Color(0xFF2B2420));
  }

  // ─── primitives ───────────────────────────────────────────

  /// A rounded segment shaded as a cylinder lit from the top left.
  void _limb(Canvas canvas, Offset a, Offset b, double width, Color base) {
    final pa = _p(a), pb = _p(b);
    final w = width * _s;
    final n = _lightNormal(pb - pa);
    final mid = (pa + pb) / 2;
    canvas.drawLine(
      pa,
      pb,
      Paint()
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(mid + n * (w / 2), mid - n * (w / 2), [_shade(base, 1.3), base, _shade(base, 0.62)], [0, 0.42, 1]),
    );
  }

  /// A sphere with a highlight.
  void _ball(Canvas canvas, Offset c, double radius, Color base) {
    final pc = _p(c);
    final r = radius * _s;
    canvas.drawCircle(
      pc,
      r,
      Paint()..shader = ui.Gradient.radial(pc + Offset(-r * 0.35, -r * 0.35), r * 1.4, [_shade(base, 1.35), base, _shade(base, 0.55)], [0, 0.5, 1]),
    );
  }

  /// A weight plate seen end-on.
  void _plate(Canvas canvas, Offset c, double radius, double shade) {
    final pc = _p(c);
    final r = radius * _s;
    final base = _shade(const Color(0xFF30343F), shade);
    canvas.drawCircle(pc, r, Paint()..shader = ui.Gradient.radial(pc + Offset(-r * 0.3, -r * 0.3), r * 1.3, [_shade(base, 1.8), base]));
    canvas.drawCircle(pc, r * 0.82, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..color = _shade(base, 1.6));
    canvas.drawCircle(pc, r * 0.18, Paint()..color = const Color(0xFFB8BECC));
  }

  void _dumbbellFront(Canvas canvas, Offset hand) {
    final a = hand + const Offset(-0.05, 0), b = hand + const Offset(0.05, 0);
    canvas.drawLine(_p(a), _p(b), Paint()
      ..color = const Color(0xFFB8BECC)
      ..strokeWidth = 0.012 * _s);
    for (final e in [a, b]) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: _p(e), width: 0.03 * _s, height: 0.075 * _s), Radius.circular(0.008 * _s)),
          Paint()..color = const Color(0xFF30343F));
    }
  }

  void _pad(Canvas canvas, Offset a, Offset b, double thick) {
    final pa = _p(a), pb = _p(b);
    final n = _lightNormal(pb - pa);
    final mid = (pa + pb) / 2;
    final w = thick * _s;
    canvas.drawLine(pa, pb, Paint()
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(mid + n * (w / 2), mid - n * (w / 2), [_shade(style.prop, 1.4), style.prop, _shade(style.prop, 0.6)], [0, 0.45, 1]));
  }

  /// The side of a segment that faces the light (up and to the left).
  Offset _lightNormal(Offset dir) {
    final d = dir.distance < 1e-6 ? const Offset(1, 0) : dir / dir.distance;
    var n = Offset(-d.dy, d.dx);
    if (n.dy - n.dx * 0.3 > 0) n = -n;
    return n;
  }

  static Color _shade(Color c, double f) {
    final h = HSLColor.fromColor(c);
    final l = f >= 1 ? h.lightness + (1 - h.lightness) * (f - 1) * 0.5 : h.lightness * f;
    return h.withLightness(l.clamp(0.0, 1.0)).toColor();
  }

  @override
  bool shouldRepaint(TrainerPainter old) => old.motion != motion || old.phase != phase || old.style != style;
}
