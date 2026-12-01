import 'package:flutter/material.dart';

/// The app's entire motion vocabulary: four durations, four curves, and the
/// handful of derived values that keep staggering and press feedback
/// consistent.
///
/// Read it with `context.motion`, never `Duration(milliseconds: ...)` in a
/// widget. `context.motion` also applies the reduced-motion collapse, so a
/// widget that reads its durations from here honours the accessibility
/// setting without knowing the setting exists.
@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    required this.micro,
    required this.standard,
    required this.large,
    required this.celebratory,
    required this.stagger,
    required this.staggerCap,
    required this.shimmerLoop,
    required this.enter,
    required this.exit,
    required this.inPlace,
    required this.spring,
    required this.pressScale,
  });

  /// The one true instance. Reduced motion produces a collapsed copy of it
  /// rather than a second hand-written set of numbers.
  static const AppMotion standardSet = AppMotion(
    micro: Duration(milliseconds: 120),
    standard: Duration(milliseconds: 250),
    large: Duration(milliseconds: 400),
    celebratory: Duration(milliseconds: 650),
    stagger: Duration(milliseconds: 40),
    staggerCap: Duration(milliseconds: 300),
    shimmerLoop: Duration(milliseconds: 1400),
    enter: Curves.easeOutCubic,
    exit: Curves.easeInCubic,
    inPlace: Curves.easeInOutCubic,
    spring: _dampedElasticOut,
    pressScale: 0.97,
  );

  /// Taps, toggles, checkbox state, icon swaps.
  final Duration micro;

  /// Cards, chips, inline expand/collapse, sheet content.
  final Duration standard;

  /// Page transitions, hero moves, the ring's entry sweep.
  final Duration large;

  /// Goal complete and streak milestones. Fires at most once per session
  /// per event type — see `CelebrationGate`.
  final Duration celebratory;

  /// Per-item delay in a staggered list entrance.
  final Duration stagger;

  /// Total stagger ceiling. Item 8 and item 80 both finish starting by now,
  /// so a long list does not crawl in.
  final Duration staggerCap;

  /// How long one pass of the loading shimmer takes.
  ///
  /// Deliberately outside the four-step scale: a shimmer is ambient
  /// texture, not feedback, and at `large` it strobes. It is a loop rather
  /// than a transition, which is why it is not one of the four and why
  /// [collapsed] does not shorten it — a reduced-motion shimmer is stopped
  /// by the widget, not sped up.
  final Duration shimmerLoop;

  /// Something arriving on screen.
  final Curve enter;

  /// Something leaving.
  final Curve exit;

  /// Something already on screen changing size, position or value.
  final Curve inPlace;

  /// The one playful curve. Streak increments and goal completion only.
  final Curve spring;

  /// How far an interactive surface shrinks while pressed.
  final double pressScale;

  /// `Curves.elasticOut` overshoots ~1.4x, which on a 650ms counter looks
  /// like a bug rather than a flourish. Flattening the tail keeps the
  /// bounce but caps the overshoot near 1.08x.
  static const Curve _dampedElasticOut = Cubic(0.2, 1.5, 0.3, 1.0);

  /// Reduced-motion variant: every duration collapses to a single frame so
  /// state still *changes* (and `AnimatedSwitcher`/`Hero` still swap
  /// children correctly) but nothing travels. Curves and layout are
  /// untouched — collapse, not a different design.
  AppMotion get collapsed => AppMotion(
        micro: Duration.zero,
        standard: Duration.zero,
        large: Duration.zero,
        celebratory: Duration.zero,
        stagger: Duration.zero,
        staggerCap: Duration.zero,
        shimmerLoop: shimmerLoop,
        enter: enter,
        exit: exit,
        inPlace: inPlace,
        spring: inPlace,
        pressScale: 1.0,
      );

  /// The delay before item [index] of a staggered list begins, clamped so
  /// the whole run starts within [staggerCap].
  Duration staggerDelay(int index) {
    if (stagger == Duration.zero) return Duration.zero;
    final raw = stagger.inMicroseconds * index;
    return Duration(
      microseconds: raw > staggerCap.inMicroseconds ? staggerCap.inMicroseconds : raw,
    );
  }

  @override
  AppMotion copyWith({
    Duration? micro,
    Duration? standard,
    Duration? large,
    Duration? celebratory,
    Duration? stagger,
    Duration? staggerCap,
    Duration? shimmerLoop,
    Curve? enter,
    Curve? exit,
    Curve? inPlace,
    Curve? spring,
    double? pressScale,
  }) =>
      AppMotion(
        micro: micro ?? this.micro,
        standard: standard ?? this.standard,
        large: large ?? this.large,
        celebratory: celebratory ?? this.celebratory,
        stagger: stagger ?? this.stagger,
        staggerCap: staggerCap ?? this.staggerCap,
        shimmerLoop: shimmerLoop ?? this.shimmerLoop,
        enter: enter ?? this.enter,
        exit: exit ?? this.exit,
        inPlace: inPlace ?? this.inPlace,
        spring: spring ?? this.spring,
        pressScale: pressScale ?? this.pressScale,
      );

  @override
  AppMotion lerp(covariant AppMotion? other, double t) {
    // Durations and curves are the same in both themes, so a theme
    // cross-fade must not produce half-durations mid-flight.
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}

/// Remembers which celebratory animations have already played, so
/// `celebratory` fires at most once per session per event type.
///
/// Deliberately process-level and not persisted: "once per session" resets
/// on a cold start, and nothing about it is worth a disk write in an app
/// that keeps nothing locally.
abstract final class CelebrationGate {
  static final Set<String> _fired = <String>{};

  /// Returns true the first time it is asked about [key] in this session.
  static bool claim(String key) => _fired.add(key);

  @visibleForTesting
  static void reset() => _fired.clear();
}
