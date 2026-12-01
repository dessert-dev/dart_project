import 'dart:collection';

import 'package:flutter/foundation.dart';

/// Favorite products of the app (by product id), shared by the list,
/// the grid and the detail screen.
class FavoritesProvider extends ChangeNotifier {
  final Set<int> _ids = {};

  /// Read-only view of the favorite ids.
  UnmodifiableSetView<int> get ids => UnmodifiableSetView(_ids);

  bool isFavorite(int id) => _ids.contains(id);

  /// Adds the id, or removes it when it is already a favorite.
  void toggle(int id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }
}
