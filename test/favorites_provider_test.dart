import 'package:flutter_test/flutter_test.dart';

import 'package:coffee_house/providers/favorites_provider.dart';

void main() {
  test('toggle adds, then removes an id and notifies listeners', () {
    final favorites = FavoritesProvider();
    var notifications = 0;
    favorites.addListener(() => notifications++);

    expect(favorites.isFavorite(1), isFalse);
    favorites.toggle(1);
    expect(favorites.isFavorite(1), isTrue);
    expect(favorites.ids, {1});

    favorites.toggle(1);
    expect(favorites.isFavorite(1), isFalse);
    expect(notifications, 2);
  });
}
