import 'package:flutter/material.dart';

import '../../../../core/design/palette.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';

/// "Continue with Google".
///
/// An outlined [AppButton] would be the obvious reuse, but Google's
/// branding guidelines require their own mark at a fixed size next to the
/// label, so this composes [Pressable] directly and keeps every other
/// token — height, radius, border, press feedback, haptic — identical to
/// the buttons beside it.
///
/// The mark is drawn rather than loaded from an asset to keep the project
/// free of binary files. For a Play Store release, replace [_GoogleMark]
/// with Google's official asset.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    required this.isLoading,
    this.label = 'Continue with Google',
  });

  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;
    final enabled = onPressed != null && !isLoading;

    return Opacity(
      opacity: enabled || isLoading ? 1 : 0.4,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        borderRadius: shape.radiusSmall,
        semanticLabel: label,
        enforceMinTapTarget: false,
        child: Container(
          height: shape.minTapTarget + space.xs,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: shape.radiusSmall,
            border: Border.all(color: colors.border, width: shape.hairline),
          ),
          child: AnimatedSwitcher(
            duration: motion.micro,
            switchInCurve: motion.enter,
            switchOutCurve: motion.exit,
            child: isLoading
                ? const _Loading(key: ValueKey<bool>(true))
                : Row(
                    key: const ValueKey<bool>(false),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const _GoogleMark(),
                      SizedBox(width: space.md),
                      Text(label, style: context.type.button),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A shimmering bar instead of a spinner, matching the app's "loading is
/// shimmer, never a spinner" rule.
class _Loading extends StatelessWidget {
  const _Loading({super.key});

  @override
  Widget build(BuildContext context) => ShimmerScope(
        child: SkeletonBox(
          width: context.space.xxxl * 2,
          height: context.space.md,
        ),
      );
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  /// Google's four brand colours, quartered around a ring. Not an exact
  /// reproduction of the logo — a placeholder that is recognisably theirs
  /// without shipping their asset.
  static const List<Color> _brand = Palette.googleBrand;

  @override
  Widget build(BuildContext context) {
    final size = context.shape.iconMedium;
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleMarkPainter(_brand)),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter(this.brand);

  final List<Color> brand;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.22;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.width - stroke) / 2,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Four quarter arcs, starting at three o'clock.
    const quarter = 1.5707963267948966;
    for (var i = 0; i < 4; i++) {
      paint.color = brand[i];
      canvas.drawArc(rect, quarter * i, quarter, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}
