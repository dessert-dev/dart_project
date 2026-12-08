import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_storage.dart';

/// Dark mode and the user's display name (LAB 11).
///
/// It gets the already-loaded [SharedPreferences] from `main()`, so the saved
/// values are available synchronously on the very first frame.
class SettingsProvider extends ChangeNotifier {
  final SharedPreferences _prefs;

  SettingsProvider(this._prefs);

  bool get isDarkMode => _prefs.getBool(LocalStorage.darkMode) ?? false;

  /// The saved name, or 'Guest User' when nothing was saved.
  String get displayName =>
      _prefs.getString(LocalStorage.displayName) ?? LocalStorage.guestName;

  /// The saved name only (empty when there is none): for the text field.
  String get savedName => _prefs.getString(LocalStorage.displayName) ?? '';

  Future<void> setDarkMode(bool value) async {
    await _prefs.setBool(LocalStorage.darkMode, value);
    notifyListeners();
  }

  /// Saves the trimmed name; an empty name removes the key (back to Guest).
  Future<void> saveDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      await _prefs.remove(LocalStorage.displayName);
    } else {
      await _prefs.setString(LocalStorage.displayName, trimmed);
    }
    notifyListeners();
  }
}
