/// Keys of the values stored with `shared_preferences` (LAB 11).
///
/// One place for all keys, so a typo cannot silently create a second value.
class LocalStorage {
  LocalStorage._();

  static const String darkMode = 'app_theme_dark_mode'; // bool
  static const String displayName = 'user_display_name'; // String
  static const String notes = 'notes_list'; // String (JSON list)
  static const String cartItems = 'cart_items'; // String (JSON list)
  static const String favoriteIds = 'favorite_ids'; // List<String>

  /// Shown in the header when no name was saved.
  static const String guestName = 'Guest User';
}
