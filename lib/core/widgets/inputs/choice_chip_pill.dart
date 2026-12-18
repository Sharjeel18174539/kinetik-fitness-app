import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../utils/extensions/context_extensions.dart';

enum PillTone { primary, accent, danger, neutral }

/// A rounded, toggleable chip. Reads as a toggle button to screen readers.
class ChoicePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final PillTone tone;

  const ChoicePill({super.key, required this.label, required this.selected, required this.onTap, this.tone = PillTone.primary});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, border) = !selected
        ? (c.surface, c.text, c.border)
        : switch (tone) {
            PillTone.primary => (c.primary, c.onPrimary, c.primary),
            PillTone.accent => (c.accent, c.onAccent, c.accent),
            PillTone.danger => (c.danger.withValues(alpha: 0.16), c.danger, c.danger),
            PillTone.neutral => (c.text, c.bg, c.text),
          };
    return Semantics(
      button: true,
      toggled: selected,
      child: Material(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(label, style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }
}

/// A wrap of [ChoicePill]s for a multi- or single-select list.
class PillWrap<T> extends StatelessWidget {
  final List<T> items;
  final String Function(T) labelOf;
  final bool Function(T) isSelected;
  final ValueChanged<T> onTap;
  final PillTone tone;

  const PillWrap({
    super.key,
    required this.items,
    required this.labelOf,
    required this.isSelected,
    required this.onTap,
    this.tone = PillTone.primary,
  });

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final i in items) ChoicePill(label: labelOf(i), selected: isSelected(i), onTap: () => onTap(i), tone: tone),
        ],
      );
}

/// A horizontally scrolling row of single-select pills.
class PillRow<T> extends StatelessWidget {
  final List<T> items;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelect;
  final PillTone tone;

  const PillRow({super.key, required this.items, required this.labelOf, required this.selected, required this.onSelect, this.tone = PillTone.neutral});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Space.page),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 7),
          itemBuilder: (_, i) => ChoicePill(
            label: labelOf(items[i]),
            selected: items[i] == selected,
            onTap: () => onSelect(items[i]),
            tone: tone,
          ),
        ),
      );
}
