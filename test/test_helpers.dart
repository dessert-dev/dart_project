import 'package:shared_preferences/shared_preferences.dart';

/// Mock prefs of a user who is already logged in (skips the login screen).
const loggedIn = <String, Object>{'auth_email': 'student@narxoz.kz'};

Future<SharedPreferences> mockPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}
