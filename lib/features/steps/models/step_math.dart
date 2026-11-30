import '../../../core/config/app_config.dart';

/// Turns a step count into a distance and an energy estimate.
///
/// Both are approximations, not measurements — see PHASES.md's "Step
/// algorithm" section. Kept as pure functions, not methods on a model, so
/// they can be tested without a profile or a sensor.
abstract final class StepMath {
  /// `stride (cm) ≈ height × 0.415`. [strideCm] should come from
  /// `UserProfile.strideCm`, which already falls back to
  /// [AppConfig.fallbackStrideCm] when height is unknown.
  static double distanceMeters(int steps, double strideCm) => steps * strideCm / 100;

  /// `kcal ≈ 0.57 × weightKg × km`. Published values for this constant run
  /// 0.53–0.57; [AppConfig.kcalPerKgPerKm] is the midpoint FitStreak reports.
  static double calories(double distanceMeters, double weightKg) {
    final km = distanceMeters / 1000;
    return AppConfig.kcalPerKgPerKm * weightKg * km;
  }
}
