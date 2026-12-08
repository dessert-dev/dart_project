import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_storage.dart';

/// Favorite products of the app (by product id), shared by the list,
/// the grid and the detail screen.
class FavoritesProvider extends ChangeNotifier {
  final Set<int> _ids = {};
  final SharedPreferences? _prefs;

  /// With [prefs] the ids are loaded on creation and saved after every
  /// change (LAB 11). Without it the favorites live in memory only.
  FavoritesProvider({SharedPreferences? prefs}) : _prefs = prefs {
    final saved = _prefs?.getStringList(LocalStorage.favoriteIds);
    if (saved != null) _ids.addAll(saved.map(int.tryParse).whereType<int>());
  }

  /// Read-only view of the favorite ids.
  UnmodifiableSetView<int> get ids => UnmodifiableSetView(_ids);

  bool isFavorite(int id) => _ids.contains(id);

  /// Adds the id, or removes it when it is already a favorite.
  void toggle(int id) {
    if (!_ids.remove(id)) _ids.add(id);
    _prefs?.setStringList(
      LocalStorage.favoriteIds,
      _ids.map((i) => '$i').toList(),
    );
    notifyListeners();
  }
}
