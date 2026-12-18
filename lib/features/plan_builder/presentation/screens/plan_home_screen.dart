import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_provider.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/feedback/empty_view.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../quick_workout/presentation/providers/quick_workout_providers.dart';
import '../../../workout_session/domain/entities/session_plan.dart';
import '../../../workout_session/presentation/providers/session_providers.dart';
import '../../domain/entities/training_plan.dart';
import '../providers/plan_providers.dart';

/// "My plan" tab: this week of the plan, today's session, and how it is going.
class PlanHomeScreen extends ConsumerStatefulWidget {
  const PlanHomeScreen({super.key});

  @override
  ConsumerState<PlanHomeScreen> createState() => _PlanHomeScreenState();
}

class _PlanHomeScreenState extends ConsumerState<PlanHomeScreen> {
  int? _weekday;

  @override
  Widget build(BuildContext context) {
    final planAsync = ref.watch(activePlanProvider);
    final today = ref.watch(clockProvider)();
    return Scaffold(
      body: SafeArea(
        child: planAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(message: '$e', onRetry: () => ref.invalidate(activePlanProvider)),
          data: (plan) => plan == null ? const _NoPlan() : _body(context, plan, today),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, TrainingPlan plan, DateTime today) {
    final c = context.colors;
    final selected = _weekday ?? today.weekday;
    final day = plan.dayOn(selected);
    final monday = startOfWeek(today);
    final logs = ref.watch(historyProvider);
    final weekLogs = logs.where((l) => l.source == SessionSource.plan && !l.startedAt.isBefore(monday)).toList();
    final doneIds = {for (final l in weekLogs) l.planDayId};
    final dueSoFar = plan.days.where((d) => d.weekday <= today.weekday).length;
    final doneSoFar = plan.days.where((d) => d.weekday <= today.weekday && doneIds.contains(d.id)).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xxl),
      children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MY PLAN · WEEK ${plan.weekOf(today)} OF ${plan.weeks}', style: context.type.label),
              Text(plan.name, style: context.type.title),
            ]),
          ),
          AppIconButton(icon: Icons.edit_outlined, tooltip: 'Edit plan', onPressed: () => context.push(RouteNames.planWeek)),
        ]),
        const SizedBox(height: Space.m),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(value: plan.progressOn(today), minHeight: 6, color: c.tint, backgroundColor: c.border),
        ),
        const SizedBox(height: Space.l),
        Row(children: [
          for (var wd = 1; wd <= 7; wd++) ...[
            if (wd > 1) const SizedBox(width: 6),
            Expanded(
              child: _DayCell(
                weekday: wd,
                date: addDays(monday, wd - 1).day,
                selected: wd == selected,
                dot: switch (plan.dayOn(wd)) {
                  null => null,
                  final d when doneIds.contains(d.id) => c.success,
                  _ when wd == today.weekday => c.accent,
                  _ when wd > today.weekday => c.tint,
                  _ => c.textMuted,
                },
                onTap: () => setState(() => _weekday = wd),
              ),
            ),
          ],
        ]),
        const SizedBox(height: Space.l),
        if (day == null)
          _RestCard(onQuick: () {
            ref.read(quickRequestProvider.notifier)
              ..setFocus(MuscleGroup.mobility)
              ..setMinutes(10);
            context.go(RouteNames.home);
          })
        else
          _DayCard(
            plan: plan,
            day: day,
            tag: doneIds.contains(day.id) ? 'COMPLETED' : (selected == today.weekday ? 'TODAY' : (selected > today.weekday ? 'COMING UP' : 'MISSED')),
          ),
        const SizedBox(height: Space.m),
        Row(children: [
          Expanded(
            child: StatTile(value: dueSoFar == 0 ? '–' : '${(doneSoFar / dueSoFar * 100).round()}%', label: 'This week: $doneSoFar of $dueSoFar done'),
          ),
          const SizedBox(width: 10),
          Expanded(child: StatTile(value: '${logs.where((l) => l.source == SessionSource.plan).length}', label: 'Plan sessions in total')),
        ]),
        const SizedBox(height: Space.m),
        AppCard(
          color: c.surfaceLow,
          onTap: () => context.go(RouteNames.home),
          child: Row(children: [
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: 'Short on time today? ', style: context.type.bodyStrong.copyWith(fontSize: 13)),
                TextSpan(text: "Do a quick workout instead. Your plan won't break.", style: context.type.body.copyWith(fontSize: 13)),
              ])),
            ),
            Icon(Icons.chevron_right_rounded, color: c.accentText),
          ]),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final int weekday;
  final int date;
  final bool selected;
  final Color? dot;
  final VoidCallback onTap;
  const _DayCell({required this.weekday, required this.date, required this.selected, required this.dot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.bg : c.text;
    return Semantics(
      button: true,
      selected: selected,
      label: '${weekdayLong[weekday - 1]} $date, ${dot == null ? 'rest day' : 'training day'}',
      excludeSemantics: true,
      child: Material(
        color: selected ? c.text : c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.button), side: BorderSide(color: selected ? c.text : c.border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.button),
          onTap: onTap,
          child: SizedBox(
            height: 66,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(weekdayLetter[weekday - 1], style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg.withValues(alpha: 0.8))),
              Text('$date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: fg)),
              const SizedBox(height: 3),
              Container(width: 6, height: 6, decoration: BoxDecoration(color: dot ?? Colors.transparent, shape: BoxShape.circle)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DayCard extends ConsumerWidget {
  final TrainingPlan plan;
  final PlanDay day;
  final String tag;
  const _DayCard({required this.plan, required this.day, required this.tag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return AppCard(
      radius: Radii.hero,
      padding: const EdgeInsets.all(18),
      highlight: c.tint.withValues(alpha: 0.4),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.alphaBlend(c.primary.withValues(alpha: 0.28), c.surface), c.surface],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tag, style: context.type.label.copyWith(color: c.accentText, fontSize: 11)),
              const SizedBox(height: 4),
              Text(day.name, style: context.type.title.copyWith(fontSize: 22)),
              Text(day.summary, style: context.type.muted),
            ]),
          ),
          TextButton(onPressed: () => context.push(RouteNames.planDay(day.id)), child: const Text('Edit')),
        ]),
        const SizedBox(height: Space.m),
        for (final e in day.exercises.take(4))
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(color: c.bg.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              Expanded(child: Text(e.name, style: context.type.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600))),
              Text(e.summary, style: context.type.caption),
            ]),
          ),
        if (day.exercises.length > 4) Text('+${day.exercises.length - 4} more', style: context.type.caption),
        const SizedBox(height: Space.m),
        AppButton.accent(
          label: day.exercises.isEmpty ? 'Add exercises first' : (tag == 'COMPLETED' ? 'Do it again' : 'Start ${day.name}'),
          icon: Icons.play_arrow_rounded,
          height: 50,
          onPressed: day.exercises.isEmpty
              ? null
              : () {
                  ref.read(sessionProvider.notifier).start(day.toSession(plan.name));
                  context.push(RouteNames.session);
                },
        ),
      ]),
    );
  }
}

class _RestCard extends StatelessWidget {
  final VoidCallback onQuick;
  const _RestCard({required this.onQuick});

  @override
  Widget build(BuildContext context) => AppCard(
        radius: Radii.hero,
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Rest day', style: context.type.title.copyWith(fontSize: 20)),
          const SizedBox(height: Space.xs),
          Text('Muscles grow while you rest. Feel like moving anyway?', style: context.type.muted),
          const SizedBox(height: Space.m),
          AppButton.outline(label: 'Do a 10-min stretch session', onPressed: onQuick, height: 46),
        ]),
      );
}

class _NoPlan extends StatelessWidget {
  const _NoPlan();

  @override
  Widget build(BuildContext context) => EmptyView(
        icon: Icons.calendar_month_rounded,
        title: 'Build your own plan',
        message: 'Pick your goal, days and equipment. We draft the week; you change anything you like.',
        action: Column(children: [
          SizedBox(width: 240, child: AppButton(label: 'Set up my plan', onPressed: () => context.push(RouteNames.planGoal))),
          TextButton(onPressed: () => context.go(RouteNames.home), child: const Text('Or just do a quick workout')),
        ]),
      );
}
