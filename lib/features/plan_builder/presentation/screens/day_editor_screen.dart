import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/clock_provider.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/feedback/empty_view.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/inputs/stepper_field.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../../core/widgets/layout/step_header.dart';
import '../../../exercises/presentation/widgets/exercise_tile.dart';
import '../../../workout_session/presentation/providers/session_providers.dart';
import '../../domain/entities/training_plan.dart';
import '../providers/plan_providers.dart';

/// One training day: every exercise with its sets (kg, reps or seconds, rest, set type), supersets and order.
class DayEditorScreen extends ConsumerWidget {
  final String dayId;
  const DayEditorScreen({super.key, required this.dayId});

  static const _rests = [30, 45, 60, 90, 120, 150, 180];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(activePlanProvider);
    final n = ref.read(activePlanProvider.notifier);
    return planAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: ErrorView(message: '$e')),
      data: (plan) {
        final day = plan?.dayById(dayId);
        if (plan == null || day == null) {
          return const Scaffold(body: EmptyView(icon: Icons.event_busy_rounded, title: 'This day is no longer in your plan'));
        }
        void save(PlanDay d) async {
          final error = await n.updateDay(d);
          if (error != null && context.mounted) context.showSnack(error);
        }

        final week = plan.weekOf(ref.read(clockProvider)());
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.m),
                  child: PageHeader(
                    title: day.name,
                    overline: '${weekdayLong[day.weekday - 1]} · week $week',
                    actions: [
                      AppIconButton(icon: Icons.edit_outlined, tooltip: 'Rename day', onPressed: () => _rename(context, day, save)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.page),
                  child: Wrap(spacing: Space.s, runSpacing: Space.s, children: [
                    _Chip('${day.setCount} sets'),
                    _Chip('~${day.estimatedMinutes} min'),
                    if (day.volume > 0) _Chip('Volume ${day.volume.round()} kg'),
                  ]),
                ),
                const SizedBox(height: Space.m),
                Expanded(
                  child: day.exercises.isEmpty
                      ? const EmptyView(
                          icon: Icons.fitness_center_rounded,
                          title: 'No exercises yet',
                          message: 'Tap "Add exercise" to build this day.',
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xl),
                          buildDefaultDragHandles: false,
                          itemCount: day.exercises.length,
                          onReorderItem: (a, b) => save(day.moveExercise(a, b)),
                          itemBuilder: (_, i) {
                            final e = day.exercises[i];
                            return _ExerciseCard(
                              key: ValueKey(e.id),
                              index: i,
                              exercise: e,
                              linkedFromPrevious: i > 0 && day.exercises[i - 1].supersetWithNext,
                              isLast: i == day.exercises.length - 1,
                              onChanged: (x) => save(day.updateExercise(x)),
                              onRemove: () => save(day.removeExercise(e.id)),
                              onToggleSuperset: () => save(day.toggleSuperset(i)),
                              rests: _rests,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: BottomActionBar(children: [
            AppButton.outline(
              label: '+ Add exercise',
              onPressed: () async {
                final ids = await context.push<List<String>>(RouteNames.pickExercises(day.name));
                if (ids != null && ids.isNotEmpty) {
                  final error = await n.addExercises(day.id, ids);
                  if (error != null && context.mounted) context.showSnack(error);
                }
              },
            ),
            AppButton.accent(
              label: 'Start',
              icon: Icons.play_arrow_rounded,
              onPressed: day.exercises.isEmpty
                  ? null
                  : () {
                      ref.read(sessionProvider.notifier).start(day.toSession(plan.name));
                      context.push(RouteNames.session);
                    },
            ),
          ]),
        );
      },
    );
  }

  Future<void> _rename(BuildContext context, PlanDay day, void Function(PlanDay) save) async {
    final ctrl = TextEditingController(text: day.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Day name'),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 30, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.isNotEmpty) save(day.copyWith(name: name));
  }
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Radii.chip),
          border: Border.all(color: context.colors.border),
        ),
        child: Text(text, style: context.type.caption.copyWith(color: context.colors.text)),
      );
}

class _ExerciseCard extends StatefulWidget {
  final int index;
  final PlannedExercise exercise;
  final bool linkedFromPrevious;
  final bool isLast;
  final ValueChanged<PlannedExercise> onChanged;
  final VoidCallback onRemove;
  final VoidCallback onToggleSuperset;
  final List<int> rests;

