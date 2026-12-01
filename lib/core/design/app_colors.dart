import 'package:flutter/material.dart';

import 'palette.dart';

/// Every colour a widget is allowed to use, named by role rather than by hue.
///
/// Read it with `context.colors`. Two instances exist — [dark] and [light] —
/// and `ThemeData` carries whichever matches the current brightness, so a
/// widget never asks which theme it is in.
///
/// Contrast note: [textPrimary] and [textSecondary] both clear 4.5:1 against
/// [surface] and [background] in both themes. [textTertiary] does **not** —
/// it is for disabled controls, axis ticks and decorative glyphs, never for
/// body copy.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.primary,
    required this.primaryPressed,
    required this.primaryMuted,
    required this.onPrimary,
    required this.accent,
    required this.amber,
    required this.success,
    required this.error,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.shadow,
    required this.ringGradient,
    required this.chartSeries,
  });

  static const AppColors dark = AppColors(
    brightness: Brightness.dark,
    primary: Palette.primary,
    primaryPressed: Palette.primaryPressed,
    primaryMuted: Palette.primaryMuted,
    onPrimary: Palette.onBrand,
    accent: Palette.accent,
    amber: Palette.amber,
    success: Palette.success,
    error: Palette.error,
    background: Palette.darkBackground,
    surface: Palette.darkSurface,
    surfaceElevated: Palette.darkSurfaceElevated,
    surfaceAlt: Palette.darkSurfaceAlt,
    border: Palette.darkBorder,
    textPrimary: Palette.darkTextPrimary,
    textSecondary: Palette.darkTextSecondary,
    textTertiary: Palette.darkTextTertiary,
    shadow: Palette.darkShadow,
    ringGradient: Palette.ringGradient,
    chartSeries: Palette.chartSeries,
  );

  static const AppColors light = AppColors(
    brightness: Brightness.light,
    primary: Palette.primary,
    primaryPressed: Palette.primaryPressed,
    primaryMuted: Palette.primaryMuted,
    onPrimary: Palette.onBrand,
    accent: Palette.accent,
    amber: Palette.amber,
    success: Palette.success,
    error: Palette.error,
    background: Palette.lightBackground,
    surface: Palette.lightSurface,
    surfaceElevated: Palette.lightSurfaceElevated,
    surfaceAlt: Palette.lightSurfaceAlt,
    border: Palette.lightBorder,
    textPrimary: Palette.lightTextPrimary,
    textSecondary: Palette.lightTextSecondary,
    textTertiary: Palette.lightTextTertiary,
    shadow: Palette.lightShadow,
    ringGradient: Palette.ringGradient,
    chartSeries: Palette.chartSeries,
  );

  final Brightness brightness;

  final Color primary;
  final Color primaryPressed;
  final Color primaryMuted;
  final Color onPrimary;
  final Color accent;
  final Color amber;
  final Color success;
  final Color error;

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color surfaceAlt;
  final Color border;

  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  final Color shadow;

  final List<Color> ringGradient;
  final List<Color> chartSeries;

  bool get isDark => brightness == Brightness.dark;

  /// A 12%-opacity wash of [colour], for chip fills and icon haloes. One
  /// helper so the alpha value itself is not re-typed per widget.
  Color muted(Color colour) => colour.withValues(alpha: 0.12);

  /// A 24%-opacity wash, for a ring's unfilled track and divider accents.
  Color track(Color colour) => colour.withValues(alpha: 0.2);

  /// The nth chart series colour, wrapping rather than throwing so a longer
  /// data set degrades instead of crashing.
  Color series(int index) => chartSeries[index % chartSeries.length];

  @override
  AppColors copyWith({
    Brightness? brightness,
    Color? primary,
    Color? primaryPressed,
    Color? primaryMuted,
    Color? onPrimary,
    Color? accent,
    Color? amber,
    Color? success,
    Color? error,
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? surfaceAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? shadow,
    List<Color>? ringGradient,
    List<Color>? chartSeries,
  }) =>
      AppColors(
        brightness: brightness ?? this.brightness,
        primary: primary ?? this.primary,
        primaryPressed: primaryPressed ?? this.primaryPressed,
        primaryMuted: primaryMuted ?? this.primaryMuted,
        onPrimary: onPrimary ?? this.onPrimary,
        accent: accent ?? this.accent,
        amber: amber ?? this.amber,
        success: success ?? this.success,
        error: error ?? this.error,
        background: background ?? this.background,
        surface: surface ?? this.surface,
        surfaceElevated: surfaceElevated ?? this.surfaceElevated,
        surfaceAlt: surfaceAlt ?? this.surfaceAlt,
        border: border ?? this.border,
        textPrimary: textPrimary ?? this.textPrimary,
        textSecondary: textSecondary ?? this.textSecondary,
        textTertiary: textTertiary ?? this.textTertiary,
        shadow: shadow ?? this.shadow,
        ringGradient: ringGradient ?? this.ringGradient,
        chartSeries: chartSeries ?? this.chartSeries,
      );

  /// Lerped so the Profile tab's theme switch cross-fades every token in
  /// step with `MaterialApp`'s own `ThemeData` animation, instead of the
  /// scheme fading while the custom tokens hard-cut.
  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      primaryMuted: Color.lerp(primaryMuted, other.primaryMuted, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      ringGradient: _lerpList(ringGradient, other.ringGradient, t),
      chartSeries: _lerpList(chartSeries, other.chartSeries, t),
    );
  }

  static List<Color> _lerpList(List<Color> a, List<Color> b, double t) {
    if (a.length != b.length) return t < 0.5 ? a : b;
    return <Color>[
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ];
  }
}
