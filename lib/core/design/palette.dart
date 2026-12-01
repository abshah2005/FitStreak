import 'package:flutter/painting.dart';

/// Raw colour literals for the **Indigo Pulse** palette.
///
/// This is the only file in the app allowed to contain a `Color(0xFF...)`.
/// Everything else reads semantic names off [AppColors] via
/// `context.colors`, so swapping to Midnight Lime or Warm Clay later means
/// adding a second const block here and one line in `AppTheme`.
abstract final class Palette {
  // ------------------------------------------------------------------
  // Brand — shared by both brightnesses.
  // ------------------------------------------------------------------
  static const Color primary = Color(0xFF5B5BFF);
  static const Color primaryPressed = Color(0xFF3A3AD6);
  static const Color accent = Color(0xFFFF6B81);
  static const Color amber = Color(0xFFFFB84F);
  static const Color success = Color(0xFF2ED598);
  static const Color error = Color(0xFFFF4D6D);

  /// Text that sits on top of [primary] or [accent] fills. Near-white in
  /// both themes because both brand colours are mid-dark.
  static const Color onBrand = Color(0xFFFFFFFF);

  /// `primary @ 12%` — chip fills and selected backgrounds. Stored as a
  /// pre-multiplied constant rather than computed at build time so it is
  /// const-safe inside a `ThemeExtension`.
  static const Color primaryMuted = Color(0x1F5B5BFF);

  // ------------------------------------------------------------------
  // Dark
  // ------------------------------------------------------------------
  static const Color darkBackground = Color(0xFF0E0E1A);
  static const Color darkSurface = Color(0xFF181829);
  static const Color darkSurfaceElevated = Color(0xFF20203A);
  static const Color darkSurfaceAlt = Color(0xFF141424);
  static const Color darkBorder = Color(0xFF2B2B47);
  static const Color darkTextPrimary = Color(0xFFF4F4FA);
  static const Color darkTextSecondary = Color(0xFF9A9AB8);
  static const Color darkTextTertiary = Color(0xFF5F5F7D);

  // ------------------------------------------------------------------
  // Light
  // ------------------------------------------------------------------
  static const Color lightBackground = Color(0xFFF7F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Deliberately identical to [lightSurface]: in light mode depth comes
  /// from shadow, not from a darker fill.
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEFEFF6);
  static const Color lightBorder = Color(0xFFE2E2EE);
  static const Color lightTextPrimary = Color(0xFF15152B);
  static const Color lightTextSecondary = Color(0xFF65657F);
  static const Color lightTextTertiary = Color(0xFF9A9AB0);

  // ------------------------------------------------------------------
  // Series
  // ------------------------------------------------------------------
  /// Ring sweep: indigo into the streak pink.
  static const List<Color> ringGradient = <Color>[primary, accent];

  /// Chart series order. Five is the ceiling — past that, a chart needs a
  /// different form, not a sixth hue.
  static const List<Color> chartSeries = <Color>[
    primary,
    accent,
    amber,
    success,
    Color(0xFF9A9AB8),
  ];

  /// The fixed swatches a user can pick for a habit.
  ///
  /// A closed set rather than a colour wheel: every value has to survive a
  /// round-trip through Firestore as a plain `int`, and an open picker
  /// would make habit cards accumulate hues nobody can tell apart in a
  /// list. Chosen to stay legible against both themes' surfaces.
  static const List<Color> habitSwatches = <Color>[
    Color(0xFF7B4DFF),
    Color(0xFFE8710A),
    Color(0xFF1A73E8),
    Color(0xFF00BFA5),
    Color(0xFFF4511E),
    Color(0xFFD81B60),
    Color(0xFF43A047),
    Color(0xFF6D4C41),
  ];

  /// Google's four brand colours, for the sign-in button's mark. Their
  /// branding guidelines fix these values, so they are not ours to
  /// re-theme.
  static const List<Color> googleBrand = <Color>[
    Color(0xFF4285F4),
    Color(0xFFEA4335),
    Color(0xFFFBBC05),
    Color(0xFF34A853),
  ];

  /// Shadow tint. Pure black reads as grey mud on an indigo background, so
  /// the shadow carries a little of the background's hue.
  static const Color lightShadow = Color(0xFF1A1A3C);
  static const Color darkShadow = Color(0xFF000010);
}
