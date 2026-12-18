import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_names.dart';
import '../../theme/app_spacing.dart';
import '../../utils/extensions/context_extensions.dart';
import '../buttons/app_buttons.dart';

/// Back where the person came from; Home when the screen was opened directly (nothing to go back to).
void _back(BuildContext context) => context.canPop() ? context.pop() : context.go(RouteNames.home);

/// Back button + a segmented progress bar + "2 / 3", for multi-step setup flows.
class StepHeader extends StatelessWidget {
  final int step;
  final int total;
  final VoidCallback? onBack;

  const StepHeader({super.key, required this.step, required this.total, this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        AppIconButton(icon: Icons.chevron_left_rounded, tooltip: 'Back', onPressed: onBack ?? () => _back(context)),
        const SizedBox(width: Space.m),
        Expanded(
          child: Semantics(
            label: 'Step $step of $total',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 5),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 5,
                      decoration: BoxDecoration(color: i < step ? c.tint : c.border, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: Space.m),
        Text('$step / $total', style: context.type.caption.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

/// Back button, a small overline and a title: the top of most pushed screens.
class PageHeader extends StatelessWidget {
  final String title;
  final String? overline;
  final List<Widget> actions;
  final IconData backIcon;
  final VoidCallback? onBack;

  const PageHeader({super.key, required this.title, this.overline, this.actions = const [], this.backIcon = Icons.chevron_left_rounded, this.onBack});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          AppIconButton(icon: backIcon, tooltip: backIcon == Icons.close_rounded ? 'Close' : 'Back', onPressed: onBack ?? () => _back(context)),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null) Text(overline!.toUpperCase(), style: context.type.label.copyWith(fontSize: 11.5)),
                Text(title, style: context.type.heading.copyWith(fontSize: 20), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          ...actions,
        ],
      );
}
