import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../utils/extensions/context_extensions.dart';

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  const EmptyView({super.key, required this.icon, required this.title, this.message, this.action});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(Space.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44, color: context.colors.textMuted),
              const SizedBox(height: Space.m),
              Text(title, style: context.type.heading, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: Space.xs),
                Text(message!, style: context.type.muted, textAlign: TextAlign.center),
              ],
              if (action != null) ...[const SizedBox(height: Space.l), action!],
            ],
          ),
        ),
      );
}
