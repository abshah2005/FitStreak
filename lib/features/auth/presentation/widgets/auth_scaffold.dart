import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';

/// Layout intent for the signed-out screens: calm and premium. A soft
/// indigo-to-pink glow bleeds out of the top-left corner behind the app
/// mark, the title is set in the display face at 36px, and the form sits in
/// a single column with generous air around it. Primary covers well under
/// a tenth of the screen — the glow is the only large coloured area and it
/// is mostly transparent.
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
      body: Stack(
        children: <Widget>[
          const Positioned(top: 0, left: 0, right: 0, child: AuthGlow()),
          SafeArea(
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
                        const AppMark(),
                      SizedBox(height: space.xxl),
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
        ],
      ),
    );
  }
}

/// The corner glow. A radial gradient at low opacity, not a fill: it gives
/// the screen depth without putting indigo on more than a few percent of
/// the pixels that read as coloured.
class AuthGlow extends StatelessWidget {
  const AuthGlow({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Scaled from the screen so the glow is the same shape on every device
    // rather than a fixed blob that swamps a small phone.
    final diameter = MediaQuery.sizeOf(context).width * 1.2;

    return IgnorePointer(
      child: SizedBox(
        height: diameter * 0.6,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.6, -1),
              radius: 1.1,
              colors: <Color>[
                colors.primary.withValues(alpha: colors.isDark ? 0.28 : 0.16),
                colors.accent.withValues(alpha: colors.isDark ? 0.10 : 0.06),
                colors.background.withValues(alpha: 0),
              ],
              stops: const <double>[0, 0.45, 1],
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

    final badge = Container(
      padding: EdgeInsets.all(large ? space.lg : space.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors.ringGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: shape.radiusCard,
      ),
      child: Icon(
        Icons.local_fire_department_rounded,
        size: large ? shape.iconLarge : shape.iconMedium,
        color: colors.onPrimary,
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
          style: large ? context.type.display : context.type.title,
        ),
      ],
    );
  }
}
