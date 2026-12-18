import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/inputs/segmented_pills.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../../core/widgets/layout/step_header.dart';
import '../../domain/entities/plan_preferences.dart';
import '../providers/plan_providers.dart';
import '../widgets/option_card.dart';

/// Plan setup, step 1: goal, experience, training days, session length.
class PlanGoalScreen extends ConsumerWidget {
  const PlanGoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(planDraftProvider);
    final n = ref.read(planDraftProvider.notifier);
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xl),
          children: [
            StepHeader(step: 1, total: 3, onBack: () => context.canPop() ? context.pop() : context.go(RouteNames.welcome)),
            const SizedBox(height: Space.l),
            Text('Goal & schedule', style: context.type.title),
            const SizedBox(height: Space.xs),
            Text('This shapes the starting plan. You can edit every day later.', style: context.type.muted),
            const SizedBox(height: Space.xl),
            const SectionLabel('Main goal'),
            OptionGrid<PlanGoal>(
              items: PlanGoal.values,
              title: (g) => g.label,
              subtitle: (g) => g.blurb,
              selected: p.goal,
              onSelect: n.setGoal,
            ),
            const SizedBox(height: Space.xl),
            const SectionLabel('Experience'),
            SegmentedPills<ExperienceLevel>(items: ExperienceLevel.values, labelOf: (l) => l.label, selected: p.level, onSelect: n.setLevel),
            const SizedBox(height: Space.xl),
            SectionLabel('Training days', trailing: '${p.weekdays.length} days / week', trailingColor: c.accentText),
            Row(children: [
              for (var d = 1; d <= 7; d++) ...[
                if (d > 1) const SizedBox(width: 6),
                Expanded(child: _DayToggle(weekday: d, on: p.weekdays.contains(d), onTap: () => n.toggleDay(d))),
              ],
            ]),
            if (p.problem != null) ...[
              const SizedBox(height: Space.s),
              Text(p.problem!, style: context.type.caption.copyWith(color: c.danger)),
            ],
            const SizedBox(height: Space.xl),
            const SectionLabel('Time per session'),
            SegmentedPills<int>(
              items: AppConstants.sessionLengths,
              labelOf: (m) => '$m min',
              selected: p.sessionMinutes,
              onSelect: n.setMinutes,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(children: [
        AppButton(label: 'Continue', icon: Icons.arrow_forward_rounded, onPressed: p.problem == null ? () => context.push(RouteNames.planEquipment) : null),
      ]),
    );
  }
}

class _DayToggle extends StatelessWidget {
  final int weekday;
  final bool on;
  final VoidCallback onTap;
  const _DayToggle({required this.weekday, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      toggled: on,
      label: weekdayLong[weekday - 1],
      excludeSemantics: true,
      child: Material(
        color: on ? c.accent : c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13), side: BorderSide(color: on ? c.accent : c.border)),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(weekdayLetter[weekday - 1], style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: on ? c.onAccent : c.textMuted)),
            ),
          ),
        ),
      ),
    );
  }
}
