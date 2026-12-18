import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../providers/history_providers.dart';

/// Monday..Sunday with a filled square on each day there was a workout.
class WeekStrip extends ConsumerWidget {
  const WeekStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final week = ref.watch(thisWeekProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${week.workouts} workout${week.workouts == 1 ? '' : 's'} · ${week.minutes} min', style: context.type.caption),
          const SizedBox(height: Space.m),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Semantics(
                    label: '${weekdayLong[i]}: ${week.days[i] ? 'trained' : 'no workout'}',
                    excludeSemantics: true,
                    child: Column(children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: week.days[i] ? c.accent : c.text.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: week.days[i] ? null : Border.all(color: c.border),
                        ),
                        child: week.days[i] ? Icon(Icons.check_rounded, size: 18, color: c.onAccent) : null,
                      ),
                      const SizedBox(height: 6),
                      Text(weekdayLetter[i], style: context.type.caption.copyWith(fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
