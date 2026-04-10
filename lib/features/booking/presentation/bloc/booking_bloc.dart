import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/booking.dart';
import '../../data/repositories/booking_repository.dart';
import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository _bookingRepository;

  BookingBloc({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository,
        super(const BookingInitial()) {
    on<BookingAccepted>(_onAccepted);
    on<BookingRejected>(_onRejected);
    on<BookingReachedPickup>(_onReachedPickup);
    on<BookingReachedDestination>(_onReachedDestination);
    on<BookingCompleted>(_onCompleted);
  }

  Future<void> _onAccepted(
    BookingAccepted event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      await _bookingRepository.confirmBooking(BookingConfirmRequest(
        bookingNo: event.bookingNo,
        driverID: event.driverID,
        vehicleNo: event.vehicleNo,
      ));
      emit(const BookingActionSuccess(message: 'Booking confirmed'));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }

  Future<void> _onRejected(
    BookingRejected event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      await _bookingRepository.cancelBooking(BookingCancelRequest(
        bookingNo: event.bookingNo,
        driverID: event.driverID,
        cancelRemarks: event.reason,
      ));
      emit(const BookingActionSuccess(message: 'Booking rejected'));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }

  Future<void> _onReachedPickup(
    BookingReachedPickup event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      await _bookingRepository.markReachedPickup(event.bookingNo);
      emit(const BookingActionSuccess(message: 'Reached pickup location'));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }

  Future<void> _onReachedDestination(
    BookingReachedDestination event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      await _bookingRepository.markReachedDestination(event.bookingNo);
      emit(const BookingActionSuccess(message: 'Reached destination'));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }

  Future<void> _onCompleted(
    BookingCompleted event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      await _bookingRepository.completeBooking(event.bookingNo);
      emit(const BookingActionSuccess(message: 'Booking completed'));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }
}
