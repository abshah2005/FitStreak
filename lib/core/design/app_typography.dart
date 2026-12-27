import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// One family, two widths.
///
/// **Numbers and headlines: Barlow Semi Condensed.** Barlow's shapes come
/// from road and rail signage — built to be read at a glance, at a distance,
/// in motion — which is exactly what a step count is. The semi-condensed
/// width lets a five-digit count sit large inside the ring without
/// crowding it, and the face ships `tnum`, so a tweening counter does not
/// jitter as it passes 1,999 -> 2,000.
///
/// **Body and UI: Barlow.** The same skeleton at normal width, so labels
/// and numbers look like one voice rather than two fonts negotiating.
///
/// Scale: 64/64 (hero count), 40/44, 26/30, 20/24 numerals; 34/38 display,
/// 26/30 headline, 17/22 title, 15/22 body, 13/18 label, 12/16 caption.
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
      numericXl: _numeric(64, 64, FontWeight.w600, primaryText),
      numericLarge: _numeric(40, 44, FontWeight.w600, primaryText),
      numericMedium: _numeric(26, 30, FontWeight.w600, primaryText),
      numericSmall: _numeric(20, 24, FontWeight.w600, primaryText),
      display: _display(34, 38, FontWeight.w600, primaryText),
      headline: _display(26, 30, FontWeight.w600, primaryText),
      title: _sans(17, 22, FontWeight.w600, primaryText),
      body: _sans(15, 22, FontWeight.w400, primaryText),
      bodyStrong: _sans(15, 22, FontWeight.w600, primaryText),
      label: _sans(13, 18, FontWeight.w500, secondaryText),
      caption: _sans(12, 16, FontWeight.w500, secondaryText),
      button: _sans(15, 20, FontWeight.w600, primaryText),
      overline: _sans(11, 14, FontWeight.w600, secondaryText).copyWith(
        letterSpacing: 1.4,
      ),
    );
  }

  /// 64/64 — the hero step count. Tabular.
  final TextStyle numericXl;

  /// 40/44 — a secondary big number. Tabular.
  final TextStyle numericLarge;

  /// 26/30 — stat tiles. Tabular.
  final TextStyle numericMedium;

  /// 20/24 — inline figures next to a label. Tabular.
  final TextStyle numericSmall;

  /// 34/38 display face, for words rather than digits.
  final TextStyle display;

  /// 26/30 screen titles.
  final TextStyle headline;

  /// 17/22 card and section titles.
  final TextStyle title;

  /// 15/22 body copy.
  final TextStyle body;
  final TextStyle bodyStrong;

  /// 13/18 field labels and metadata.
  final TextStyle label;

  /// 12/16 the smallest text in the app.
  final TextStyle caption;

  final TextStyle button;

  /// 11/14 all-caps section eyebrow, widely tracked.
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
      GoogleFonts.barlowSemiCondensed(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: colour,
        fontFeatures: _tabular,
        // Big digits set at their default tracking look gappy; pulling them
        // together is what makes a counter read as one object.
        letterSpacing: -size * 0.025,
      );

  static TextStyle _display(
    double size,
    double lineHeight,
    FontWeight weight,
    Color colour,
  ) =>
      GoogleFonts.barlowSemiCondensed(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        color: colour,
        letterSpacing: -size * 0.01,
      );

  static TextStyle _sans(
    double size,
    double lineHeight,
    FontWeight weight,
    Color colour,
  ) =>
      GoogleFonts.barlow(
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
