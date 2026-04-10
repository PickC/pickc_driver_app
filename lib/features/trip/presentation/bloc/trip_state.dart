import 'package:equatable/equatable.dart';
import '../../data/models/trip.dart';

abstract class TripState extends Equatable {
  const TripState();
  @override
  List<Object?> get props => [];
}

class TripInitial extends TripState {
  const TripInitial();
}

class TripLoading extends TripState {
  const TripLoading();
}

/// No active trip — driver is idle
class TripNone extends TripState {
  const TripNone();
}

/// There is an active trip in progress
class TripActive extends TripState {
  final Trip trip;
  const TripActive({required this.trip});
  @override
  List<Object?> get props => [trip];
}

class TripActionSuccess extends TripState {
  final String message;
  const TripActionSuccess({required this.message});
  @override
  List<Object?> get props => [message];
}

class TripError extends TripState {
  final String message;
  const TripError({required this.message});
  @override
  List<Object?> get props => [message];
}
