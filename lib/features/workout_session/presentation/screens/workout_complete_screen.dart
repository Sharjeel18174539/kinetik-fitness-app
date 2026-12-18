import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/inputs/segmented_pills.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../history/domain/entities/workout_log.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../history/presentation/widgets/week_strip.dart';
import '../../domain/entities/session_plan.dart';
import '../providers/session_providers.dart';

class WorkoutCompleteScreen extends ConsumerWidget {
  const WorkoutCompleteScreen({super.key});

  static const _feelNotes = {
    Feel.tooEasy: 'Next time: harder moves and more reps.',
    Feel.justRight: 'Great. We will keep this level.',
    Feel.tooHard: 'Next time: easier moves and fewer reps.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final log = ref.watch(lastLogProvider);
    final streak = ref.watch(currentStreakProvider);
    final best = ref.watch(bestStreakProvider);
    final home = log?.source == SessionSource.plan ? RouteNames.plan : RouteNames.home;

    return Scaffold(
      body: SafeArea(
        child: log == null
            ? Center(child: Padding(
                padding: const EdgeInsets.all(Space.xxl),
                child: Text('Nothing was done in that workout, so it was not saved.', style: context.type.muted, textAlign: TextAlign.center),
              ))
            : ListView(
                padding: const EdgeInsets.fromLTRB(Space.page, Space.xxl, Space.page, Space.xl),
                children: [
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
                      child: Icon(Icons.check_rounded, size: 40, color: c.onAccent),
                    ),
                  ),
                  const SizedBox(height: Space.m),
                  Text(log.completion >= 1 ? 'Workout complete!' : 'Nice work!', style: context.type.display, textAlign: TextAlign.center),
                  const SizedBox(height: Space.xs),
                  Text(log.title, style: context.type.muted, textAlign: TextAlign.center),
                  const SizedBox(height: Space.xl),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.1,
                    children: [
                      StatTile(value: fmtClock(log.durationSeconds), label: 'Total time'),
                      StatTile(value: '${log.kcal}', label: 'kcal burned (est.)'),
                      StatTile(value: '${log.movesDone} / ${log.movesTotal}', label: 'Moves completed'),
                      StatTile(value: '$streak day${streak == 1 ? '' : 's'}', label: streak >= best && streak > 1 ? 'Streak: new best' : 'Streak'),
                    ],
                  ),
                  const SizedBox(height: Space.m),
                  AppCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('How did it feel?', style: context.type.bodyStrong),
                      const SizedBox(height: Space.m),
                      SegmentedPills<Feel?>(
                        items: Feel.values,
                        labelOf: (f) => f!.label,
                        selected: log.feel,
                        onSelect: (f) => ref.read(historyProvider.notifier).setFeel(log.id, f!),
                      ),
                      if (log.feel != null) ...[
                        const SizedBox(height: Space.s),
                        Text(_feelNotes[log.feel]!, style: context.type.caption),
                      ],
                    ]),
                  ),
                  const SizedBox(height: Space.m),
                  const WeekStrip(),
                  if (log.source == SessionSource.quick) ...[
                    const SizedBox(height: Space.m),
                    AppCard(
                      color: c.primarySoft,
                      highlight: c.tint.withValues(alpha: 0.5),
                      onTap: () => context.go(RouteNames.planGoal),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Enjoying this? Make it a weekly plan', style: context.type.bodyStrong),
                            Text('Pick your days and we will schedule it for you', style: context.type.caption),
                          ]),
                        ),
                        Icon(Icons.chevron_right_rounded, color: c.tint),
                      ]),
                    ),
                  ],
                ],
              ),
      ),
      bottomNavigationBar: BottomActionBar(children: [
        AppButton.accent(label: 'Done', onPressed: () => context.go(home)),
      ]),
    );
  }
}
