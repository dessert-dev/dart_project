import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/local_storage.dart';
import 'auth_state.dart';

/// Login state machine: AuthInitial -> AuthLoading -> AuthSuccess / AuthError.
///
/// A Cubit is a Bloc without events: the UI calls methods ([login],
/// [logout]) and the methods `emit` new states.
class AuthCubit extends Cubit<AuthState> {
  static const demoEmail = 'student@narxoz.kz';
  static const demoPassword = '123456';
  static const demoUsername = 'Student';

  final SharedPreferences _prefs;

  /// Simulated network latency (tests pass [Duration.zero]).
  final Duration delay;

  /// If an e-mail of a previous session is stored, we start logged in.
  AuthCubit(this._prefs, {this.delay = const Duration(milliseconds: 1500)})
      : super(_initialFor(_prefs));

  static AuthState _initialFor(SharedPreferences prefs) {
    final email = prefs.getString(LocalStorage.authEmail);
    if (email == null || email.isEmpty) return const AuthInitial();
    return AuthSuccess(username: demoUsername, email: email);
  }

  Future<void> login(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || password.isEmpty) {
      emit(const AuthError('Enter email and password'));
      return;
    }

    emit(const AuthLoading());
    await Future<void>.delayed(delay); // simulated server request

    if (cleanEmail == demoEmail && password == demoPassword) {
      // Remember the session: ONLY the e-mail is saved, never the password.
      // Passwords / tokens belong in Keychain / KeyStore
      // (flutter_secure_storage), because SharedPreferences is plain text.
      await _prefs.setString(LocalStorage.authEmail, cleanEmail);
      emit(const AuthSuccess(username: demoUsername, email: demoEmail));
    } else {
      emit(const AuthError('Wrong email or password'));
    }
  }

  Future<void> logout() async {
    await _prefs.remove(LocalStorage.authEmail);
    emit(const AuthInitial());
  }
}
