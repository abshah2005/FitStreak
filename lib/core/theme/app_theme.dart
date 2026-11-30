import 'package:flutter/material.dart';

abstract final class AppTheme {
  /// FitStreak's brand colour: a teal-green that reads as "health" without
  /// colliding with the per-metric colours in [MetricColors].
  static const Color seed = Color(0xFF00BFA5);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[
        isDark ? MetricColors.dark : MetricColors.light,
      ],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.secondaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(space: 0, thickness: 0.5),
    );
  }
}

/// One colour per tracked metric, so a ring, a bar and a legend chip all
/// agree without anyone passing colours around by hand.
///
/// Read it with `Theme.of(context).metrics`. Values are tuned per brightness
/// because a colour readable on white is usually too dark on a dark surface.
@immutable
class MetricColors extends ThemeExtension<MetricColors> {
  const MetricColors({
    required this.steps,
    required this.water,
    required this.habits,
    required this.streak,
  });

  static const MetricColors light = MetricColors(
    steps: Color(0xFFE8710A),
    water: Color(0xFF1A73E8),
    habits: Color(0xFF7B4DFF),
    streak: Color(0xFFF4511E),
  );

  static const MetricColors dark = MetricColors(
    steps: Color(0xFFFFB766),
    water: Color(0xFF8AB4F8),
    habits: Color(0xFFC4AAFF),
    streak: Color(0xFFFF9E7D),
  );

  final Color steps;
  final Color water;
  final Color habits;
  final Color streak;

  @override
  MetricColors copyWith({Color? steps, Color? water, Color? habits, Color? streak}) =>
      MetricColors(
        steps: steps ?? this.steps,
        water: water ?? this.water,
        habits: habits ?? this.habits,
        streak: streak ?? this.streak,
      );

  @override
  MetricColors lerp(covariant MetricColors? other, double t) {
    if (other == null) return this;
    return MetricColors(
      steps: Color.lerp(steps, other.steps, t)!,
      water: Color.lerp(water, other.water, t)!,
      habits: Color.lerp(habits, other.habits, t)!,
      streak: Color.lerp(streak, other.streak, t)!,
    );
  }
}

extension MetricColorsX on ThemeData {
  MetricColors get metrics => extension<MetricColors>() ?? MetricColors.light;
}
