import 'package:flutter/painting.dart';

/// Raw colour literals for the **Graphite & Flame** palette.
///
/// This is the only file in the app allowed to contain a `Color(0xFF...)`.
/// Everything else reads semantic names off [AppColors] via
/// `context.colors`.
///
/// The idea is restraint: the interface itself is monochrome — warm
/// graphite in dark mode, warm paper in light — and exactly one colour,
/// flame orange, is allowed to mean "this is your progress". Interactive
/// fills (the primary button, the selected tab, a focused field) are ink,
/// not brand colour, so the flame never has to compete with chrome for
/// attention. Water gets its own blue because it is a second, distinct
/// metric; everything else stays neutral.
///
/// Contrast ratios quoted below are measured (WCAG relative luminance),
/// against the darkest and lightest surface of the theme in question.
abstract final class Palette {
  // ------------------------------------------------------------------
  // Dark — warm graphite. Neutral rather than blue-black: a blue-tinted
  // near-black is the single most common "generated UI" background.
  // ------------------------------------------------------------------
  static const Color darkBackground = Color(0xFF0B0B0C);
  static const Color darkSurface = Color(0xFF141416);
  static const Color darkSurfaceElevated = Color(0xFF1C1C1F);
  static const Color darkSurfaceAlt = Color(0xFF111113);
  static const Color darkBorder = Color(0xFF26262A);

  /// 15.4:1 or better on every dark surface.
  static const Color darkTextPrimary = Color(0xFFF4F4F1);

  /// 6.5:1 or better on every dark surface.
  static const Color darkTextSecondary = Color(0xFFA0A0A6);

  /// Disabled only (2.6–3.1:1).
  static const Color darkTextTertiary = Color(0xFF5E5E65);

  // ------------------------------------------------------------------
  // Light — warm paper. Cards are white and sit on an off-white page, so
  // depth reads from the value step plus a hairline, not from shadow.
  // ------------------------------------------------------------------
  static const Color lightBackground = Color(0xFFF5F4F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFEDECE7);
  static const Color lightBorder = Color(0xFFE3E1DB);

  /// 15.8:1 or better on every light surface.
  static const Color lightTextPrimary = Color(0xFF121212);

  /// 5.2:1 or better on every light surface.
  static const Color lightTextSecondary = Color(0xFF63625D);

  /// Disabled only.
  static const Color lightTextTertiary = Color(0xFFA3A29C);

  // ------------------------------------------------------------------
  // Flame — the one brand colour. Slightly deeper in light mode so the
  // fill still clears the 3:1 graphics threshold on paper (3.1:1 on
  // `surfaceAlt`); in dark mode it is 5.5:1 on every surface.
  // ------------------------------------------------------------------
  static const Color darkFlame = Color(0xFFFF5B1F);
  static const Color lightFlame = Color(0xFFEE4F17);

  /// Flame for *text*: 6.3:1+ on dark surfaces, 4.9:1+ on light ones.
  static const Color darkFlameText = Color(0xFFFF7444);
  static const Color lightFlameText = Color(0xFFB53C0A);

  // ------------------------------------------------------------------
  // Water — the second metric.
  // ------------------------------------------------------------------
  static const Color darkWater = Color(0xFF4C9AFF);
  static const Color lightWater = Color(0xFF2A72E8);
  static const Color darkWaterText = Color(0xFF6EAEFF);
  static const Color lightWaterText = Color(0xFF1F5FC9);

  // ------------------------------------------------------------------
  // Status. Fills are tuned for dark ink on top; the *Text variants are
  // for words and small glyphs (4.5:1+ on every surface of their theme).
  // ------------------------------------------------------------------
  static const Color success = Color(0xFF3DD68C);
  static const Color amber = Color(0xFFFFB224);
  static const Color error = Color(0xFFFF5147);

  static const Color lightSuccessText = Color(0xFF0F7444);
  static const Color lightAmberText = Color(0xFF865400);
  static const Color lightErrorText = Color(0xFFBC261C);

  // ------------------------------------------------------------------
  // Ink. The primary action colour is the theme's own text colour, and
  // what sits on it is the theme's background.
  // ------------------------------------------------------------------
  static const Color darkInkPressed = Color(0xFFD9D9D4);
  static const Color lightInkPressed = Color(0xFF2B2B2B);

  /// `ink @ 8%` — selected rows, tonal buttons, chip fills.
  static const Color darkInkMuted = Color(0x14F4F4F1);
  static const Color lightInkMuted = Color(0x0F121212);

  /// Ink for text or an icon sitting *on* one of the bright fills (flame,
  /// success, amber, error). 6.0:1 on flame, 10:1 on success, 5.8:1 on
  /// error.
  static const Color onAccentInk = Color(0xFF121212);

  /// The fixed swatches a user can pick for a habit.
  ///
  /// A closed set rather than a colour wheel: every value has to survive a
  /// round-trip through Firestore as a plain `int`. **These values are
  /// stored data** — changing one recolours every habit already saved with
  /// it, so they are deliberately left as they were before the redesign.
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

  /// Shadow tint, used sparingly: sheets and the odd floating element.
  static const Color lightShadow = Color(0xFF1C1A14);
  static const Color darkShadow = Color(0xFF000000);
}
