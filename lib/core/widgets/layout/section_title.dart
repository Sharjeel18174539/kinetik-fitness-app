import 'package:flutter/material.dart';

import '../../utils/extensions/context_extensions.dart';

/// An upper-case section label with an optional trailing note or action.
class SectionLabel extends StatelessWidget {
  final String text;
  final String? trailing;
  final Color? trailingColor;
  final VoidCallback? onTrailing;

  const SectionLabel(this.text, {super.key, this.trailing, this.trailingColor, this.onTrailing});

  @override
  Widget build(BuildContext context) {
    final t = trailing;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(text.toUpperCase(), style: context.type.label)),
          if (t != null)
            onTrailing == null
                ? Text(t, style: context.type.caption.copyWith(color: trailingColor, fontWeight: FontWeight.w700))
                : TextButton(
                    onPressed: onTrailing,
                    style: TextButton.styleFrom(foregroundColor: trailingColor ?? context.colors.accentText, padding: EdgeInsets.zero, minimumSize: const Size(48, 32)),
                    child: Text(t, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                  ),
        ],
      ),
    );
  }
}

/// A heading for a group of cards ("Or pick a body part").
class SectionTitle extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: context.type.heading)),
            if (action != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(foregroundColor: context.colors.accentText, minimumSize: const Size(48, 36)),
                child: Text(action!, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      );
}
