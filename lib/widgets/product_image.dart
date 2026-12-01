import 'package:flutter/material.dart';

/// Picture of a product: a bundled asset (`assets/...`) or a network image.
/// Shows a spinner while loading. If a menu photo (`.../assets/images/x.jpg`)
/// cannot be downloaded (offline), the bundled copy is shown instead; only
/// then the placeholder.
class ProductImage extends StatelessWidget {
  final String url;
  final BoxFit fit;

  const ProductImage({super.key, required this.url, this.fit = BoxFit.contain});

  /// Bundled copy of a menu photo, or null when the URL has none.
  /// `https://host/.../assets/images/latte.jpg` -> `assets/images/latte.jpg`.
  static String? bundledFallback(String url) {
    if (url.startsWith('assets/')) return null;
    final path = Uri.tryParse(url)?.path ?? '';
    if (!path.contains('/assets/images/')) return null;
    final name = path.substring(path.lastIndexOf('/') + 1);
    return name.isEmpty ? null : 'assets/images/$name';
  }

  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _placeholder(context);
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      );
    }
    return Image.network(
      url,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        final bundled = bundledFallback(url);
        if (bundled == null) return _placeholder(context);
        return Image.asset(
          bundled,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => _placeholder(context),
        );
      },
    );
  }
}
