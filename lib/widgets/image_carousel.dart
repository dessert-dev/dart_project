import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_image.dart';

/// Swipeable gallery: PageView.builder + "1 / 3" counter + animated dots.
/// Only the first page carries the Hero tag (a tag must be unique on a screen).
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
  static const _tints = [Colors.white, Color(0xFFF5EBDD), Color(0xFFFFF5E6)];

  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.galleryImages;
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 320,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) {
              final image = Padding(
                padding: const EdgeInsets.all(24),
                child: ProductImage(url: images[i]),
              );
              return Container(
                color: _tints[i % _tints.length],
                child: i == 0
                    ? Hero(
                        tag: 'product_image_${widget.product.id}',
                        child: image,
                      )
                    : image,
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
                color: Colors.black54,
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
                      color: i == _index ? primary : Colors.black26,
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
