import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/extensions/context_extensions.dart';
import '../../../../core/widgets/buttons/app_buttons.dart';
import '../../../../core/widgets/cards/app_card.dart';
import '../../domain/entities/training_mode.dart';
import '../providers/onboarding_providers.dart';

/// First launch: "just work out" or "build my own plan".
class ChoosePathScreen extends ConsumerWidget {
  const ChoosePathScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    void choose(TrainingMode m) {
      ref.read(trainingModeProvider.notifier).choose(m);
      m == TrainingMode.quick ? context.go(RouteNames.home) : context.go(RouteNames.planGoal);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.page, Space.l, Space.page, Space.xl),
          children: [
            Row(children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(9)),
                child: Icon(Icons.bolt_rounded, color: c.onAccent, size: 20),
              ),
              const SizedBox(width: Space.s),
              Text(AppConstants.appName, style: context.type.heading.copyWith(letterSpacing: 1.5)),
            ]),
            const SizedBox(height: Space.xxl),
            Text('How do you want\nto train?', style: context.type.display.copyWith(fontSize: 32)),
            const SizedBox(height: Space.s),
            Text('Pick one now. You can switch any time; nothing is lost.', style: context.type.muted),
            const SizedBox(height: Space.xl),
            _PathCard(
              icon: Icons.play_arrow_rounded,
              iconBg: c.accent,
              iconFg: c.onAccent,
              badge: 'NO SETUP',
              badgeColor: c.accentText,
              border: c.accent,
              title: 'Just work out',
              body: 'Choose how much time you have, press start. We pick the exercises.',
              points: const ['5 – 45 minute ready-made sessions', 'Filter by body part or equipment', 'Guided timer and rest breaks'],
              button: AppButton.accent(label: 'Start training now', icon: Icons.arrow_forward_rounded, onPressed: () => choose(TrainingMode.quick)),
            ),
            const SizedBox(height: Space.l),
            _PathCard(
              icon: Icons.calendar_month_rounded,
              iconBg: c.primarySoft,
              iconFg: c.tint,
              badge: 'FULL CONTROL',
              badgeColor: c.tint,
              title: 'Build my own plan',
              body: 'Set your goal, training days, exercises, sets, reps, weight and rest: all of it.',
              points: const ['Weekly schedule with rest days', 'Supersets, warm-up and drop sets', 'Weight progression week by week'],
              button: AppButton.outline(label: 'Set up my plan · 2 min', onPressed: () => choose(TrainingMode.plan)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg, iconFg, badgeColor;
  final Color? border;
  final String badge, title, body;
  final List<String> points;
  final Widget button;

  const _PathCard({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.badge,
    required this.badgeColor,
    this.border,
    required this.title,
    required this.body,
    required this.points,
    required this.button,
  });

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.colors;
    return AppCard(
      radius: Radii.hero,
      padding: const EdgeInsets.all(Space.xl),
      highlight: border,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(15)),
            child: Icon(icon, color: iconFg),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: badgeColor.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(Radii.chip)),
            child: Text(badge, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: badgeColor)),
          ),
        ]),
        const SizedBox(height: Space.m),
        Text(title, style: context.type.title.copyWith(fontSize: 22)),
        const SizedBox(height: Space.xs),
        Text(body, style: context.type.muted),
        const SizedBox(height: Space.m),
        for (final p in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Icon(Icons.check_rounded, size: 17, color: c.accentText),
              const SizedBox(width: Space.s),
              Expanded(child: Text(p, style: context.type.body.copyWith(fontSize: 13))),
            ]),
          ),
        const SizedBox(height: Space.s),
        button,
      ]),
    );
  }
}
