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

  /// LAB 13: the photo journal (JSON list of JournalEntry).
  static const String journalEntries = 'journal_entries'; // String (JSON list)

  /// LAB 12: e-mail of the logged-in user (the "remember me" session).
  /// ONLY the e-mail. Passwords and tokens never go to SharedPreferences
  /// (plain text): they belong in Keychain / KeyStore (flutter_secure_storage).
  static const String authEmail = 'auth_email'; // String

  /// Shown in the header when no name was saved.
  static const String guestName = 'Guest User';
}
