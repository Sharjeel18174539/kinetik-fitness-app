import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../../core/widgets/layout/step_header.dart';
import '../../domain/entities/training_plan.dart';
import '../providers/plan_providers.dart';

/// The whole week of the plan: rename it, set its length, open a day, add or remove training days.
class PlanWeekScreen extends ConsumerWidget {
  /// Reached from the setup flow (shows step 3 of 3) rather than from the plan home.
  final bool fromSetup;
  const PlanWeekScreen({super.key, this.fromSetup = false});

  Future<void> _rename(BuildContext context, WidgetRef ref, String current) async {
    final ctrl = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Plan name'),
        content: TextField(controller: ctrl, autofocus: true, textCapitalization: TextCapitalization.words, maxLength: 40),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (name == null || name.trim().isEmpty) return;
    final error = await ref.read(activePlanProvider.notifier).rename(name);
    if (error != null && context.mounted) context.showSnack(error);
  }

  Future<T?> _pick<T>(BuildContext context, String title, List<T> options, String Function(T) label, T current) =>
      showModalBottomSheet<T>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(title, style: ctx.type.heading),
            const SizedBox(height: Space.s),
            RadioGroup<T>(
              groupValue: current,
              onChanged: (v) => Navigator.pop(ctx, v),
              child: Column(children: [for (final o in options) RadioListTile<T>(value: o, title: Text(label(o)))]),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(activePlanProvider);
    final n = ref.read(activePlanProvider.notifier);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: planAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ErrorView(message: '$e', onRetry: () => ref.invalidate(activePlanProvider)),
          data: (plan) {
            if (plan == null) {
              return ErrorView(message: 'There is no plan yet.', onRetry: () => context.go(RouteNames.planGoal));
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xl),
              children: [
                if (fromSetup)
                  StepHeader(step: 3, total: 3, onBack: () => context.go(RouteNames.plan))
                else
                  const PageHeader(title: 'Edit plan'),
                const SizedBox(height: Space.l),
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('YOUR PLAN · EDIT ANYTHING', style: context.type.label),
                      Text(plan.name, style: context.type.title),
                    ]),
                  ),
                  AppIconButton(icon: Icons.edit_outlined, tooltip: 'Rename plan', onPressed: () => _rename(context, ref, plan.name), size: 40),
                ]),
                const SizedBox(height: Space.l),
                Row(children: [
                  Expanded(
                    child: _SettingTile(
                      label: 'LENGTH',
                      value: '${plan.weeks} weeks',
                      onTap: () async {
                        final w = await _pick<int>(context, 'Plan length', const [4, 6, 8, 12], (w) => '$w weeks', plan.weeks);
                        if (w != null) n.setLength(weeks: w);
                      },
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  Expanded(
                    child: _SettingTile(
                      label: 'PROGRESSION',
                      value: plan.weeklyIncreaseKg == 0 ? 'Off' : '+${fmtKg(plan.weeklyIncreaseKg)} kg / wk',
                      onTap: () async {
                        final kg = await _pick<double>(context, 'Add weight each week', const [0, 1.25, 2.5, 5], (k) => k == 0 ? 'Off' : '+${fmtKg(k)} kg', plan.weeklyIncreaseKg);
                        if (kg != null) n.setLength(weeklyIncreaseKg: kg);
                      },
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  Expanded(child: _SettingTile(label: 'DELOAD', value: plan.deloadWeek == null ? 'None' : 'Week ${plan.deloadWeek}')),
                ]),
                const SizedBox(height: Space.l),
                for (var wd = 1; wd <= 7; wd++)
                  if (plan.dayOn(wd) case final day?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.s),
                      child: _TrainingDayCard(day: day, onRemove: () => n.removeDay(day.id)),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.s),
                      child: _RestDayRow(weekday: wd, onAdd: () => n.addDay(wd)),
                    ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: planAsync.value == null
          ? null
          : BottomActionBar(children: [
              AppButton(label: fromSetup ? 'Save & start plan' : 'Done', onPressed: () => context.go(RouteNames.plan)),
            ]),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onTap;
  const _SettingTile({required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(10),
        radius: Radii.input,
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: context.type.label.copyWith(fontSize: 10.5)),
          const SizedBox(height: 2),
          Text(value, style: context.type.bodyStrong.copyWith(fontSize: 13.5), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      );
}

class _TrainingDayCard extends StatefulWidget {
  final PlanDay day;
  final VoidCallback onRemove;
  const _TrainingDayCard({required this.day, required this.onRemove});

  @override
  State<_TrainingDayCard> createState() => _TrainingDayCardState();
}

class _TrainingDayCardState extends State<_TrainingDayCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = widget.day;
    return AppCard(
      padding: const EdgeInsets.all(Space.m),
      child: Column(children: [
        Row(children: [
          _DayBadge(weekday: d.weekday, color: c.forGroup(d.exercises.firstOrNull?.group.index ?? 0)),
          const SizedBox(width: 10),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(d.focus.isEmpty ? d.name : '${d.name} · ${d.focus}', style: context.type.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(d.summary, style: context.type.caption),
              ]),
            ),
          ),
          TextButton(
            onPressed: () => context.push(RouteNames.planDay(d.id)),
            style: TextButton.styleFrom(backgroundColor: c.primarySoft, foregroundColor: c.tint, minimumSize: const Size(56, 40)),
            child: const Text('Edit', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          PopupMenuButton<String>(
            tooltip: 'More for ${weekdayLong[d.weekday - 1]}',
            onSelected: (_) => widget.onRemove(),
            itemBuilder: (_) => const [PopupMenuItem(value: 'rest', child: Text('Make it a rest day'))],
          ),
        ]),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(top: Space.s, left: 48),
            child: Column(children: [
              for (final e in d.exercises)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: c.surfaceLow, borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    Expanded(child: Text(e.name, style: context.type.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600))),
                    Text(e.summary, style: context.type.caption),
                  ]),
                ),
            ]),
          ),
      ]),
    );
  }
}

class _RestDayRow extends StatelessWidget {
  final int weekday;
  final VoidCallback onAdd;
  const _RestDayRow({required this.weekday, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: 6),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(Radii.button), border: Border.all(color: c.border)),
      child: Row(children: [
        _DayBadge(weekday: weekday, color: c.text.withValues(alpha: 0.06), textColor: c.textMuted),
        const SizedBox(width: 10),
        Expanded(child: Text('Rest day', style: context.type.muted.copyWith(fontWeight: FontWeight.w600))),
        TextButton(onPressed: onAdd, child: const Text('+ Add workout')),
      ]),
    );
  }
}

class _DayBadge extends StatelessWidget {
  final int weekday;
  final Color color;
  final Color? textColor;
  const _DayBadge({required this.weekday, required this.color, this.textColor});

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
        child: Text(
          weekdayShort[weekday - 1].toUpperCase(),
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: textColor ?? context.colors.onAccent),
        ),
      );
}
