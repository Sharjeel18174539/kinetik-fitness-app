import 'package:flutter/material.dart';

import '../../../../core/utils/extensions/context_extensions.dart';

/// A ring that fills as [progress] goes 0..1, with a big label inside.
class CountdownRing extends StatelessWidget {
  final double progress;
  final String label;
  final String sublabel;
  final double size;
  final Color? color;

  const CountdownRing({super.key, required this.progress, required this.label, this.sublabel = '', this.size = 132, this.color});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$label $sublabel',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(fit: StackFit.expand, children: [
          TweenAnimationBuilder<double>(
            tween: Tween(end: progress.clamp(0, 1)),
            duration: const Duration(milliseconds: 900),
            builder: (_, v, _) => CircularProgressIndicator(
              value: v,
              strokeWidth: size * 0.075,
              strokeCap: StrokeCap.round,
              color: color ?? c.accent,
              backgroundColor: c.border,
            ),
          ),
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(label, style: context.type.number.copyWith(fontSize: size * 0.26)),
              if (sublabel.isNotEmpty) Text(sublabel, style: context.type.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
      ),
    );
  }
}
