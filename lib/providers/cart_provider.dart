import 'dart:collection';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/drink.dart';
import '../services/local_storage.dart';

/// A cart line that was removed, with the index it had (for UNDO).
class RemovedLine {
  final CartItem item;
  final int index;

  const RemovedLine(this.item, this.index);
}

/// The single, global shopping cart of the app (Lab 9).
///
/// It extends [ChangeNotifier]: every method that changes the cart calls
/// [notifyListeners], and every widget that "watches" the provider
/// (AppBar badge, product buttons, cart screen) rebuilds automatically.
/// That is why both screens are always in sync.
class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  final SharedPreferences? _prefs;

  /// With [prefs] the cart is loaded on creation and saved after every
  /// change (LAB 11). Without it the cart lives in memory only.
  CartProvider({SharedPreferences? prefs}) : _prefs = prefs {
    _load();
  }

  void _load() {
    final raw = _prefs?.getString(LocalStorage.cartItems);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _items.addAll(
          decoded.whereType<Map<String, dynamic>>().map(CartItem.fromJson),
        );
      }
    } catch (_) {
      _items.clear(); // corrupt data: start with an empty cart
    }
  }

  // Every change of the cart calls notifyListeners, so saving here covers
  // add / remove / quantity / clear / UNDO in one place.
  @override
  void notifyListeners() {
    _prefs?.setString(
      LocalStorage.cartItems,
      jsonEncode(_items.map((i) => i.toJson()).toList()),
    );
    super.notifyListeners();
  }

  /// Read-only view: widgets cannot change the cart without notifying.
  UnmodifiableListView<CartItem> get items => UnmodifiableListView(_items);

  bool get isEmpty => _items.isEmpty;

  /// Sum of quantities: the number shown in the AppBar badge.
  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);

  /// Total price of the whole cart.
  int get totalPrice => _items.fold(0, (sum, item) => sum + item.total);

  /// Is at least one line of this drink in the cart?
  bool contains(String drinkId) => _items.any((i) => i.drink.id == drinkId);

  /// Adds a drink; if the same drink + size is already there, the quantity grows.
  void add(Drink drink, DrinkSize size, int quantity) {
    final index = _items.indexWhere(
      (i) => i.drink.id == drink.id && i.size == size,
    );
    if (index == -1) {
      _items.add(CartItem(drink: drink, size: size, quantity: quantity));
    } else {
      _items[index].quantity += quantity;
    }
    notifyListeners();
  }

  /// "Add to Cart" toggle. Returns true if the drink is now in the cart.
  bool toggle(Drink drink) {
    if (contains(drink.id)) {
      _items.removeWhere((i) => i.drink.id == drink.id);
      notifyListeners();
      return false;
    }
    add(drink, DrinkSize.small, 1);
    return true;
  }

  /// Removes EVERY line (all sizes) of one drink. Returns the removed lines
  /// with their old indexes, so [restoreLines] can undo it exactly.
  List<RemovedLine> removeDrink(String drinkId) {
    final removed = <RemovedLine>[
      for (var i = 0; i < _items.length; i++)
        if (_items[i].drink.id == drinkId) RemovedLine(_items[i], i),
    ];
    if (removed.isEmpty) return removed;
    _items.removeWhere((i) => i.drink.id == drinkId);
    notifyListeners();
    return removed;
  }

  /// UNDO for [removeDrink]: puts every line back at its old position.
  void restoreLines(List<RemovedLine> lines) {
    for (final line in lines) {
      if (_items.contains(line.item)) continue;
      final index = line.index > _items.length ? _items.length : line.index;
      _items.insert(index, line.item);
    }
    notifyListeners();
  }

  /// +1 / -1 for one line. Never goes below 1 (use [removeLine] for that).
  void changeQuantity(CartItem item, int delta) {
    if (!_items.contains(item) || item.quantity + delta < 1) return;
    item.quantity += delta;
    notifyListeners();
  }

  /// Removes one line. Returns its old index (for UNDO), or -1.
  int removeLine(CartItem item) {
    final index = _items.indexOf(item);
    if (index == -1) return -1;
    _items.removeAt(index);
    notifyListeners();
    return index;
  }

  /// UNDO for [removeLine]: puts the line back at its old position.
  void restoreLine(CartItem item, int index) {
    if (_items.contains(item)) return;
    _items.insert(index > _items.length ? _items.length : index, item);
    notifyListeners();
  }

  /// "Clear All". Returns the removed lines so the UI can offer UNDO.
  List<CartItem> clear() {
    final backup = List<CartItem>.of(_items);
    _items.clear();
    notifyListeners();
    return backup;
  }

  /// UNDO for [clear].
  void restoreAll(List<CartItem> backup) {
    _items
      ..clear()
      ..addAll(backup);
    notifyListeners();
  }
}
