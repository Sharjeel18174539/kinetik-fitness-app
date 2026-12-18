import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../utils/extensions/context_extensions.dart';

/// A one-of-N segmented control in a rounded track.
class SegmentedPills<T> extends StatelessWidget {
  final List<T> items;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelect;

  const SegmentedPills({super.key, required this.items, required this.labelOf, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.xs),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(Radii.input)),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: item == selected,
                child: Material(
                  color: item == selected ? c.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(11),
                    onTap: () => onSelect(item),
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: Text(
                          labelOf(item),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: item == selected ? c.onPrimary : c.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
