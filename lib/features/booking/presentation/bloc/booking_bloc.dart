import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/booking_signalr_service.dart';
import '../../data/models/booking.dart';
import '../../data/repositories/booking_repository.dart';
import 'booking_event.dart';
import 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository _bookingRepository;
  final BookingSignalRService _signalRService;
  StreamSubscription<String>? _cancelSub;

  BookingBloc({
    required BookingRepository bookingRepository,
    required BookingSignalRService signalRService,
  })  : _bookingRepository = bookingRepository,
        _signalRService = signalRService,
        super(const BookingInitial()) {
    on<BookingAccepted>(_onAccepted);
    on<BookingRejected>(_onRejected);
    on<BookingReachedPickup>(_onReachedPickup);
    on<BookingReachedDestination>(_onReachedDestination);
    on<BookingCompleted>(_onCompleted);
    on<BookingCancelledExternally>(_onCancelledExternally);
  }

  Future<void> _onAccepted(
    BookingAccepted event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      final otp = await _bookingRepository.confirmBooking(BookingConfirmRequest(
        bookingNo: event.bookingNo,
        driverID: event.driverID,
        vehicleNo: event.vehicleNo,
      ));
      await _connectSignalR(event.bookingNo);
      emit(BookingActionSuccess(message: 'Booking confirmed', otp: otp));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }

  Future<void> _connectSignalR(String bookingNo) async {
    try {
      await _signalRService.connect();
      await _signalRService.watchBooking(bookingNo);
      _cancelSub?.cancel();
      _cancelSub = _signalRService.onBookingCancelled.listen((cancelledNo) {
        add(BookingCancelledExternally(bookingNo: cancelledNo));
      });
    } catch (_) {}
  }

  Future<void> _onCancelledExternally(
    BookingCancelledExternally event,
    Emitter<BookingState> emit,
  ) async {
    await _signalRService.stopWatching();
    emit(BookingCancelledByCustomer(bookingNo: event.bookingNo));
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
      await _signalRService.disconnect();
      _cancelSub?.cancel();
      _cancelSub = null;
      emit(const BookingActionSuccess(message: 'Booking completed'));
    } catch (e) {
      emit(BookingActionFailure(message: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _cancelSub?.cancel();
    _signalRService.dispose();
    return super.close();
  }
}
