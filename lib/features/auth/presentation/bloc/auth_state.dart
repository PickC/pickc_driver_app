import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any auth check has run.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Auth operation in progress (login, logout, token check).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Driver is authenticated and has a valid session.
class AuthAuthenticated extends AuthState {
  final String userId;

  const AuthAuthenticated({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// No valid session — show login screen.
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Authentication failed (wrong credentials, network error, etc.).
class AuthFailure extends AuthState {
  final String message;

  const AuthFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
