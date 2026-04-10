import 'package:equatable/equatable.dart';
import '../../../booking/data/models/booking.dart';
import '../../../driver/data/models/driver_profile.dart';

abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final DriverProfile profile;
  final bool isOnDuty;
  final List<Booking> nearbyBookings;
  final double? currentLat;
  final double? currentLng;

  const HomeLoaded({
    required this.profile,
    required this.isOnDuty,
    required this.nearbyBookings,
    this.currentLat,
    this.currentLng,
  });

  HomeLoaded copyWith({
    DriverProfile? profile,
    bool? isOnDuty,
    List<Booking>? nearbyBookings,
    double? currentLat,
    double? currentLng,
  }) =>
      HomeLoaded(
        profile: profile ?? this.profile,
        isOnDuty: isOnDuty ?? this.isOnDuty,
        nearbyBookings: nearbyBookings ?? this.nearbyBookings,
        currentLat: currentLat ?? this.currentLat,
        currentLng: currentLng ?? this.currentLng,
      );

  @override
  List<Object?> get props =>
      [profile, isOnDuty, nearbyBookings, currentLat, currentLng];
}

class HomeError extends HomeState {
  final String message;
  const HomeError({required this.message});
  @override
  List<Object?> get props => [message];
}
