import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_image.dart';

/// Swipeable gallery: PageView.builder + "1 / 3" counter + animated dots.
/// Only the first page carries the Hero tag (a tag must be unique on a screen).
///
/// The API usually has one photo per product, so the 3 pages are 3 views of
/// it: whole photo, full-bleed and close-up. If the product has its own
/// `images` list, every page shows its own photo.
class ImageCarousel extends StatefulWidget {
  final Product product;

  /// Extra widgets on top of the photo (favorite button, badge).
  final List<Widget> overlays;

  const ImageCarousel({
    super.key,
    required this.product,
    this.overlays = const [],
  });

  @override
  State<ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<ImageCarousel> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Page content: different "views" of the same photo.
  Widget _page(String url, int i) {
    if (widget.product.hasOwnGallery) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: ProductImage(url: url),
      );
    }
    switch (i) {
      case 0: // whole photo
        return Padding(
          padding: const EdgeInsets.all(24),
          child: ProductImage(url: url),
        );
      case 1: // full-bleed
        return SizedBox.expand(
            child: ProductImage(url: url, fit: BoxFit.cover));
      default: // close-up: scaled and clipped
        return ClipRect(
          child: Transform.scale(
            scale: 1.8,
            child: SizedBox.expand(
              child: ProductImage(url: url, fit: BoxFit.cover),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.galleryImages;
    final scheme = Theme.of(context).colorScheme;
    final tints = [
      scheme.surfaceContainerLowest,
      scheme.surfaceContainer,
      scheme.surfaceContainerHigh,
    ];

    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final page = _page(images[i], i);
              return Container(
                color: tints[i % tints.length],
                child: i == 0
                    ? Hero(
                        tag: 'product_image_${widget.product.id}',
                        child: page,
                      )
                    : page,
              );
            },
          ),
          ...widget.overlays,
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black54, // chip over the photo
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                '${_index + 1} / ${images.length}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < images.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _index ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? scheme.primary : scheme.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
