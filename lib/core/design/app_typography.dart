import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Two faces, one scale.
///
/// **Display / numeric: Space Grotesk.** It is the proportional derivative
/// of Space Mono, so its figures are near-uniform in width and it ships
/// `tnum` — which is what keeps a tweening step counter from jittering as
/// it passes 1,999 -> 2,000. Its slightly condensed, squared-off shapes
/// also read as athletic rather than editorial at 48px.
///
/// **Body / UI: Inter.** Designed for screen UI at small sizes, huge
/// x-height, unambiguous `1lI`. Nothing clever, which is the point: the
/// numbers are the thing being looked at.
///
/// Scale, unchanged from the brief: 48/52, 36/40, 24/30, 18/24, 15/22,
/// 13/18, 11/16.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.numericXl,
    required this.numericLarge,
    required this.numericMedium,
    required this.numericSmall,
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.bodyStrong,
    required this.label,
    required this.caption,
    required this.button,
    required this.overline,
  });

  /// Built once per brightness rather than per build: `GoogleFonts.*`
  /// allocates a new `TextStyle` on every call.
  factory AppTypography.forColors({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return AppTypography(
      numericXl: _numeric(48, 52, FontWeight.w700, primaryText),
      numericLarge: _numeric(36, 40, FontWeight.w700, primaryText),
      numericMedium: _numeric(24, 30, FontWeight.w600, primaryText),
      numericSmall: _numeric(18, 24, FontWeight.w600, primaryText),
      display: _display(36, 40, FontWeight.w700, primaryText),
      headline: _display(24, 30, FontWeight.w700, primaryText),
      title: _sans(18, 24, FontWeight.w600, primaryText),
      body: _sans(15, 22, FontWeight.w400, primaryText),
      bodyStrong: _sans(15, 22, FontWeight.w600, primaryText),
      label: _sans(13, 18, FontWeight.w500, secondaryText),
      caption: _sans(11, 16, FontWeight.w500, secondaryText),
      button: _sans(15, 22, FontWeight.w600, primaryText),
      overline: _sans(11, 16, FontWeight.w700, secondaryText).copyWith(
        letterSpacing: 1.0,
      ),
    );
  }

  /// 48/52 — the hero step count. Tabular.
  final TextStyle numericXl;

  /// 36/40 — a secondary big number. Tabular.
  final TextStyle numericLarge;

  /// 24/30 — stat tiles. Tabular.
  final TextStyle numericMedium;

  /// 18/24 — inline figures next to a label. Tabular.
  final TextStyle numericSmall;

  /// 36/40 display face, for words rather than digits.
  final TextStyle display;

  /// 24/30 screen titles.
  final TextStyle headline;

  /// 18/24 card and section titles.
  final TextStyle title;

  /// 15/22 body copy.
  final TextStyle body;
  final TextStyle bodyStrong;

  /// 13/18 field labels and metadata.
  final TextStyle label;

  /// 11/16 the smallest text in the app.
  final TextStyle caption;

  final TextStyle button;

  /// 11/16 all-caps section eyebrow.
  final TextStyle overline;

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static TextStyle _numeric(
    double size,
    double lineHeight,
    FontWeight weight,
    Color colour,
  ) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: colour,
        fontFeatures: _tabular,
        // Big digits set at their default tracking look gappy; pulling them
        // together is what makes a counter read as one object.
        letterSpacing: -size * 0.02,
      );

  static TextStyle _display(
    double size,
    double lineHeight,
    FontWeight weight,
    Color colour,
  ) =>
      GoogleFonts.spaceGrotesk(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: colour,
        letterSpacing: -size * 0.02,
      );

  static TextStyle _sans(
    double size,
    double lineHeight,
    FontWeight weight,
    Color colour,
  ) =>
      GoogleFonts.inter(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: colour,
      );

  /// A `TextTheme` for the Material widgets we have not replaced, mapped
  /// onto the same seven sizes so nothing in the tree can reach a stock
  /// Material text style.
  TextTheme toTextTheme() => TextTheme(
        displayLarge: numericXl,
        displayMedium: display,
        displaySmall: headline,
        headlineLarge: display,
        headlineMedium: headline,
        headlineSmall: headline,
        titleLarge: title,
        titleMedium: title,
        titleSmall: label,
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: label,
        labelLarge: button,
        labelMedium: label,
        labelSmall: caption,
      );

  @override
  AppTypography copyWith({
    TextStyle? numericXl,
    TextStyle? numericLarge,
    TextStyle? numericMedium,
    TextStyle? numericSmall,
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? bodyStrong,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? button,
    TextStyle? overline,
  }) =>
      AppTypography(
        numericXl: numericXl ?? this.numericXl,
        numericLarge: numericLarge ?? this.numericLarge,
        numericMedium: numericMedium ?? this.numericMedium,
        numericSmall: numericSmall ?? this.numericSmall,
        display: display ?? this.display,
        headline: headline ?? this.headline,
        title: title ?? this.title,
        body: body ?? this.body,
        bodyStrong: bodyStrong ?? this.bodyStrong,
        label: label ?? this.label,
        caption: caption ?? this.caption,
        button: button ?? this.button,
        overline: overline ?? this.overline,
      );

  @override
  AppTypography lerp(covariant AppTypography? other, double t) {
    if (other == null) return this;
    return AppTypography(
      numericXl: TextStyle.lerp(numericXl, other.numericXl, t)!,
      numericLarge: TextStyle.lerp(numericLarge, other.numericLarge, t)!,
      numericMedium: TextStyle.lerp(numericMedium, other.numericMedium, t)!,
      numericSmall: TextStyle.lerp(numericSmall, other.numericSmall, t)!,
      display: TextStyle.lerp(display, other.display, t)!,
      headline: TextStyle.lerp(headline, other.headline, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      bodyStrong: TextStyle.lerp(bodyStrong, other.bodyStrong, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
      button: TextStyle.lerp(button, other.button, t)!,
      overline: TextStyle.lerp(overline, other.overline, t)!,
    );
  }
}
