import 'package:flutter/material.dart';

import '../../domain/entities/pose.dart';
import 'trainer_painter.dart';

/// The animated trainer for one motion, looping. [playing] false freezes it (paused workout).
/// [phase] shows a still frame instead (thumbnails, tests).
class TrainerView extends StatefulWidget {
  final Motion motion;
  final bool playing;
  final double? phase;
  final String? semanticLabel;

  const TrainerView({super.key, required this.motion, this.playing = true, this.phase, this.semanticLabel});

  @override
  State<TrainerView> createState() => _TrainerViewState();
}

class _TrainerViewState extends State<TrainerView> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _duration);
  late MotionBounds _bounds = MotionBounds.of(widget.motion);

  Duration get _duration => Duration(milliseconds: (widget.motion.seconds * 1000).round());

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TrainerView old) {
    super.didUpdateWidget(old);
    if (old.motion != widget.motion) {
      _bounds = MotionBounds.of(widget.motion);
      _c.duration = _duration;
      _c.value = 0;
    }
    _sync();
  }

  void _sync() {
    // the ticker already stops by itself when the route is hidden (TickerMode)
    final animate = widget.playing && widget.phase == null;
    if (animate && !_c.isAnimating) {
      _c.repeat();
    } else if (!animate && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        image: true,
        label: widget.semanticLabel ?? 'Exercise demonstration',
        child: RepaintBoundary(
          child: CustomPaint(
            painter: TrainerPainter(
              motion: widget.motion,
              bounds: _bounds,
              animation: widget.phase == null ? _c : null,
              phase: widget.phase ?? 0,
            ),
            size: Size.infinite,
          ),
        ),
      );
}
