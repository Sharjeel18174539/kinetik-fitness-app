import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../providers/quick_workout_providers.dart';

/// "Today's pick for you": the generated workout with its numbers and a start button.
class QuickPickCard extends ConsumerWidget {
  final VoidCallback onStart;
  final VoidCallback onShuffle;
  const QuickPickCard({super.key, required this.onStart, required this.onShuffle});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final workout = ref.watch(quickWorkoutProvider);
    return AppCard(
      radius: Radii.hero,
      padding: const EdgeInsets.all(Space.xl),
      highlight: c.tint.withValues(alpha: 0.4),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.alphaBlend(c.primary.withValues(alpha: 0.28), c.surface), c.surface],
      ),
      child: workout.when(
        skipLoadingOnReload: true,
        loading: () => const SizedBox(height: 170, child: Center(child: CircularProgressIndicator())),
        error: (e, _) => Text('Could not build a workout: $e', style: context.type.muted),
        data: (w) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("TODAY'S PICK FOR YOU", style: context.type.label.copyWith(color: c.accentText, fontSize: 11)),
            const SizedBox(height: 6),
            Text(w.title, style: context.type.title),
            const SizedBox(height: Space.m),
            Wrap(spacing: Space.l, runSpacing: Space.xs, children: [
              _Meta(Icons.schedule_rounded, '${w.request.minutes} min'),
              _Meta(Icons.format_list_bulleted_rounded, '${w.moveCount} moves'),
              _Meta(Icons.local_fire_department_outlined, '~${w.estimatedKcal} kcal'),
            ]),
            const SizedBox(height: Space.m),
            Wrap(spacing: 6, runSpacing: 6, children: [
              _Tag(w.needsEquipment ? 'Uses equipment' : 'No equipment'),
              _Tag(switch (w.intensity) { 1 => 'Easy', 3 => 'Hard', _ => 'Beginner friendly' }),
              if (w.isQuiet) const _Tag('Low noise'),
            ]),
            const SizedBox(height: Space.l),
            Row(children: [
              Expanded(child: AppButton.accent(label: 'Start workout', icon: Icons.play_arrow_rounded, onPressed: onStart, height: 52)),
              const SizedBox(width: 10),
              AppIconButton(icon: Icons.shuffle_rounded, tooltip: 'Different exercises', onPressed: onShuffle, size: 52, background: Colors.transparent),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Meta(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: context.colors.textMuted),
        const SizedBox(width: 5),
        Text(text, style: context.type.body.copyWith(fontSize: 13)),
      ]);
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag(this.text);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: context.colors.text.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(Radii.chip)),
        child: Text(text, style: context.type.caption.copyWith(fontWeight: FontWeight.w700, color: context.colors.text)),
      );
}
