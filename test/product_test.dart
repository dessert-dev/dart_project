import 'package:flutter_test/flutter_test.dart';

import 'package:coffee_house/models/drink.dart';
import 'package:coffee_house/models/product.dart';

void main() {
  test('fromJson parses a full API object', () {
    final p = Product.fromJson({
      'id': 1,
      'title': 'Latte',
      'price': 109.95,
      'description': 'Milk coffee',
      'category': 'Coffee',
      'image': 'https://example.com/a.png',
      'rating': {'rate': 3.9, 'count': 120},
    });
    expect(p.id, 1);
    expect(p.title, 'Latte');
    expect(p.price, 109.95);
    expect(p.rating, 3.9);
    expect(p.reviewCount, 120);
    expect(p.imageUrl, 'https://example.com/a.png');
  });

  test('integer price and rate do not crash (int -> double)', () {
    final p = Product.fromJson({
      'id': 5,
      'title': 'Cheesecake',
      'price': 1800,
      'rating': {'rate': 5, 'count': 400},
    });
    expect(p.price, 1800.0);
    expect(p.price, isA<double>());
    expect(p.rating, 5.0);
  });

  test('missing fields fall back to safe defaults', () {
    final p = Product.fromJson({});
    expect(p.id, 0);
    expect(p.title, 'Untitled');
    expect(p.price, 0.0);
    expect(p.description, '');
    expect(p.category, 'other');
    expect(p.imageUrl, '');
    expect(p.rating, 0.0);
    expect(p.reviewCount, 0);
  });

  test('deep link and gallery', () {
    final p = Product.fromJson({'id': 7, 'image': 'https://example.com/a.png'});
    expect(p.deepLink, 'narxoz://store/product/7');
    expect(p.galleryImages.length, 3);
    expect(p.hasOwnGallery, isFalse);

    final own = Product.fromJson({
      'id': 7,
      'image': 'a.png',
      'images': ['a.png', 'b.png', 5],
    });
    expect(own.galleryImages, ['a.png', 'b.png']);
    expect(own.hasOwnGallery, isTrue);
  });

  test('coffee fields: parsed when present, defaults when missing', () {
    final coffee = Product.fromJson({
      'id': 2,
      'title': 'Latte',
      'category': 'Coffee',
      'calories': 190,
      'tags': ['Hot', 'Milk', 7],
      'badge': 'Bestseller',
    });
    expect(coffee.calories, 190);
    expect(coffee.tags, ['Hot', 'Milk']); // non-strings are ignored
    expect(coffee.badge, 'Bestseller');
    expect(coffee.hasSizes, isTrue); // Coffee / Cold / Tea come in S / M / L

    final dessert = Product.fromJson({'category': 'Dessert'});
    expect(dessert.hasSizes, isFalse);
    final explicit =
        Product.fromJson({'category': 'Coffee', 'hasSizes': false});
    expect(explicit.hasSizes, isFalse);
    final store = Product.fromJson({'category': "men's clothing"});
    expect(store.hasSizes, isFalse);
    expect(store.calories, 0);
    expect(store.tags, isEmpty);
  });

  test('toDrink adapts the product for the catalog widgets and the cart', () {
    final d = Product.fromJson({
      'id': 3,
      'title': 'Latte',
      'price': 1600,
      'category': 'Coffee',
      'image': 'assets/images/latte.jpg',
      'calories': 190,
    }).toDrink();
    expect(d.id, 'product_3');
    expect(d.name, 'Latte');
    expect(d.price, 1600);
    expect(d.hasSizes, isTrue);
    expect(d.priceFor(DrinkSize.large), 2200);
    expect(d.calories, 190);
    expect(d.image, 'assets/images/latte.jpg');

    expect(Product.fromJson({'id': 4, 'price': 109.95}).toDrink().price, 110);
    expect(Product.fromJson({'id': 4}).toDrink().image, isNull);
  });
}
