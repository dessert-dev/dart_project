import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coffee_house/models/drink.dart';
import 'package:coffee_house/models/note_item.dart';
import 'package:coffee_house/providers/cart_provider.dart';
import 'package:coffee_house/providers/favorites_provider.dart';
import 'package:coffee_house/providers/notes_provider.dart';
import 'package:coffee_house/providers/settings_provider.dart';

Future<SharedPreferences> _prefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('NoteItem', () {
    test('toJson / fromJson round trip', () {
      const note = NoteItem(
        id: '1',
        title: 'Buy beans',
        dateText: '2026-12-01 14:30',
        isCompleted: true,
      );
      final copy = NoteItem.fromJson(
        jsonDecode(jsonEncode(note.toJson())) as Map<String, dynamic>,
      );
      expect(copy.id, '1');
      expect(copy.title, 'Buy beans');
      expect(copy.dateText, '2026-12-01 14:30');
      expect(copy.isCompleted, isTrue);
    });

    test('fromJson has null-safe fallbacks', () {
      final note = NoteItem.fromJson({'title': null, 'isCompleted': 'yes'});
      expect(note.id, '');
      expect(note.title, '');
      expect(note.dateText, '');
      expect(note.isCompleted, isFalse);
    });
  });

  group('NotesProvider', () {
    test('add prepends, toggle, remove, restore are saved to disk', () async {
      final prefs = await _prefs();
      final notes = NotesProvider(prefs);

      notes.add('first');
      notes.add('second');
      notes.add('   '); // ignored
      expect(notes.notes.map((n) => n.title), ['second', 'first']);
      expect(
        notes.notes.first.dateText,
        matches(RegExp(r'^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$')),
      );

      notes.toggle(notes.notes.last.id);
      expect(notes.doneCount, 1);

      final removed = notes.remove(notes.notes.first.id)!;
      expect(removed.index, 0);
      expect(notes.notes.map((n) => n.title), ['first']);

      // cold restart: a NEW provider from the same prefs
      var reborn = NotesProvider(prefs);
      expect(reborn.notes.map((n) => n.title), ['first']);
      expect(reborn.notes.first.isCompleted, isTrue);

      notes.restore(removed.note, removed.index);
      reborn = NotesProvider(prefs);
      expect(reborn.notes.map((n) => n.title), ['second', 'first']);
    });

    test('corrupt JSON gives an empty list, no crash', () async {
      final prefs = await _prefs({'notes_list': '{not json'});
      expect(NotesProvider(prefs).notes, isEmpty);
    });
  });

  group('SettingsProvider', () {
    test('falls back to Guest User', () async {
      final settings = SettingsProvider(await _prefs());
      expect(settings.displayName, 'Guest User');
      expect(settings.isDarkMode, isFalse);
    });

    test('save and clear the name', () async {
      final prefs = await _prefs();
      final settings = SettingsProvider(prefs);
      await settings.saveDisplayName('  Ann ');
      expect(settings.displayName, 'Ann');
      expect(prefs.getString('user_display_name'), 'Ann');
      await settings.saveDisplayName('   ');
      expect(settings.displayName, 'Guest User');
      expect(prefs.containsKey('user_display_name'), isFalse);
    });

    test('dark mode persists', () async {
      final prefs = await _prefs();
      await SettingsProvider(prefs).setDarkMode(true);
      expect(prefs.getBool('app_theme_dark_mode'), isTrue);
      expect(SettingsProvider(prefs).isDarkMode, isTrue);
    });
  });

  group('Cart and favorites persistence', () {
    const drink = Drink(
      id: 'product_1',
      name: 'Latte',
      category: 'Coffee',
      description: 'Milk',
      price: 1600,
      rating: 4.8,
      calories: 190,
      icon: Icons.local_cafe,
      color: Color(0xFF6D4C41),
      tags: ['Hot'],
      badge: 'Bestseller',
      image: 'https://example.com/latte.jpg',
    );

    test('cart is restored by a new provider', () async {
      final prefs = await _prefs();
      final cart = CartProvider(prefs: prefs);
      cart.add(drink, DrinkSize.large, 2);

      final reborn = CartProvider(prefs: prefs);
      expect(reborn.items, hasLength(1));
      final line = reborn.items.first;
      expect(line.drink.id, 'product_1');
      expect(line.drink.tags, ['Hot']);
      expect(line.drink.badge, 'Bestseller');
      expect(line.size, DrinkSize.large);
      expect(line.quantity, 2);
      expect(reborn.totalPrice, 2 * 2200);

      cart.clear();
      expect(CartProvider(prefs: prefs).isEmpty, isTrue);
    });

    test('corrupt cart data gives an empty cart', () async {
      final prefs = await _prefs({'cart_items': 'oops'});
      expect(CartProvider(prefs: prefs).isEmpty, isTrue);
    });

    test('favorites are restored by a new provider', () async {
      final prefs = await _prefs();
      final favorites = FavoritesProvider(prefs: prefs);
      favorites.toggle(3);
      favorites.toggle(5);
      favorites.toggle(3);
      expect(FavoritesProvider(prefs: prefs).ids, {5});
    });
  });
}
