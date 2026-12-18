import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/feedback/empty_view.dart';
import '../../../../core/widgets/feedback/error_view.dart';
import '../../../../core/widgets/inputs/choice_chip_pill.dart';
import '../../../../core/widgets/inputs/search_field.dart';
import '../../../../core/widgets/layout/bottom_action_bar.dart';
import '../../../../core/widgets/layout/step_header.dart';
import '../../domain/entities/exercise.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_tile.dart';

/// Browse the catalog (Explore tab), or pick exercises for a plan day.
/// In pick mode the screen pops with the chosen exercise ids.
class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  /// Set in pick mode: the day the exercises go to, shown in the header.
  final String? pickFor;
  const ExerciseLibraryScreen({super.key, this.pickFor});

  bool get picking => pickFor != null;

  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final _picked = <String>[];

  void _toggle(Exercise e) => setState(() => _picked.contains(e.id) ? _picked.remove(e.id) : _picked.add(e.id));

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(libraryFilterProvider);
    final notifier = ref.read(libraryFilterProvider.notifier);
    final results = ref.watch(libraryResultsProvider);
    final n = _picked.length;

    return Scaffold(
      body: SafeArea(
        bottom: !widget.picking,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, Space.s, Space.page, Space.m),
              child: widget.picking
                  ? PageHeader(title: 'Add exercises', overline: 'to ${widget.pickFor}', backIcon: Icons.close_rounded)
                  : Text('Explore', style: context.type.title),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.page),
              child: SearchField(hint: 'Search exercises', onChanged: notifier.setText),
            ),
            const SizedBox(height: Space.m),
            PillRow<MuscleGroup?>(
              items: const [null, ...MuscleGroup.values],
              labelOf: (g) => g?.label ?? 'All',
              selected: filter.group,
              onSelect: notifier.setGroup,
            ),
            const SizedBox(height: Space.s),
            PillRow<Equipment?>(
              items: const [null, ...Equipment.values],
              labelOf: (e) => e?.label ?? 'All gear',
              selected: filter.equipment,
              onSelect: notifier.setEquipment,
              tone: PillTone.primary,
            ),
            const SizedBox(height: Space.m),
            Expanded(
              child: results.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => ErrorView(message: '$e', onRetry: () => ref.invalidate(exerciseCatalogProvider)),
                data: (list) => list.isEmpty
                    ? const EmptyView(icon: Icons.search_off_rounded, title: 'No exercises match', message: 'Try another muscle or equipment.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xl),
                        itemCount: list.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(height: 7),
                        itemBuilder: (_, i) {
                          if (i == 0) return Text('${list.length} RESULTS', style: context.type.label);
                          final e = list[i - 1];
                          return ExerciseTile(
                            exercise: e,
                            selected: widget.picking ? _picked.contains(e.id) : null,
                            onTap: widget.picking ? () => _toggle(e) : () => showExerciseDetails(context, e),
                            trailing: widget.picking ? null : Icon(Icons.info_outline_rounded, color: context.colors.textMuted),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.picking
          ? BottomActionBar(children: [
              AppButton(
                label: n == 0 ? 'Select exercises to add' : 'Add $n exercise${n == 1 ? '' : 's'}',
                onPressed: n == 0 ? null : () => context.pop(List<String>.of(_picked)),
              ),
            ])
          : null,
    );
  }
}
