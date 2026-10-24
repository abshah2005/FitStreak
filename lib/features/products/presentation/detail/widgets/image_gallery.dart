import 'package:flutter/material.dart';

import '../../../../../core/widgets/app_network_image.dart';

class ImageGallery extends StatefulWidget {
  const ImageGallery({super.key, required this.productId, required this.urls});

  final int productId;
  final List<String> urls;

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls.isEmpty ? const [''] : widget.urls;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.15,
          child: PageView.builder(
            itemCount: urls.length,
            onPageChanged: (index) => setState(() => _page = index),
            itemBuilder: (context, index) {
              final image = AppNetworkImage(url: urls[index], fit: BoxFit.contain);
              // Only the first image flies in from the list tile.
              return index == 0
                  ? Hero(tag: 'product-image-${widget.productId}', child: image)
                  : image;
            },
          ),
        ),
        if (urls.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < urls.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page ? scheme.primary : scheme.outlineVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
