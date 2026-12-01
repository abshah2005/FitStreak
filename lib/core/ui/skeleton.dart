import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// Shimmer for loading states. The app is network-only, so loading is a
/// first-class state that appears on every screen — it has to look designed.
///
/// One `AnimationController` per [ShimmerScope] drives every skeleton
/// underneath it, so a screen with fourteen placeholder blocks still has
/// exactly one ticker. The gradient is painted by a shader on the text/box
/// itself via `ShaderMask`, and the whole subtree sits in a
/// `RepaintBoundary`.
class ShimmerScope extends StatefulWidget {
  const ShimmerScope({super.key, required this.child});

  final Widget child;

  @override
  State<ShimmerScope> createState() => _ShimmerScopeState();

  /// The ambient shimmer phase, 0..1, or null when there is no scope above
  /// (in which case a skeleton paints a flat block — still correct, just
  /// not animated).
  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_ShimmerPhase>()
      ?.phase;
}

class _ShimmerScopeState extends State<ShimmerScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: AppMotion.standardSet.shimmerLoop,
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A continuous loop has to actually stop under reduced motion; a
    // zero-length repeat would spin the ticker forever.
    if (context.prefersReducedMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: _ShimmerPhase(phase: _controller, child: widget.child),
      );
}

class _ShimmerPhase extends InheritedWidget {
  const _ShimmerPhase({required this.phase, required super.child});

  final Animation<double> phase;

  @override
  bool updateShouldNotify(_ShimmerPhase oldWidget) => phase != oldWidget.phase;
}

/// A single placeholder block. Give it the size and radius of the thing it
/// stands in for — a skeleton that does not match its content's shape makes
/// the screen jump when the data lands.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  /// A line of text at the body size, so a paragraph skeleton does not need
  /// a magic height.
  const SkeletonBox.line({super.key, this.width})
      : height = 12,
        borderRadius = null,
        shape = BoxShape.rectangle;

  const SkeletonBox.circle({super.key, required double diameter})
      : width = diameter,
        height = diameter,
        borderRadius = null,
        shape = BoxShape.circle;

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final base = colors.surfaceAlt;
    final highlight = Color.lerp(
      colors.surfaceAlt,
      colors.isDark ? colors.surfaceElevated : colors.surface,
      0.9,
    )!;

    final block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        shape: shape,
        borderRadius:
            shape == BoxShape.circle ? null : borderRadius ?? context.shape.radiusSmall,
      ),
    );

    final phase = ShimmerScope.maybeOf(context);
    if (phase == null) return block;

    return AnimatedBuilder(
      animation: phase,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: <Color>[base, highlight, base],
          // The band sweeps from fully off the left edge to fully off the
          // right, so there is no visible pause at either end.
          stops: _stopsFor(phase.value),
        ).createShader(bounds),
        child: child,
      ),
      child: block,
    );
  }

  static List<double> _stopsFor(double t) {
    const double bandWidth = 0.35;
    final centre = t * (1 + bandWidth * 2) - bandWidth;
    final start = (centre - bandWidth).clamp(0.0, 1.0);
    final end = (centre + bandWidth).clamp(0.0, 1.0);
    final mid = centre.clamp(start, end);
    return <double>[start, mid, end];
  }
}

/// A skeleton shaped like one [AppCard]-sized row: a leading circle, two
/// lines of text, a trailing block. Most of the app's loading states are
/// lists of these.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key, this.showTrailing = true});

  final bool showTrailing;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final shape = context.shape;

    return Container(
      padding: space.cardPadding,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: shape.radiusCard,
        border: Border.all(
          color: context.colors.border,
          width: shape.hairline,
        ),
      ),
      child: Row(
        children: <Widget>[
          SkeletonBox.circle(diameter: shape.minTapTarget - space.sm),
          SizedBox(width: space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SkeletonBox.line(width: 120),
                SizedBox(height: space.sm),
                const SkeletonBox.line(width: 72),
              ],
            ),
          ),
          if (showTrailing) ...<Widget>[
            SizedBox(width: space.md),
            SkeletonBox(width: space.xxl, height: space.lg),
          ],
        ],
      ),
    );
  }
}

/// [count] skeleton rows with the page gutter already applied. The standard
/// loading state for any list screen.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.padding});

  final int count;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return ShimmerScope(
      child: ListView.separated(
        padding: padding ?? space.pageGutter.add(EdgeInsets.only(top: space.md)),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (context, _) => SizedBox(height: space.md),
        itemBuilder: (context, _) => const SkeletonRow(),
      ),
    );
  }
}
