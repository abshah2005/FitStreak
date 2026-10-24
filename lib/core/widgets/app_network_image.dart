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
  });

  final String url;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const SizedBox.expand(),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              fit: fit,
              loadingBuilder: (context, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (context, error, stack) => Stack(
                fit: StackFit.expand,
                children: [
                  placeholder,
                  const Center(child: Icon(Icons.broken_image_outlined)),
                ],
              ),
            ),
    );
  }
}