  const _ExerciseCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.linkedFromPrevious,
    required this.isLast,
    required this.onChanged,
    required this.onRemove,
    required this.onToggleSuperset,
    required this.rests,
  });

  @override
  State<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends State<_ExerciseCard> {
  late bool _open = widget.index == 0;

  PlannedExercise get e => widget.exercise;

  void _set(int i, PlannedSet s) => widget.onChanged(e.updateSet(i, s));

  int _nextRest(int current) {
    final i = widget.rests.indexOf(current);
    return widget.rests[(i + 1) % widget.rests.length];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final linked = widget.linkedFromPrevious || e.supersetWithNext;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (linked)
            Container(
              width: 4,
              margin: const EdgeInsets.only(right: Space.s),
              decoration: BoxDecoration(color: c.info, borderRadius: BorderRadius.circular(4)),
            ),
          Expanded(
            child: Material(
              color: c.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.card),
                side: BorderSide(color: _open ? c.tint.withValues(alpha: 0.5) : c.border, width: _open ? 1.5 : 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Space.m),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    ReorderableDragStartListener(
                      index: widget.index,
                      child: Padding(
                        padding: const EdgeInsets.only(right: Space.s),
                        child: Icon(Icons.drag_indicator_rounded, color: c.textMuted, semanticLabel: 'Drag to reorder'),
                      ),
                    ),
                    ExerciseThumb(group: e.group, size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _open = !_open),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          if (widget.linkedFromPrevious)
                            Text('SUPERSET · no rest between', style: context.type.label.copyWith(fontSize: 10, color: c.info)),
                          Text(e.name, style: context.type.bodyStrong.copyWith(fontSize: 15)),
                          Text(e.summary, style: context.type.caption),
                        ]),
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Options for ${e.name}',
                      onSelected: (v) => switch (v) {
                        'superset' => widget.onToggleSuperset(),
                        'remove' => widget.onRemove(),
                        _ => null,
                      },
                      itemBuilder: (_) => [
                        if (!widget.isLast)
                          PopupMenuItem(value: 'superset', child: Text(e.supersetWithNext ? 'Unlink superset' : 'Superset with next')),
                        const PopupMenuItem(value: 'remove', child: Text('Remove exercise')),
                      ],
                    ),
                  ]),
                  if (_open) ...[
                    const SizedBox(height: Space.m),
                    _SetHeader(timed: e.sets.firstOrNull?.isTimed ?? false),
                    for (final (i, s) in e.sets.indexed) _setRow(context, i, s),
                    const SizedBox(height: Space.s),
                    Row(children: [
                      Expanded(child: AppButton.outline(label: '+ Add set', onPressed: () => widget.onChanged(e.addSet()), height: 40)),
                    ]),
                    const SizedBox(height: 6),
                    Text('Tap a set number: W warm-up · D drop set. Tap rest to change it.', style: context.type.caption.copyWith(fontSize: 11)),
                  ],
                ]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _setRow(BuildContext context, int i, PlannedSet s) {
    final c = context.colors;
    final number = e.sets.take(i + 1).where((x) => x.kind != SetKind.warmup).length;
    final tagColor = switch (s.kind) { SetKind.warmup => c.warning, SetKind.drop => c.danger, SetKind.normal => c.text };
    return Dismissible(
      key: ValueKey('${e.id}-$i-${e.sets.length}'),
      direction: e.sets.length > 1 ? DismissDirection.endToStart : DismissDirection.none,
      onDismissed: (_) => widget.onChanged(e.removeSet(i)),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: Space.l),
        color: c.danger.withValues(alpha: 0.15),
        child: Icon(Icons.delete_outline_rounded, color: c.danger),
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          SizedBox(
            width: 40,
            height: 40,
            child: TextButton(
              onPressed: () => _set(i, s.copyWith(kind: s.kind.next)),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: tagColor.withValues(alpha: 0.12),
                foregroundColor: tagColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(s.kind == SetKind.normal ? '$number' : s.kind.tag, style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: StepperField(
              value: s.weightKg == null || s.weightKg == 0 ? '–' : fmtKg(s.weightKg!),
              semanticLabel: 'weight in kg',
              onMinus: (s.weightKg ?? 0) <= 0 ? null : () => _set(i, s.copyWith(weightKg: () => ((s.weightKg ?? 0) - AppConstants.weightStep).clamp(0, 999))),
              onPlus: () => _set(i, s.copyWith(weightKg: () => (s.weightKg ?? 0) + AppConstants.weightStep)),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: s.isTimed
                ? StepperField(
                    value: '${s.seconds}s',
                    semanticLabel: 'seconds',
                    onMinus: s.seconds! <= 10 ? null : () => _set(i, s.copyWith(seconds: s.seconds! - 5)),
                    onPlus: () => _set(i, s.copyWith(seconds: s.seconds! + 5)),
                  )
                : StepperField(
                    value: '${s.reps ?? 0}',
                    semanticLabel: 'reps',
                    onMinus: (s.reps ?? 0) <= 1 ? null : () => _set(i, s.copyWith(reps: (s.reps ?? 1) - 1)),
                    onPlus: () => _set(i, s.copyWith(reps: (s.reps ?? 0) + 1)),
                  ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 54,
            height: 40,
            child: TextButton(
              onPressed: () => _set(i, s.copyWith(restSeconds: _nextRest(s.restSeconds))),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, foregroundColor: c.text),
              child: Text('${s.restSeconds}s', semanticsLabel: 'Rest ${s.restSeconds} seconds, tap to change'),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SetHeader extends StatelessWidget {
  final bool timed;
  const _SetHeader({required this.timed});

  @override
  Widget build(BuildContext context) {
    final s = context.type.label.copyWith(fontSize: 10.5);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          SizedBox(width: 40, child: Text('SET', style: s)),
          const SizedBox(width: 6),
          Expanded(child: Text('KG', style: s, textAlign: TextAlign.center)),
          const SizedBox(width: 6),
          Expanded(child: Text(timed ? 'TIME' : 'REPS', style: s, textAlign: TextAlign.center)),
          const SizedBox(width: 6),
          SizedBox(width: 54, child: Text('REST', style: s, textAlign: TextAlign.center)),
        ]),
      ),
    );
  }
}
