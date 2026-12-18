import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';

/// A selectable card with a title and one line under it (goals, plan templates).
class OptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const OptionCard({super.key, required this.title, required this.subtitle, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.primarySoft : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.button),
          side: BorderSide(color: selected ? c.tint : c.border, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.button),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: context.type.bodyStrong),
                const SizedBox(height: 3),
                Text(subtitle, style: context.type.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two-column grid of [OptionCard]s.
class OptionGrid<T> extends StatelessWidget {
  final List<T> items;
  final String Function(T) title;
  final String Function(T) subtitle;
  final T selected;
  final ValueChanged<T> onSelect;

  const OptionGrid({super.key, required this.items, required this.title, required this.subtitle, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: Space.s,
        crossAxisSpacing: Space.s,
        childAspectRatio: 2.3,
        children: [
          for (final i in items) OptionCard(title: title(i), subtitle: subtitle(i), selected: i == selected, onTap: () => onSelect(i)),
        ],
      );
}
