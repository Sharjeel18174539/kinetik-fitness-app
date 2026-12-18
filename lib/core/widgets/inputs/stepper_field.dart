import 'package:flutter/material.dart';

import '../../utils/extensions/context_extensions.dart';

/// A compact "− value +" control, used for kg and reps in the day editor.
class StepperField extends StatelessWidget {
  final String value;
  final String semanticLabel;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const StepperField({super.key, required this.value, required this.semanticLabel, this.onMinus, this.onPlus});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 40,
      decoration: BoxDecoration(color: c.surfaceLow, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          _btn(context, Icons.remove, 'Less $semanticLabel', onMinus),
          Expanded(
            child: Semantics(
              label: semanticLabel,
              value: value,
              child: Text(value, textAlign: TextAlign.center, style: context.type.bodyStrong),
            ),
          ),
          _btn(context, Icons.add, 'More $semanticLabel', onPlus),
        ],
      ),
    );
  }

  Widget _btn(BuildContext context, IconData icon, String tip, VoidCallback? onTap) => SizedBox(
        width: 32,
        height: 40,
        child: IconButton(
          tooltip: tip,
          padding: EdgeInsets.zero,
          onPressed: onTap,
          icon: Icon(icon, size: 16, color: context.colors.textMuted),
        ),
      );
}
