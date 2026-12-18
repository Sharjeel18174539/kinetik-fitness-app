import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../../../../bootstrap.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../data/datasources/motion_library.dart';
import '../providers/demo_providers.dart';
import 'trainer_view.dart';

/// How to do an exercise, moving: a real video when there is one (bundled, then web),
/// otherwise the animated trainer. A video that fails to load falls back to the trainer.
class ExerciseDemo extends ConsumerWidget {
  final Exercise exercise;
  final bool playing;

  const ExerciseDemo({super.key, required this.exercise, this.playing = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bundled = ref.watch(bundledVideosProvider).value ?? const <String>{};
    final trainer = TrainerView(
      motion: MotionLibrary.forExercise(exercise),
      playing: playing,
      semanticLabel: 'Animated demonstration of ${exercise.name}',
    );
    final Uri? source = bundled.contains(exercise.id)
        ? Uri(path: '$videoAssetDir${exercise.id}.mp4')
        : (exercise.video == null ? null : Uri.tryParse(exercise.video!));
    if (source == null) return trainer;
    return _VideoDemo(key: ValueKey(source), source: source, asset: bundled.contains(exercise.id), playing: playing, fallback: trainer, label: exercise.name);
  }
}

class _VideoDemo extends StatefulWidget {
  final Uri source;
  final bool asset;
  final bool playing;
  final Widget fallback;
  final String label;

  const _VideoDemo({super.key, required this.source, required this.asset, required this.playing, required this.fallback, required this.label});

  @override
  State<_VideoDemo> createState() => _VideoDemoState();
}

class _VideoDemoState extends State<_VideoDemo> {
  late final VideoPlayerController _c = widget.asset
      ? VideoPlayerController.asset(widget.source.path)
      : VideoPlayerController.networkUrl(widget.source);
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await _c.initialize();
      await _c.setLooping(true);
      await _c.setVolume(0);
      if (widget.playing) await _c.play();
      if (mounted) setState(() => _ready = true);
    } catch (e, st) {
      appLog.w('[demo] video failed: ${widget.source}', error: e, stackTrace: st);
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(_VideoDemo old) {
    super.didUpdateWidget(old);
    if (!_ready) return;
    widget.playing ? _c.play() : _c.pause();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return widget.fallback;
    if (!_ready) {
      // the trainer stands in while the video loads, so the screen is never empty
      return widget.fallback;
    }
    return Semantics(
      image: true,
      label: 'Video demonstration of ${widget.label}',
      child: FittedBox(
        fit: BoxFit.contain,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(width: _c.value.size.width, height: _c.value.size.height, child: VideoPlayer(_c)),
      ),
    );
  }
}
