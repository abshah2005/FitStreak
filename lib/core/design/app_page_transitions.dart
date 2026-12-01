import 'package:flutter/material.dart';

import 'tokens.dart';

/// The app's two page transitions, as reusable transition *functions* so the
/// same code backs both `ThemeData.pageTransitionsTheme` (anything pushed by
/// Material) and go_router's `CustomTransitionPage` (every declared route).
///
/// There is no `MaterialPageRoute` slide anywhere in the app.
abstract final class AppTransitions {
  /// Fade-through: used when the two screens are unrelated — a tab change,
  /// a modal replacing a page, auth -> app.
  ///
  /// The outgoing child fades out over the first 30% of the run and the
  /// incoming one fades in over the last 70% while scaling 0.92 -> 1.0, so
  /// the two never cross-dissolve into a muddy double image.
  static Widget fadeThrough({
    required BuildContext context,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
    required Widget child,
  }) {
    final motion = context.motion;

    final incomingFade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    );
    final incomingScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: motion.enter),
    );
    final outgoingFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: secondaryAnimation,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    return FadeTransition(
      opacity: outgoingFade,
      child: FadeTransition(
        opacity: incomingFade,
        child: ScaleTransition(scale: incomingScale, child: child),
      ),
    );
  }

  /// Shared axis (horizontal): used when the two screens are a parent and
  /// its child — a list and its detail, a form pushed from a tile. The
  /// travel is deliberately small (`_axisTravel` logical pixels, not a full
  /// screen width) so it reads as the content shifting one step along a
  /// path rather than a whole page flying in.
  static Widget sharedAxis({
    required BuildContext context,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
    required Widget child,
  }) {
    final motion = context.motion;

    final incomingSlide = Tween<Offset>(
      begin: const Offset(_axisTravel, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: motion.enter));

    final outgoingSlide = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-_axisTravel * 0.5, 0),
    ).animate(CurvedAnimation(parent: secondaryAnimation, curve: motion.exit));

    final incomingFade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
    );
    final outgoingFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: secondaryAnimation,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    return SlideTransition(
      position: outgoingSlide,
      child: FadeTransition(
        opacity: outgoingFade,
        child: SlideTransition(
          position: incomingSlide,
          child: FadeTransition(opacity: incomingFade, child: child),
        ),
      ),
    );
  }

  /// A fraction of the screen width, not a pixel count, so the distance
  /// scales with the device instead of looking twitchy on a tablet.
  static const double _axisTravel = 0.08;
}

/// Makes [AppTransitions.sharedAxis] the builder for every Material route —
/// dialogs' own routes, `showModalBottomSheet`, and anything a package
/// pushes without going through go_router.
@immutable
class SharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const SharedAxisPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.standardSet.large;

  @override
  Widget buildTransitions<T>(
    PageRoute<T>? route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      AppTransitions.sharedAxis(
        context: context,
        animation: animation,
        secondaryAnimation: secondaryAnimation,
        child: child,
      );
}
