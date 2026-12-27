import 'package:flutter/material.dart';

import 'palette.dart';

/// Spacing scale. Nothing off-scale: if a gap is not one of these seven
/// numbers it is wrong, and the fix is to pick a neighbour, not to add an
/// eighth value.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  static const AppSpacing standard = AppSpacing(
    xs: 4,
    sm: 8,
    md: 12,
    lg: 16,
    xl: 24,
    xxl: 32,
    xxxl: 48,
  );

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  /// Horizontal page gutter. One value so every screen's content shares an
  /// edge, including the ones that scroll under an app bar. 20 — `lg` plus
  /// `xs` — rather than 16: the wider margin is most of what makes a dense
  /// screen read as calm.
  EdgeInsets get pageGutter => EdgeInsets.symmetric(horizontal: lg + xs);

  /// Padding inside a card. Matches the gutter, so text inside a card and
  /// text outside it are the same distance from their nearest edge.
  EdgeInsets get cardPadding => EdgeInsets.all(lg + xs);

  /// Bottom padding for a scroll view sitting behind the floating nav bar.
  EdgeInsets get scrollBottomInset => EdgeInsets.only(bottom: xxxl * 2);

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? xxxl,
  }) =>
      AppSpacing(
        xs: xs ?? this.xs,
        sm: sm ?? this.sm,
        md: md ?? this.md,
        lg: lg ?? this.lg,
        xl: xl ?? this.xl,
        xxl: xxl ?? this.xxl,
        xxxl: xxxl ?? this.xxxl,
      );

  @override
  AppSpacing lerp(covariant AppSpacing? other, double t) => other ?? this;
}

/// Corner radii, stroke widths and the fixed sizes that more than one
/// widget needs to agree on.
@immutable
class AppShape extends ThemeExtension<AppShape> {
  const AppShape({
    required this.small,
    required this.card,
    required this.sheet,
    required this.pill,
    required this.hairline,
    required this.ringStroke,
    required this.minTapTarget,
    required this.heroRingSize,
    required this.inlineRingSize,
    required this.iconSmall,
    required this.iconMedium,
    required this.iconLarge,
    required this.maxContentWidth,
  });

  static const AppShape standard = AppShape(
    small: 12,
    card: 20,
    sheet: 28,
    pill: 999,
    hairline: 1,
    ringStroke: 12,
    minTapTarget: 48,
    heroRingSize: 248,
    inlineRingSize: 48,
    iconSmall: 16,
    iconMedium: 22,
    iconLarge: 28,
    maxContentWidth: 420,
  );

  /// Small controls: chips, inputs, segmented buttons.
  final double small;

  /// Cards and tiles.
  final double card;

  /// Sheets, modals and the full-bleed hero panel.
  final double sheet;

  /// Fully rounded.
  final double pill;

  final double hairline;
  final double ringStroke;

  /// Android's minimum touch size. Every `Pressable` enforces it.
  final double minTapTarget;

  /// The Today screen's step ring.
  final double heroRingSize;

  /// The small rings beside a secondary metric.
  final double inlineRingSize;

  final double iconSmall;
  final double iconMedium;
  final double iconLarge;

  /// The widest a single column of content gets. Phones never reach it;
  /// it stops the auth form and the empty states stretching into one long
  /// line on a tablet or a resized window.
  final double maxContentWidth;

  /// A narrower cap for a centred block of prose — an empty or error state,
  /// where a line much longer than this is tiring to read.
  double get maxProseWidth => maxContentWidth * 0.857;

  BorderRadius get radiusSmall => BorderRadius.circular(small);
  BorderRadius get radiusCard => BorderRadius.circular(card);
  BorderRadius get radiusSheet => BorderRadius.circular(sheet);
  BorderRadius get radiusPill => BorderRadius.circular(pill);

  /// Sheets are rounded at the top only — the bottom edge is off-screen and
  /// rounding it leaves two slivers of scrim in the corners.
  BorderRadius get radiusSheetTop => BorderRadius.vertical(
        top: Radius.circular(sheet),
      );

  @override
  AppShape copyWith({
    double? small,
    double? card,
    double? sheet,
    double? pill,
    double? hairline,
    double? ringStroke,
    double? minTapTarget,
    double? heroRingSize,
    double? inlineRingSize,
    double? iconSmall,
    double? iconMedium,
    double? iconLarge,
    double? maxContentWidth,
  }) =>
      AppShape(
        small: small ?? this.small,
        card: card ?? this.card,
        sheet: sheet ?? this.sheet,
        pill: pill ?? this.pill,
        hairline: hairline ?? this.hairline,
        ringStroke: ringStroke ?? this.ringStroke,
        minTapTarget: minTapTarget ?? this.minTapTarget,
        heroRingSize: heroRingSize ?? this.heroRingSize,
        inlineRingSize: inlineRingSize ?? this.inlineRingSize,
        iconSmall: iconSmall ?? this.iconSmall,
        iconMedium: iconMedium ?? this.iconMedium,
        iconLarge: iconLarge ?? this.iconLarge,
        maxContentWidth: maxContentWidth ?? this.maxContentWidth,
      );

  @override
  AppShape lerp(covariant AppShape? other, double t) => other ?? this;
}

/// Three shadow tiers, used sparingly.
///
/// The redesign leans on value steps and hairlines for depth, not on
/// shadow: a card is a slightly lighter (dark) or whiter (light) plane with
/// a one-pixel edge. Shadows remain only where something genuinely floats —
/// a sheet, a snackbar — and even then they are soft and short.
@immutable
class AppElevation extends ThemeExtension<AppElevation> {
  const AppElevation({
    required this.resting,
    required this.raised,
    required this.modal,
  });

  static final AppElevation light = AppElevation(
    resting: <BoxShadow>[
      BoxShadow(
        color: Palette.lightShadow.withValues(alpha: 0.03),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ],
    raised: <BoxShadow>[
      BoxShadow(
        color: Palette.lightShadow.withValues(alpha: 0.06),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
    ],
    modal: <BoxShadow>[
      BoxShadow(
        color: Palette.lightShadow.withValues(alpha: 0.12),
        blurRadius: 32,
        offset: const Offset(0, 12),
      ),
    ],
  );

  static final AppElevation dark = AppElevation(
    resting: const <BoxShadow>[],
    raised: <BoxShadow>[
      BoxShadow(
        color: Palette.darkShadow.withValues(alpha: 0.35),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
    modal: <BoxShadow>[
      BoxShadow(
        color: Palette.darkShadow.withValues(alpha: 0.5),
        blurRadius: 32,
        offset: const Offset(0, 12),
      ),
    ],
  );

  final List<BoxShadow> resting;
  final List<BoxShadow> raised;
  final List<BoxShadow> modal;

  @override
  AppElevation copyWith({
    List<BoxShadow>? resting,
    List<BoxShadow>? raised,
    List<BoxShadow>? modal,
  }) =>
      AppElevation(
        resting: resting ?? this.resting,
        raised: raised ?? this.raised,
        modal: modal ?? this.modal,
      );

  @override
  AppElevation lerp(covariant AppElevation? other, double t) {
    if (other == null) return this;
    return AppElevation(
      resting: BoxShadow.lerpList(resting, other.resting, t) ?? resting,
      raised: BoxShadow.lerpList(raised, other.raised, t) ?? raised,
      modal: BoxShadow.lerpList(modal, other.modal, t) ?? modal,
    );
  }
}
