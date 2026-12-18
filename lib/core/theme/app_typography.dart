import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The app's text styles, built from the active colours.
class AppText {
  final AppColors c;
  const AppText(this.c);

  TextStyle get display => TextStyle(fontSize: 30, height: 1.1, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: c.text);
  TextStyle get title => TextStyle(fontSize: 24, height: 1.15, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: c.text);
  TextStyle get heading => TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text);
  TextStyle get body => TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w500, color: c.text);
  TextStyle get bodyStrong => TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: c.text);
  TextStyle get muted => TextStyle(fontSize: 13, height: 1.45, color: c.textMuted);
  TextStyle get caption => TextStyle(fontSize: 12, color: c.textMuted);

  /// Small upper-case section label.
  TextStyle get label => TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: c.textMuted);

  /// Big numbers: timers, stats.
  TextStyle get number => TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: c.text, fontFeatures: const [FontFeature.tabularFigures()]);
}
