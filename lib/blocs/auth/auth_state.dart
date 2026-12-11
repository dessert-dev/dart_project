import 'package:equatable/equatable.dart';

/// States of the login flow (LAB 12).
///
/// Every state is immutable (all fields `final`) and extends [Equatable]:
/// two states with the same data are `==`, so `emit` of an equal state is
/// ignored and BlocBuilder does not rebuild for nothing.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Nobody is logged in yet.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// The (simulated) server request is in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Logged in.
class AuthSuccess extends AuthState {
  final String username;
  final String email;

  const AuthSuccess({required this.username, required this.email});

  @override
  List<Object?> get props => [username, email];
}

/// Login failed; [message] is shown in a red SnackBar.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
