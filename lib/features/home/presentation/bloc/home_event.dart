import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class HomeStarted extends HomeEvent {
  const HomeStarted();
}

class HomeLocationUpdated extends HomeEvent {
  final double latitude;
  final double longitude;
  const HomeLocationUpdated({required this.latitude, required this.longitude});
  @override
  List<Object?> get props => [latitude, longitude];
}

class HomePollNearbyBookings extends HomeEvent {
  final double latitude;
  final double longitude;
  const HomePollNearbyBookings({required this.latitude, required this.longitude});
  @override
  List<Object?> get props => [latitude, longitude];
}

class HomeToggleDutyStatus extends HomeEvent {
  final bool isOnDuty;
  const HomeToggleDutyStatus({required this.isOnDuty});
  @override
  List<Object?> get props => [isOnDuty];
}
