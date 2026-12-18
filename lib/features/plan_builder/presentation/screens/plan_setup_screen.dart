import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/inputs/choice_chip_pill.dart';
import '../../../../core/widgets/inputs/segmented_pills.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../../core/widgets/layout/step_header.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../domain/entities/plan_preferences.dart';
import '../providers/plan_providers.dart';
import '../widgets/option_card.dart';

/// Plan setup, step 2: where, with what, what to focus on and what to avoid, how to start.
class PlanSetupScreen extends ConsumerStatefulWidget {
  const PlanSetupScreen({super.key});

  @override
  ConsumerState<PlanSetupScreen> createState() => _PlanSetupScreenState();
}

class _PlanSetupScreenState extends ConsumerState<PlanSetupScreen> {
  bool _busy = false;

  Future<void> _generate() async {
    final hasPlan = ref.read(activePlanProvider).value != null;
    if (hasPlan) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Replace your plan?'),
          content: const Text('Your current plan and its edits will be replaced. Your workout history stays.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Replace')),
          ],
        ),
      );
      if (ok != true) return;
    }
    setState(() => _busy = true);
    final error = await ref.read(activePlanProvider.notifier).createFrom(ref.read(planDraftProvider));
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) return context.showSnack(error);
    context.go(RouteNames.planWeekAfterSetup);
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(planDraftProvider);
    final n = ref.read(planDraftProvider.notifier);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xl),
          children: [
            const StepHeader(step: 2, total: 3),
            const SizedBox(height: Space.l),
            Text('Equipment & focus', style: context.type.title),
            const SizedBox(height: Space.xs),
            Text('We only suggest exercises you can actually do.', style: context.type.muted),
            const SizedBox(height: Space.xl),
            const SectionLabel('Where do you train?'),
            SegmentedPills<TrainingPlace>(items: TrainingPlace.values, labelOf: (t) => t.label, selected: p.place, onSelect: n.setPlace),
            const SizedBox(height: Space.xl),
            const SectionLabel('Equipment you have', trailing: 'bodyweight is always included'),
            PillWrap<Equipment>(
              items: Equipment.values.where((e) => e != Equipment.bodyweight).toList(),
              labelOf: (e) => e.label,
              isSelected: p.equipment.contains,
              onTap: n.toggleEquipment,
            ),
            const SizedBox(height: Space.xl),
            const SectionLabel('Focus more on', trailing: 'optional'),
            PillWrap<MuscleGroup>(
              items: MuscleGroup.trainable,
              labelOf: (g) => g.label,
              isSelected: p.focus.contains,
              onTap: n.toggleFocus,
              tone: PillTone.accent,
            ),
            const SizedBox(height: Space.xl),
            const SectionLabel("Pain or injury? We'll avoid it"),
            Wrap(spacing: 7, runSpacing: 7, children: [
              for (final j in Joint.values)
                ChoicePill(label: j.label, selected: p.avoid.contains(j), onTap: () => n.toggleAvoid(j), tone: PillTone.danger),
              ChoicePill(label: 'None', selected: p.avoid.isEmpty, onTap: n.clearAvoid, tone: PillTone.neutral),
            ]),
            const SizedBox(height: Space.xl),
            const SectionLabel('How to start the plan'),
            OptionGrid<PlanTemplate>(
              items: PlanTemplate.values,
              title: (t) => t.label,
              subtitle: (t) => t.blurb,
              selected: p.template,
              onSelect: n.setTemplate,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(children: [
        AppButton(
          label: _busy ? 'Building your plan…' : (p.template == PlanTemplate.blank ? 'Create empty plan' : 'Generate my plan'),
          onPressed: _busy ? null : _generate,
        ),
      ]),
    );
  }
}
