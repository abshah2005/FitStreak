import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'pressable.dart';

/// How much a card lifts off the background.
enum CardTier {
  /// The default. Sits on `background`, resting shadow.
  resting,

  /// A card that matters more than its neighbours — the hero panel.
  /// `surfaceElevated` plus the raised shadow.
  raised,

  /// No fill, a hairline border. For a card whose content is itself
  /// colourful, where another filled rectangle would fight it.
  outlined,
}

/// Every card in the app. Screens never build a `Container` with their own
/// colour, radius and shadow.
///
/// Depth comes from the surface tier plus a shadow in light mode, and from
/// the tier alone in dark mode, where [AppElevation.dark]'s resting shadow
/// is deliberately empty.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.tier = CardTier.resting,
    this.padding,
    this.onTap,
    this.onLongPress,
    this.accentBorder,
    this.semanticLabel,
  });

  final Widget child;
  final CardTier tier;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Replaces the hairline border with a tinted one, so a card can carry
  /// its habit's colour without being flooded with it.
  final Color? accentBorder;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shape = context.shape;
    final motion = context.motion;

    final (Color fill, List<BoxShadow> shadow) = switch (tier) {
      CardTier.resting => (colors.surface, context.elevation.resting),
      CardTier.raised => (colors.surfaceElevated, context.elevation.raised),
      CardTier.outlined => (Colors.transparent, const <BoxShadow>[]),
    };

    final borderColour = accentBorder ??
        (tier == CardTier.outlined ? colors.border : colors.border);

    // AnimatedContainer, not Container: the fill and the border have to
    // cross-fade when the theme switches or when a habit is completed, and
    // an implicit animation is all that needs.
    final Widget surface = AnimatedContainer(
      duration: motion.standard,
      curve: motion.inPlace,
      padding: padding ?? context.space.cardPadding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: shape.radiusCard,
        boxShadow: shadow,
        border: Border.all(
          color: tier == CardTier.raised && accentBorder == null
              ? Colors.transparent
              : borderColour,
          width: shape.hairline,
        ),
      ),
      child: child,
    );

    if (onTap == null && onLongPress == null) return surface;

    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: shape.radiusCard,
      semanticLabel: semanticLabel,
      // A whole card squeezing 3% looks like the screen flexed. Half that
      // reads as the card being pushed.
      scale: 1 - (1 - motion.pressScale) / 2,
      enforceMinTapTarget: false,
      child: surface,
    );
  }
}
