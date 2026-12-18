import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../exercises/presentation/providers/exercise_providers.dart';
import '../../../exercise_demo/presentation/widgets/exercise_demo.dart';
import '../../../exercises/presentation/widgets/exercise_tile.dart';
import '../../domain/entities/session_state.dart';
import '../providers/session_providers.dart';
import '../widgets/countdown_ring.dart';

/// The guided player: one exercise or rest at a time, with a timer, pause, skip and "up next".
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key});

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    await ref.read(sessionProvider.notifier).finish();
    if (context.mounted) context.pushReplacement(RouteNames.sessionDone);
  }

  Future<void> _confirmExit(BuildContext context, WidgetRef ref) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End workout?'),
        content: const Text('You can save what you did so far, or leave without saving.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, 'discard'), child: const Text('Discard')),
          TextButton(onPressed: () => Navigator.pop(ctx, 'keep'), child: const Text('Keep going')),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Save & end')),
        ],
      ),
    );
    if (!context.mounted) return;
    if (choice == 'save') return _finish(context, ref);
    if (choice == 'discard') {
      ref.read(sessionProvider.notifier).discard();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider.select((s) => s?.finished), (prev, next) {
      if (next == true && prev != true) _finish(context, ref);
    });
    final s = ref.watch(sessionProvider);
    if (s == null || s.finished) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final n = ref.read(sessionProvider.notifier);
    final exercise = ref.watch(exerciseByIdProvider)[s.step.exerciseId];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context, ref);
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.l),
            child: Column(
              children: [
                _TopBar(state: s, onClose: () => _confirmExit(context, ref)),
                const SizedBox(height: Space.m),
                Semantics(
                  label: 'Workout progress',
                  value: '${(s.overallProgress * 100).round()} percent',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: s.overallProgress,
                      minHeight: 6,
                      color: context.colors.accent,
                      backgroundColor: context.colors.border,
                    ),
                  ),
                ),
                const SizedBox(height: Space.l),
                Expanded(child: s.step.isWork ? _WorkView(state: s, exercise: exercise) : _RestView(state: s, onAdd: n.extendRest)),
                _Controls(state: s, notifier: n),
                const SizedBox(height: Space.l),
                _UpNext(state: s),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final SessionState state;
  final VoidCallback onClose;
  const _TopBar({required this.state, required this.onClose});

  @override
  Widget build(BuildContext context) => Row(children: [
        AppIconButton(icon: Icons.close_rounded, tooltip: 'End workout', onPressed: onClose),
        Expanded(
          child: Column(children: [
            Text(state.plan.title, style: context.type.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('${state.step.block} · ${fmtClock(state.elapsed)} elapsed', style: context.type.caption),
          ]),
        ),
        const SizedBox(width: 44),
      ]);
}

class _WorkView extends StatelessWidget {
  final SessionState state;
  final Exercise? exercise;
  const _WorkView({required this.state, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final step = state.step;
    return Column(
      children: [
        Expanded(
          child: AppCard(
            radius: Radii.hero,
            padding: EdgeInsets.zero,
            color: c.surfaceLow,
            onTap: exercise == null ? null : () => showExerciseDetails(context, exercise!),
            child: Stack(children: [
              Positioned.fill(
                child: exercise == null
                    ? Center(child: ExerciseThumb(group: MuscleGroup.fullBody, size: 110))
                    : ExerciseDemo(exercise: exercise!, playing: !state.paused),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(Radii.chip)),
                  child: Text('How to', style: context.type.caption.copyWith(fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: Space.l),
        Row(children: [
          if (step.isTimed)
            CountdownRing(progress: state.stepProgress, label: fmtClock(state.remaining), sublabel: 'of ${fmtClock(step.seconds!)}')
          else
            CountdownRing(progress: 0, label: '${step.reps ?? ''}', sublabel: 'reps'),
          const SizedBox(width: 18),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                'EXERCISE ${state.plan.workNumberAt(state.index)} OF ${state.plan.workCount}',
                style: context.type.label.copyWith(color: c.accentText, fontSize: 11.5),
              ),
              const SizedBox(height: 4),
              Text(step.name, style: context.type.title.copyWith(fontSize: 26)),
              if (step.detail.isNotEmpty && !step.isTimed) Text(step.detail, style: context.type.bodyStrong),
              const SizedBox(height: 4),
              Text(step.cue, style: context.type.muted, maxLines: 3, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
        const SizedBox(height: Space.l),
      ],
    );
  }
}

class _RestView extends StatelessWidget {
  final SessionState state;
  final VoidCallback onAdd;
  const _RestView({required this.state, required this.onAdd});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('REST', style: context.type.label.copyWith(fontSize: 14, color: context.colors.info)),
          const SizedBox(height: Space.m),
          CountdownRing(progress: state.stepProgress, label: fmtClock(state.remaining), sublabel: state.step.block, size: 200, color: context.colors.info),
          const SizedBox(height: Space.l),
          SizedBox(width: 140, child: AppButton.outline(label: '+20 sec', onPressed: onAdd, height: 44)),
        ],
      );
}

class _Controls extends StatelessWidget {
  final SessionState state;
  final SessionNotifier notifier;
  const _Controls({required this.state, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final repStep = state.step.isWork && !state.step.isTimed;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppIconButton(icon: Icons.skip_previous_rounded, tooltip: 'Previous exercise', onPressed: state.isFirst ? null : notifier.previous, size: 56),
        const SizedBox(width: 22),
        if (repStep)
          SizedBox(
            width: 120,
            child: AppButton.accent(label: 'Done', icon: Icons.check_rounded, onPressed: notifier.done, height: 84),
          )
        else
          AppIconButton(
            icon: state.paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
            tooltip: state.paused ? 'Resume' : 'Pause',
            onPressed: notifier.togglePause,
            size: 84,
            background: c.accent,
            foreground: c.onAccent,
          ),
        const SizedBox(width: 22),
        AppIconButton(icon: Icons.skip_next_rounded, tooltip: state.step.isWork ? 'Skip exercise' : 'Skip rest', onPressed: notifier.skip, size: 56),
      ],
    );
  }
}

class _UpNext extends StatelessWidget {
  final SessionState state;
  const _UpNext({required this.state});

  @override
  Widget build(BuildContext context) {
    final next = state.plan.nextWorkAfter(state.index);
    if (state.paused) {
      return Text('Paused: take your time', style: context.type.bodyStrong.copyWith(color: context.colors.warning));
    }
    return AppCard(
      padding: const EdgeInsets.all(Space.m),
      child: Row(children: [
        Icon(Icons.update_rounded, color: context.colors.tint),
        const SizedBox(width: Space.m),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('UP NEXT', style: context.type.label.copyWith(fontSize: 11)),
            Text(next == null ? 'Last one: finish strong' : '${next.name} · ${next.detail}', style: context.type.bodyStrong),
          ]),
        ),
        Text('${state.workDone}/${state.plan.workCount}', style: context.type.caption),
      ]),
    );
  }
}
