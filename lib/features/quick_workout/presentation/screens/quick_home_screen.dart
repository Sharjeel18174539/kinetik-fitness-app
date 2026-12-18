import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_provider.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../../../core/widgets/inputs/choice_chip_pill.dart';
import '../../../../core/widgets/layout/section_title.dart';
import '../../../exercises/domain/entities/exercise.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../history/presentation/widgets/week_strip.dart';
import '../../domain/entities/quick_workout.dart';
import '../providers/quick_workout_providers.dart';
import '../widgets/quick_pick_card.dart';

/// Home for people who just want to train: time, body part, start.
class QuickHomeScreen extends ConsumerWidget {
  const QuickHomeScreen({super.key});

  static const focuses = [
    MuscleGroup.fullBody,
    MuscleGroup.core,
    MuscleGroup.arms,
    MuscleGroup.legs,
    MuscleGroup.chest,
    MuscleGroup.back,
    MuscleGroup.mobility,
    MuscleGroup.cardio,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(quickRequestProvider);
    final notifier = ref.read(quickRequestProvider.notifier);
    final streak = ref.watch(currentStreakProvider);
    final hour = ref.watch(clockProvider)().hour;
    final greeting = hour < 12 ? 'Good morning' : (hour < 17 ? 'Good afternoon' : 'Good evening');

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.xxl),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(greeting, style: context.type.muted),
                    Text('Ready to move?', style: context.type.title),
                  ]),
                ),
                if (streak > 0) _StreakChip(days: streak),
              ],
            ),
            const SizedBox(height: Space.xl),
            const SectionLabel('How much time do you have?'),
            _TimeGrid(selected: request.minutes, onSelect: notifier.setMinutes),
            const SizedBox(height: Space.l),
            QuickPickCard(
              onStart: () => context.push(RouteNames.quickPreview),
              onShuffle: notifier.shuffle,
            ),
            const SizedBox(height: Space.xl),
            SectionTitle('Or pick a body part', action: 'See all', onAction: () => context.go(RouteNames.explore)),
            _FocusGrid(selected: request.focus, onSelect: notifier.setFocus),
            const SizedBox(height: Space.xl),
            const SectionLabel('What do you have?'),
            _EquipmentRow(request: request, notifier: notifier),
            const SizedBox(height: Space.xl),
            const SectionLabel('This week'),
            const WeekStrip(),
          ],
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  final int days;
  const _StreakChip({required this.days});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Radii.chip),
          border: Border.all(color: context.colors.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.local_fire_department_rounded, size: 17, color: context.colors.warning),
          const SizedBox(width: 5),
          Text('$days day streak', style: context.type.bodyStrong.copyWith(fontSize: 13)),
        ]),
      );
}

class _TimeGrid extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  const _TimeGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        for (final (i, m) in AppConstants.quickDurations.indexed) ...[
          if (i > 0) const SizedBox(width: Space.s),
          Expanded(
            child: Semantics(
              button: true,
              selected: m == selected,
              label: '$m minutes',
              excludeSemantics: true,
              child: Material(
                color: m == selected ? c.accent : c.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Radii.button),
                  side: BorderSide(color: m == selected ? c.accent : c.border),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(Radii.button),
                  onTap: () => onSelect(m),
                  child: SizedBox(
                    height: 62,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('$m', style: context.type.number.copyWith(fontSize: 19, color: m == selected ? c.onAccent : c.text)),
                      Text('min', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: m == selected ? c.onAccent : c.textMuted)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FocusGrid extends StatelessWidget {
  final MuscleGroup selected;
  final ValueChanged<MuscleGroup> onSelect;
  const _FocusGrid({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: Space.s,
      crossAxisSpacing: Space.s,
      childAspectRatio: 0.95,
      children: [
        for (final g in QuickHomeScreen.focuses)
          Semantics(
            selected: g == selected,
            child: AppCard(
              padding: const EdgeInsets.all(Space.s),
              radius: Radii.button,
              highlight: g == selected ? c.primary : null,
              color: g == selected ? c.primarySoft : null,
              onTap: () => onSelect(g),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(color: c.forGroup(g.index), borderRadius: BorderRadius.circular(8)),
                  ),
                  const SizedBox(height: 7),
                  Text(g == MuscleGroup.core ? 'Abs' : g.label, style: context.type.bodyStrong.copyWith(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _EquipmentRow extends StatelessWidget {
  final QuickRequest request;
  final QuickRequestNotifier notifier;
  const _EquipmentRow({required this.request, required this.notifier});

  static const _offered = [Equipment.dumbbells, Equipment.bands, Equipment.kettlebell, Equipment.pullUpBar];

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PillWrap<Equipment>(
            items: _offered,
            labelOf: (e) => e.label,
            isSelected: request.equipment.contains,
            onTap: notifier.toggleEquipment,
          ),
          const SizedBox(height: Space.s),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: request.quietOnly,
            onChanged: notifier.setQuiet,
            title: Text('Quiet moves only', style: context.type.bodyStrong),
            subtitle: Text('No jumping: good for flats and late nights', style: context.type.caption),
          ),
          if (request.equipment.isEmpty) Text('Nothing selected: bodyweight only.', style: context.type.caption),
          const SizedBox(height: Space.s),
          AppButton.outline(label: 'Customise this workout', icon: Icons.tune_rounded, onPressed: () => context.push(RouteNames.quickPreview), height: 46),
        ],
      );
}
