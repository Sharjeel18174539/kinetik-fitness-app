import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../utils/extensions/context_extensions.dart';

/// The app's card: surface colour, hairline border, rounded corners. Tappable when [onTap] is set.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// Border colour when the card is the selected or highlighted one.
  final Color? highlight;
  final Color? color;
  final Gradient? gradient;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.l),
    this.onTap,
    this.highlight,
    this.color,
    this.gradient,
    this.radius = Radii.card,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: highlight ?? c.border, width: highlight == null ? 1 : 1.5),
    );
    return Material(
      color: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: ShapeDecoration(shape: shape, color: gradient == null ? (color ?? c.surface) : null, gradient: gradient),
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// A small stat: big number on top, label under it.
class StatTile extends StatelessWidget {
  final String value;
  final String label;
  const StatTile({super.key, required this.value, required this.label});

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.all(Space.m),
        radius: Radii.button,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: context.type.number, maxLines: 1),
            const SizedBox(height: 2),
            Text(label, style: context.type.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      );
}
