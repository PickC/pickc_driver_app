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
  final String? otp;
  const BookingActionSuccess({required this.message, this.otp});
  @override
  List<Object?> get props => [message, otp];
}

class BookingActionFailure extends BookingState {
  final String message;
  const BookingActionFailure({required this.message});
  @override
  List<Object?> get props => [message];
}

class BookingCancelledByCustomer extends BookingState {
  final String bookingNo;
  const BookingCancelledByCustomer({required this.bookingNo});
  @override
  List<Object?> get props => [bookingNo];
}
