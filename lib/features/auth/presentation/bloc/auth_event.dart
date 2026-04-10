import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  final String driverId;
  final String password;
  final double? latitude;
  final double? longitude;

  const AuthLoginRequested({
    required this.driverId,
    required this.password,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [driverId, password, latitude, longitude];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
