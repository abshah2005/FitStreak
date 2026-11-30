import 'package:flutter/material.dart';

/// `Image.network` with consistent loading and error placeholders.
///
/// Wrapping it means that if you later add caching (cached_network_image) you
/// change one file instead of every screen.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.errorWidget,
  });

  final String url;
  final BoxFit fit;
  final BorderRadius borderRadius;

  /// Shown instead of the generic broken-image icon when the image fails or
  /// the URL is empty. An avatar wants initials here, not a torn-page icon
  /// where someone's face should be.
  final Widget? errorWidget;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const SizedBox.expand(),
    );

    final fallback = errorWidget ??
        Stack(
          fit: StackFit.expand,
          children: [
            placeholder,
            const Center(child: Icon(Icons.broken_image_outlined)),
          ],
        );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              fit: fit,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stack) => fallback,
            ),
    );
  }
}
