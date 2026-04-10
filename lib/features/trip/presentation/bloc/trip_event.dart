import 'package:equatable/equatable.dart';
import '../../data/models/trip.dart';

abstract class TripEvent extends Equatable {
  const TripEvent();
  @override
  List<Object?> get props => [];
}

class TripCheckCurrent extends TripEvent {
  final String driverId;
  const TripCheckCurrent({required this.driverId});
  @override
  List<Object?> get props => [driverId];
}

class TripStarted extends TripEvent {
  final StartTripRequest request;
  const TripStarted({required this.request});
  @override
  List<Object?> get props => [request];
}

class TripDistanceUpdated extends TripEvent {
  final String tripId;
  final double distanceTravelled;
  const TripDistanceUpdated({
    required this.tripId,
    required this.distanceTravelled,
  });
  @override
  List<Object?> get props => [tripId, distanceTravelled];
}

class TripEnded extends TripEvent {
  final EndTripRequest request;
  const TripEnded({required this.request});
  @override
  List<Object?> get props => [request];
}

class TripGpsReported extends TripEvent {
  final TripMonitorRequest request;
  const TripGpsReported({required this.request});
  @override
  List<Object?> get props => [request];
}

/// Fired by the GPS stream during active trip.
/// Triggers SignalR push + periodic REST audit.
class TripLocationTick extends TripEvent {
  final double latitude;
  final double longitude;
  final double? bearing;
  final double? speedKmh;

  const TripLocationTick({
    required this.latitude,
    required this.longitude,
    this.bearing,
    this.speedKmh,
  });

  @override
  List<Object?> get props => [latitude, longitude, bearing, speedKmh];
}
