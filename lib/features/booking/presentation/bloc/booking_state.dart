import 'package:equatable/equatable.dart';

abstract class BookingState extends Equatable {
  const BookingState();
  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class BookingLoading extends BookingState {
  const BookingLoading();
}

class BookingActionSuccess extends BookingState {
  final String message;
  const BookingActionSuccess({required this.message});
  @override
  List<Object?> get props => [message];
}

class BookingActionFailure extends BookingState {
  final String message;
  const BookingActionFailure({required this.message});
  @override
  List<Object?> get props => [message];
}
