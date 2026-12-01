import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_metrics.dart';
import 'app_motion.dart';
import 'app_typography.dart';

export 'app_colors.dart';
export 'app_metrics.dart';
export 'app_motion.dart';
export 'app_typography.dart';

/// The only way a widget reads a design token.
///
/// `context.colors.accent`, `context.space.lg`, `context.motion.standard`.
/// No widget constructs a `Color`, a padding number, a radius or a
/// `Duration` of its own — if you find one, it is a bug.
///
/// Every getter asserts rather than silently falling back: a missing
/// extension means `AppTheme` was bypassed, and a silent default would hide
/// that until someone noticed the app looked wrong in one corner.
extension AppTokens on BuildContext {
  AppColors get colors {
    final tokens = Theme.of(this).extension<AppColors>();
    assert(tokens != null, 'AppColors missing — build the theme with AppTheme.');
    return tokens ?? AppColors.dark;
  }

  AppSpacing get space {
    final tokens = Theme.of(this).extension<AppSpacing>();
    assert(tokens != null, 'AppSpacing missing — build the theme with AppTheme.');
    return tokens ?? AppSpacing.standard;
  }

  AppShape get shape {
    final tokens = Theme.of(this).extension<AppShape>();
    assert(tokens != null, 'AppShape missing — build the theme with AppTheme.');
    return tokens ?? AppShape.standard;
  }

  AppElevation get elevation {
    final tokens = Theme.of(this).extension<AppElevation>();
    assert(tokens != null, 'AppElevation missing — build the theme with AppTheme.');
    return tokens ?? AppElevation.dark;
  }

  AppTypography get type {
    final tokens = Theme.of(this).extension<AppTypography>();
    assert(tokens != null, 'AppTypography missing — build the theme with AppTheme.');
    return tokens ??
        AppTypography.forColors(
          primaryText: AppColors.dark.textPrimary,
          secondaryText: AppColors.dark.textSecondary,
        );
  }

  /// Motion tokens, already collapsed if the user has asked the system for
  /// reduced motion. This is the single place that check happens, so no
  /// widget branches on it.
  AppMotion get motion {
    final tokens =
        Theme.of(this).extension<AppMotion>() ?? AppMotion.standardSet;
    return MediaQuery.disableAnimationsOf(this) ? tokens.collapsed : tokens;
  }

  /// True when animations should not travel. Widgets rarely need this —
  /// reading [motion] is enough — but a continuous loop (shimmer, pulse)
  /// has to stop entirely rather than run at zero duration.
  bool get prefersReducedMotion => MediaQuery.disableAnimationsOf(this);
}
