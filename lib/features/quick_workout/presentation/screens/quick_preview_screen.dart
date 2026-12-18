import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../../core/widgets/layout/step_header.dart';
import '../../../exercises/presentation/widgets/exercise_tile.dart';
import '../../../workout_session/presentation/providers/session_providers.dart';
import '../../domain/entities/quick_workout.dart';
import '../providers/quick_workout_providers.dart';

/// What is in the quick workout, with rest length and per-exercise swaps, before it starts.
class QuickPreviewScreen extends ConsumerWidget {
  const QuickPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workout = ref.watch(quickWorkoutProvider);
    final request = ref.watch(quickRequestProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: workout.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(message: '$e', onRetry: () => ref.invalidate(quickWorkoutProvider)),
          data: (w) => ListView(
            padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xl),
            children: [
              const PageHeader(title: 'Quick workout'),
              const SizedBox(height: Space.l),
              Text(w.title, style: context.type.display),
              const SizedBox(height: Space.xs),
              Text(
                '${w.needsEquipment ? 'With equipment' : 'Bodyweight'} · '
                '${w.blocks.where((b) => b.kind == BlockKind.main).firstOrNull?.rounds ?? 1} rounds'
                '${w.isQuiet ? ' · fine for small rooms' : ''}',
                style: context.type.muted,
              ),
              const SizedBox(height: Space.l),
              Row(children: [
                Expanded(child: StatTile(value: '${(w.estimatedSeconds / 60).round()} min', label: 'Duration')),
                const SizedBox(width: Space.s),
                Expanded(child: StatTile(value: '~${w.estimatedKcal}', label: 'kcal estimate')),
                const SizedBox(width: Space.s),
                Expanded(child: StatTile(value: ['', 'Easy', 'Medium', 'Hard'][w.intensity], label: 'Intensity')),
              ]),
              const SizedBox(height: Space.m),
              _RestPicker(selected: request.restSeconds, onSelect: ref.read(quickRequestProvider.notifier).setRest),
              for (final (bi, block) in w.blocks.indexed) ...[
                const SizedBox(height: Space.l),
                SectionLabel(block.title, trailing: '${block.moves.length} move${block.moves.length == 1 ? '' : 's'}'),
                for (final (mi, move) in block.moves.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: ExerciseTile(
                      exercise: move.exercise,
                      subtitle: move.label,
                      onTap: () => showExerciseDetails(context, move.exercise),
                      trailing: IconButton(
                        tooltip: 'Swap ${move.exercise.name}',
                        icon: Icon(Icons.swap_horiz_rounded, color: context.colors.textMuted),
                        onPressed: () async {
                          final ok = await ref.read(quickWorkoutProvider.notifier).swap(bi, mi);
                          if (!ok && context.mounted) context.showSnack('No other exercise fits here.');
                        },
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: workout.value == null
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => context.push(RouteNames.planGoal),
                  child: Text('Make this a weekly plan instead', style: TextStyle(color: context.colors.accentText, fontWeight: FontWeight.w700)),
                ),
                BottomActionBar(children: [
                  AppButton.accent(
                    label: "Let's go",
                    icon: Icons.play_arrow_rounded,
                    onPressed: () {
                      ref.read(sessionProvider.notifier).start(workout.value!.toSession());
                      context.push(RouteNames.session);
                    },
                  ),
                ]),
              ],
            ),
    );
  }
}

class _RestPicker extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  const _RestPicker({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: Radii.button,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Rest between moves', style: context.type.bodyStrong.copyWith(fontSize: 13.5)),
            Text('Easier = longer rest', style: context.type.caption),
          ]),
        ),
        for (final s in AppConstants.quickRests)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Semantics(
              selected: s == selected,
              button: true,
              child: Material(
                color: s == selected ? c.primary : Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: s == selected ? c.primary : c.border)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelect(s),
                  child: SizedBox(
                    width: 48,
                    height: 40,
                    child: Center(
                      child: Text('${s}s', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: s == selected ? c.onPrimary : c.text)),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
