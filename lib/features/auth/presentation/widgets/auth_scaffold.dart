import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';

/// Layout intent for the signed-out screens: calm and plain. The mark at
/// the top, the title in the display face, and the form in a single column
/// with generous air around it, on the bare page. No glow, no gradient: the
/// one coloured thing on screen is the flame in the mark.
///
/// Scrollable matters more than it looks: with the keyboard open on a small
/// phone there is not enough room for a login form, and without this the
/// fields would be overflow errors instead of content you can scroll to.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.showBackButton = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: space.xl,
              vertical: space.xxl,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.shape.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (showBackButton)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: BackChevron(onTap: () => context.pop()),
                    )
                  else
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: AppMark(),
                    ),
                  SizedBox(height: space.xxxl),
                  Text(title, style: context.type.display),
                  SizedBox(height: space.sm),
                  Text(
                    subtitle,
                    style: context.type.body.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: space.xxl),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The flame mark and the wordmark. Shared by the auth screens and the
/// splash, so the two are identical and the splash can hand off without
/// anything jumping.
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.large = false});

  final bool large;

  /// The splash and the auth screens both render this, and it keeps its
  /// position across the route change, so the mark is a genuine shared
  /// element rather than two things that look alike.
  static const String heroTag = 'app-mark';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;

    // An ink tile with the flame in it: the brand colour appears once, as
    // the mark itself, rather than as a gradient wash behind it.
    final side = large ? shape.minTapTarget + space.lg : shape.minTapTarget - space.xs;
    final badge = Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(large ? shape.card - space.xs : shape.small),
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: large ? shape.iconLarge + space.xs : shape.iconMedium,
        color: colors.accent,
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Hero(
          tag: heroTag,
          flightShuttleBuilder: (_, __, ___, ____, _____) => badge,
          child: badge,
        ),
        SizedBox(width: space.md),
        Text(
          'FitStreak',
          style: large ? context.type.display : context.type.headline,
        ),
      ],
    );
  }
}
