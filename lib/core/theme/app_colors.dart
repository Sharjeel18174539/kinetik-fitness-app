import 'package:flutter/material.dart';

/// Brand palette as a ThemeExtension, so widgets read colours from the active
/// theme (dark is the signature look; light is supported).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceLow,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.tint,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
  });

  /// Page background.
  final Color bg;

  /// Cards, inputs, chips.
  final Color surface;

  /// Rows inside a card.
  final Color surfaceLow;
  final Color border;
  final Color text;
  final Color textMuted;

  /// Purple: plan-builder actions. White text on it passes 4.5:1.
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;

  /// Purple used for text and icons on [bg].
  final Color tint;

  /// Lime: "start training" actions.
  final Color accent;
  final Color onAccent;

  /// Lime used for text on [bg] (darker in light mode so it stays readable).
  final Color accentText;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  static const dark = AppColors(
    bg: Color(0xFF090A0F),
    surface: Color(0xFF1A1E2A),
    surfaceLow: Color(0xFF131620),
    border: Color(0x1AFFFFFF),
    text: Color(0xFFFFFFFF),
    textMuted: Color(0xFFA5A9B8),
    primary: Color(0xFF7C4DFF),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0x2E7C4DFF),
    tint: Color(0xFFB79BFF),
    accent: Color(0xFFB9FF66),
    onAccent: Color(0xFF0B0C10),
    accentText: Color(0xFFB9FF66),
    success: Color(0xFF42D69A),
    warning: Color(0xFFFFB84D),
    danger: Color(0xFFFF8597),
    info: Color(0xFF54B9FF),
  );

  static const light = AppColors(
    bg: Color(0xFFF3F3F8),
    surface: Color(0xFFFFFFFF),
    surfaceLow: Color(0xFFF0F0F6),
    border: Color(0x1A10121A),
    text: Color(0xFF10121A),
    textMuted: Color(0xFF5D6273),
    primary: Color(0xFF6A3BEB),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0x226A3BEB),
    tint: Color(0xFF5A2FD6),
    accent: Color(0xFFB9FF66),
    onAccent: Color(0xFF0B0C10),
    accentText: Color(0xFF3F7A00),
    success: Color(0xFF13A76C),
    warning: Color(0xFFB06A00),
    danger: Color(0xFFC92F4A),
    info: Color(0xFF1E78C2),
  );

  /// One colour per muscle group, for thumbnails and day badges.
  Color forGroup(int index) => [accent, info, tint, warning, success, danger][index % 6];

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) => t < 0.5 ? this : (other as AppColors? ?? this);
}
