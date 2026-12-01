import 'package:flutter_test/flutter_test.dart';

import 'package:coffee_house/widgets/product_image.dart';

void main() {
  test('network menu photos fall back to the bundled asset', () {
    expect(
      ProductImage.bundledFallback(
        'https://raw.githubusercontent.com/u/r/main/assets/images/latte.jpg',
      ),
      'assets/images/latte.jpg',
    );
  });

  test('other URLs and asset paths have no fallback', () {
    expect(ProductImage.bundledFallback('https://example.com/a.png'), isNull);
    expect(ProductImage.bundledFallback('assets/images/latte.jpg'), isNull);
    expect(ProductImage.bundledFallback(''), isNull);
  });
}
