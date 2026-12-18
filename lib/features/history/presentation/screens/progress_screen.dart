import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/feedback/empty_view.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../workout_session/domain/entities/session_plan.dart';
import '../providers/history_providers.dart';
import '../widgets/week_strip.dart';

/// Streaks, this week, and every workout done.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(historyProvider);
    final streak = ref.watch(currentStreakProvider);
    final best = ref.watch(bestStreakProvider);
    final totalMinutes = logs.fold(0, (a, l) => a + l.minutes);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xxl),
          children: [
            Text('Progress', style: context.type.title),
            const SizedBox(height: Space.l),
            Row(children: [
              Expanded(child: StatTile(value: '$streak', label: 'Day streak')),
              const SizedBox(width: Space.s),
              Expanded(child: StatTile(value: '$best', label: 'Best streak')),
              const SizedBox(width: Space.s),
              Expanded(child: StatTile(value: '${logs.length}', label: 'Workouts')),
            ]),
            const SizedBox(height: Space.s),
            StatTile(value: '$totalMinutes min', label: 'Time trained in total'),
            const SizedBox(height: Space.xl),
            const SectionLabel('This week'),
            const WeekStrip(),
            const SizedBox(height: Space.xl),
            const SectionLabel('History'),
            if (logs.isEmpty)
              const EmptyView(icon: Icons.insights_rounded, title: 'No workouts yet', message: 'Finish a workout and it shows up here.')
            else
              for (final l in logs)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.s),
                  child: AppCard(
                    padding: const EdgeInsets.all(Space.m),
                    child: Row(children: [
                      Icon(l.source == SessionSource.plan ? Icons.calendar_month_rounded : Icons.bolt_rounded, color: context.colors.tint),
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.title, style: context.type.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(
                            '${weekdayShort[l.startedAt.weekday - 1]} ${l.startedAt.day}/${l.startedAt.month} · ${fmtClock(l.durationSeconds)} · ${l.movesDone}/${l.movesTotal} moves'
                            '${l.feel == null ? '' : ' · ${l.feel!.label.toLowerCase()}'}',
                            style: context.type.caption,
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
