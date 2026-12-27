import 'package:flutter/material.dart';

import 'palette.dart';

/// Every colour a widget is allowed to use, named by role rather than by hue.
///
/// Read it with `context.colors`. Two instances exist — [dark] and [light] —
/// and `ThemeData` carries whichever matches the current brightness, so a
/// widget never asks which theme it is in.
///
/// Contrast note, measured rather than eyeballed:
///
/// - [textPrimary] clears 14.4:1 or better on every surface in both themes.
/// - [textSecondary] clears 4.9:1 or better on every surface in both
///   themes, so it is safe for body copy, captions, hints, axis labels and
///   icon glyphs alike.
/// - [textTertiary] peaks at 3.1:1 and is therefore reserved for the
///   **disabled** state, where WCAG does not apply. Nothing readable uses
///   it; `grep textTertiary lib/features` should return nothing.
/// - The bright [accent], [water], [amber], [success] and [error] values
///   are *fill* colours. Anything that carries text or draws a small shape
///   uses the matching `*Text` variant.
///
/// Roles, since the redesign:
///
/// - [primary] is **ink** — the theme's own text colour. It fills the
///   primary button, the selected segment and the focused field border.
///   [onPrimary] is the page colour that sits on it.
/// - [accent] is **flame**, the single brand colour, and it is reserved for
///   progress: the step ring, the streak, today's bar in a chart.
/// - [water] is the water metric. Nothing else is coloured.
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
    required this.water,
    required this.primaryText,
    required this.accentText,
    required this.amberText,
    required this.successText,
    required this.errorText,
    required this.waterText,
    required this.onAccent,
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
    primary: Palette.darkTextPrimary,
    primaryPressed: Palette.darkInkPressed,
    primaryMuted: Palette.darkInkMuted,
    onPrimary: Palette.darkBackground,
    accent: Palette.darkFlame,
    amber: Palette.amber,
    success: Palette.success,
    error: Palette.error,
    water: Palette.darkWater,
    primaryText: Palette.darkTextPrimary,
    accentText: Palette.darkFlameText,
    amberText: Palette.amber,
    successText: Palette.success,
    errorText: Palette.error,
    waterText: Palette.darkWaterText,
    onAccent: Palette.onAccentInk,
    background: Palette.darkBackground,
    surface: Palette.darkSurface,
    surfaceElevated: Palette.darkSurfaceElevated,
    surfaceAlt: Palette.darkSurfaceAlt,
    border: Palette.darkBorder,
    textPrimary: Palette.darkTextPrimary,
    textSecondary: Palette.darkTextSecondary,
    textTertiary: Palette.darkTextTertiary,
    shadow: Palette.darkShadow,
    ringGradient: <Color>[Palette.darkFlame],
    chartSeries: <Color>[
      Palette.darkFlame,
      Palette.darkWater,
      Palette.success,
      Palette.amber,
      Palette.darkTextSecondary,
    ],
  );

  static const AppColors light = AppColors(
    brightness: Brightness.light,
    primary: Palette.lightTextPrimary,
    primaryPressed: Palette.lightInkPressed,
    primaryMuted: Palette.lightInkMuted,
    onPrimary: Palette.lightSurface,
    accent: Palette.lightFlame,
    amber: Palette.amber,
    success: Palette.success,
    error: Palette.error,
    water: Palette.lightWater,
    primaryText: Palette.lightTextPrimary,
    accentText: Palette.lightFlameText,
    amberText: Palette.lightAmberText,
    successText: Palette.lightSuccessText,
    errorText: Palette.lightErrorText,
    waterText: Palette.lightWaterText,
    onAccent: Palette.onAccentInk,
    background: Palette.lightBackground,
    surface: Palette.lightSurface,
    surfaceElevated: Palette.lightSurfaceElevated,
    surfaceAlt: Palette.lightSurfaceAlt,
    border: Palette.lightBorder,
    textPrimary: Palette.lightTextPrimary,
    textSecondary: Palette.lightTextSecondary,
    textTertiary: Palette.lightTextTertiary,
    shadow: Palette.lightShadow,
    ringGradient: <Color>[Palette.lightFlame],
    chartSeries: <Color>[
      Palette.lightFlame,
      Palette.lightWater,
      Palette.lightSuccessText,
      Palette.lightAmberText,
      Palette.lightTextSecondary,
    ],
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

  /// The water metric's fill — rings, bars, the water progress track.
  final Color water;

  // ------------------------------------------------------------------
  // Text-safe variants. Use these whenever an accent carries *text*; use
  // the fill values above for strokes, bars, chips and icon haloes, where
  // WCAG's 3:1 graphics threshold applies and all of them clear it.
  // ------------------------------------------------------------------

  /// Links and text actions. Ink, like [textPrimary]; a link is told apart
  /// by its weight and position, not by a second hue.
  final Color primaryText;

  /// 4.9:1+ light; 6.3:1+ dark.
  final Color accentText;

  /// 4.9:1+ light; 9.4:1+ dark.
  final Color amberText;

  /// 4.9:1+ light; 9.1:1+ dark.
  final Color successText;

  /// 5.2:1+ light; 5.3:1+ dark.
  final Color errorText;

  /// Water for text and small glyphs.
  final Color waterText;

  /// Ink for text or an icon placed on an [accent], [amber], [success] or
  /// [error] fill. [onPrimary] is the white one, for the indigo fill only.
  final Color onAccent;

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
  Color muted(Color colour) => colour.withValues(alpha: isDark ? 0.16 : 0.12);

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
    Color? water,
    Color? primaryText,
    Color? accentText,
    Color? amberText,
    Color? successText,
    Color? errorText,
    Color? waterText,
    Color? onAccent,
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
        water: water ?? this.water,
        primaryText: primaryText ?? this.primaryText,
        accentText: accentText ?? this.accentText,
        amberText: amberText ?? this.amberText,
        successText: successText ?? this.successText,
        errorText: errorText ?? this.errorText,
        waterText: waterText ?? this.waterText,
        onAccent: onAccent ?? this.onAccent,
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
      water: Color.lerp(water, other.water, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      amberText: Color.lerp(amberText, other.amberText, t)!,
      successText: Color.lerp(successText, other.successText, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      waterText: Color.lerp(waterText, other.waterText, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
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
