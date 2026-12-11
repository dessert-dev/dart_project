import 'package:flutter_test/flutter_test.dart';

import 'package:coffee_house/blocs/auth/auth_cubit.dart';
import 'package:coffee_house/blocs/auth/auth_state.dart';

import 'test_helpers.dart';

void main() {
  const ok = AuthSuccess(username: 'Student', email: 'student@narxoz.kz');

  test('initial state is AuthInitial', () async {
    final cubit = AuthCubit(await mockPrefs(), delay: Duration.zero);
    expect(cubit.state, const AuthInitial());
  });

  test('correct credentials: AuthLoading, then AuthSuccess', () async {
    final cubit = AuthCubit(await mockPrefs(), delay: Duration.zero);
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder([const AuthLoading(), ok]),
    );
    await cubit.login('student@narxoz.kz', '123456');
    await expectation;
  });

  test('e-mail is trimmed and lower-cased', () async {
    final cubit = AuthCubit(await mockPrefs(), delay: Duration.zero);
    await cubit.login('  Student@Narxoz.KZ ', '123456');
    expect(cubit.state, ok);
  });

  test('wrong password: AuthLoading, then AuthError', () async {
    final cubit = AuthCubit(await mockPrefs(), delay: Duration.zero);
    final expectation = expectLater(
      cubit.stream,
      emitsInOrder([
        const AuthLoading(),
        const AuthError('Wrong email or password'),
      ]),
    );
    await cubit.login('student@narxoz.kz', 'nope123');
    await expectation;
  });

  test('empty fields: AuthError without loading', () async {
    final cubit = AuthCubit(await mockPrefs(), delay: Duration.zero);
    await cubit.login('', '');
    expect(cubit.state, const AuthError('Enter email and password'));
  });

  test('the delay is real: still loading before it ends', () async {
    final cubit = AuthCubit(
      await mockPrefs(),
      delay: const Duration(milliseconds: 50),
    );
    final future = cubit.login('student@narxoz.kz', '123456');
    expect(cubit.state, const AuthLoading());
    await future;
    expect(cubit.state, ok);
  });

  test('session is remembered by a new cubit (only the e-mail)', () async {
    final prefs = await mockPrefs();
    await AuthCubit(prefs, delay: Duration.zero)
        .login('student@narxoz.kz', '123456');
    expect(prefs.getString('auth_email'), 'student@narxoz.kz');

    expect(AuthCubit(prefs, delay: Duration.zero).state, ok);
  });

  test('the password is never stored in prefs', () async {
    final prefs = await mockPrefs();
    await AuthCubit(prefs, delay: Duration.zero)
        .login('student@narxoz.kz', '123456');
    for (final key in prefs.getKeys()) {
      expect(prefs.get(key).toString(), isNot(contains('123456')));
    }
    expect(prefs.getKeys(), {'auth_email'});
  });

  test('failed login saves nothing', () async {
    final prefs = await mockPrefs();
    await AuthCubit(prefs, delay: Duration.zero).login('a@b.kz', 'wrong1');
    expect(prefs.containsKey('auth_email'), isFalse);
  });

  test('logout: AuthInitial and the key is removed', () async {
    final prefs = await mockPrefs(loggedIn);
    final cubit = AuthCubit(prefs, delay: Duration.zero);
    expect(cubit.state, ok);

    await cubit.logout();
    expect(cubit.state, const AuthInitial());
    expect(prefs.containsKey('auth_email'), isFalse);
    expect(AuthCubit(prefs, delay: Duration.zero).state, const AuthInitial());
  });

  group('Equatable', () {
    test('equal states are ==', () {
      expect(const AuthError('x'), const AuthError('x'));
      expect(const AuthError('x'), isNot(const AuthError('y')));
      expect(const AuthLoading(), const AuthLoading());
      expect(
          ok.hashCode,
          const AuthSuccess(
            username: 'Student',
            email: 'student@narxoz.kz',
          ).hashCode);
    });

    test('emitting an equal state is ignored', () async {
      final cubit = AuthCubit(await mockPrefs(), delay: Duration.zero);
      final states = <AuthState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.login('', ''); // AuthError(Enter ...)
      await cubit.login('', ''); // equal state: no second emission
      await Future<void>.delayed(Duration.zero);
      expect(states, [const AuthError('Enter email and password')]);
      await sub.cancel();
    });
  });
}
