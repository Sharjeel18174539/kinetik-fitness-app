import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../exercise_demo/presentation/widgets/exercise_demo.dart';
import '../../domain/entities/exercise.dart';

/// A coloured square standing for an exercise's muscle group.
class ExerciseThumb extends StatelessWidget {
  final MuscleGroup group;
  final double size;
  const ExerciseThumb({super.key, required this.group, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icon = switch (group) {
      MuscleGroup.cardio => Icons.directions_run_rounded,
      MuscleGroup.mobility => Icons.self_improvement_rounded,
      MuscleGroup.core => Icons.accessibility_new_rounded,
      MuscleGroup.legs || MuscleGroup.glutes => Icons.directions_walk_rounded,
      _ => Icons.fitness_center_rounded,
    };
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.forGroup(group.index), borderRadius: BorderRadius.circular(size * 0.28)),
      child: Icon(icon, color: c.onAccent, size: size * 0.48),
    );
  }
}

class ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  final String? subtitle;
  final VoidCallback? onTap;

  /// When not null, the tile shows a checkbox.
  final bool? selected;
  final Widget? trailing;

  const ExerciseTile({super.key, required this.exercise, this.subtitle, this.onTap, this.selected, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final on = selected ?? false;
    return Semantics(
      button: onTap != null,
      checked: selected,
      child: Material(
        color: on ? c.primarySoft : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.button),
          side: BorderSide(color: on ? c.primary : c.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.button),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(9),
            child: Row(
              children: [
                ExerciseThumb(group: exercise.group, size: 44),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(exercise.name, style: context.type.bodyStrong),
                      const SizedBox(height: 2),
                      Text(subtitle ?? exercise.summary, style: context.type.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                if (selected != null)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: on ? c.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: on ? null : Border.all(color: c.textMuted.withValues(alpha: 0.5), width: 2),
                    ),
                    child: on ? Icon(Icons.check_rounded, size: 18, color: c.onPrimary) : null,
                  ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How to do an exercise: the cue, its level and the joints it loads.
Future<void> showExerciseDetails(BuildContext context, Exercise e) => showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 220,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: Space.l),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: ctx.colors.surfaceLow, borderRadius: BorderRadius.circular(Radii.card)),
                child: ExerciseDemo(exercise: e),
              ),
              Row(children: [
                ExerciseThumb(group: e.group, size: 52),
                const SizedBox(width: Space.m),
                Expanded(child: Text(e.name, style: ctx.type.title)),
              ]),
              const SizedBox(height: Space.m),
              Text(e.summary, style: ctx.type.muted),
              const SizedBox(height: Space.m),
              Text(e.cue, style: ctx.type.body),
              const SizedBox(height: Space.m),
              Text(
                'Level ${['', 'beginner', 'intermediate', 'advanced'][e.level]}'
                '${e.joints.isEmpty ? '' : ' · loads ${e.joints.map((j) => j.label.toLowerCase()).join(', ')}'}',
                style: ctx.type.caption,
              ),
            ],
          ),
        ),
      ),
    );
