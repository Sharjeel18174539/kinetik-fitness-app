import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../utils/extensions/context_extensions.dart';

enum AppButtonStyle {
  /// Lime: start training.
  accent,

  /// Purple: save / continue in the plan builder.
  primary,

  /// Outlined: the secondary choice.
  outline,
}

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final IconData? icon;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.icon,
    this.height = 54,
  });

  const AppButton.accent({super.key, required this.label, required this.onPressed, this.icon, this.height = 54})
      : style = AppButtonStyle.accent;

  const AppButton.outline({super.key, required this.label, required this.onPressed, this.icon, this.height = 54})
      : style = AppButtonStyle.outline;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, side) = switch (style) {
      AppButtonStyle.accent => (c.accent, c.onAccent, BorderSide.none),
      AppButtonStyle.primary => (c.primary, c.onPrimary, BorderSide.none),
      AppButtonStyle.outline => (Colors.transparent, c.text, BorderSide(color: c.border, width: 1.5)),
    };
    return SizedBox(
      height: height,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: c.surface,
          disabledForegroundColor: c.textMuted,
          side: side,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.button)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          padding: const EdgeInsets.symmetric(horizontal: Space.l),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: Space.s)],
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}

/// A square icon button with a visible outline and a required label for screen readers.
class AppIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final Color? background;
  final Color? foreground;

  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 44,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: size * 0.45),
        style: IconButton.styleFrom(
          backgroundColor: background ?? c.surface,
          foregroundColor: foreground ?? c.text,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(size * 0.32),
            side: background == null ? BorderSide(color: c.border) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
