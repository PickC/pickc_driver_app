import 'package:equatable/equatable.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();
  @override
  List<Object?> get props => [];
}

class BookingAccepted extends BookingEvent {
  final String bookingNo;
  final String driverID;
  final String vehicleNo;
  const BookingAccepted({
    required this.bookingNo,
    required this.driverID,
    required this.vehicleNo,
  });
  @override
  List<Object?> get props => [bookingNo, driverID, vehicleNo];
}

class BookingRejected extends BookingEvent {
  final String bookingNo;
  final String driverID;
  final String reason;
  const BookingRejected({
    required this.bookingNo,
    required this.driverID,
    required this.reason,
  });
  @override
  List<Object?> get props => [bookingNo, driverID, reason];
}

class BookingReachedPickup extends BookingEvent {
  final String bookingNo;
  const BookingReachedPickup({required this.bookingNo});
  @override
  List<Object?> get props => [bookingNo];
}

class BookingReachedDestination extends BookingEvent {
  final String bookingNo;
  const BookingReachedDestination({required this.bookingNo});
  @override
  List<Object?> get props => [bookingNo];
}

class BookingCompleted extends BookingEvent {
  final String bookingNo;
  const BookingCompleted({required this.bookingNo});
  @override
  List<Object?> get props => [bookingNo];
}

class BookingCancelledExternally extends BookingEvent {
  final String bookingNo;
  const BookingCancelledExternally({required this.bookingNo});
  @override
  List<Object?> get props => [bookingNo];
}
