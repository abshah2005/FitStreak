import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/app_page_transitions.dart';
import '../../core/design/tokens.dart';

/// go_router page builders, so **no route in the app uses
/// `MaterialPageRoute`'s slide**.
///
/// Two of them, matching the two relationships a pair of screens can have:
///
/// - [fadeThroughPage] for unrelated screens — the splash, the auth stack,
///   each tab's root. Nothing is "inside" anything, so nothing travels.
/// - [sharedAxisPage] for a child pushed from its parent — a habit detail
///   from the habit list, the edit form from the detail. The small
///   horizontal travel says which direction the stack went.
abstract final class AppPages {
  static CustomTransitionPage<void> fadeThroughPage({
    required GoRouterState state,
    required Widget child,
  }) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionDuration: AppMotion.standardSet.large,
        reverseTransitionDuration: AppMotion.standardSet.standard,
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            AppTransitions.fadeThrough(
          context: context,
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
        ),
      );

  static CustomTransitionPage<void> sharedAxisPage({
    required GoRouterState state,
    required Widget child,
  }) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        child: child,
        transitionDuration: AppMotion.standardSet.large,
        reverseTransitionDuration: AppMotion.standardSet.standard,
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            AppTransitions.sharedAxis(
          context: context,
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
        ),
      );
}
