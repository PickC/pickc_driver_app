import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../booking/data/repositories/booking_repository.dart';
import '../../../driver/data/repositories/driver_repository.dart';
import '../../../../core/services/storage_service.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final DriverRepository _driverRepository;
  final BookingRepository _bookingRepository;
  final StorageService _storageService;

  HomeBloc({
    required DriverRepository driverRepository,
    required BookingRepository bookingRepository,
    required StorageService storageService,
  })  : _driverRepository = driverRepository,
        _bookingRepository = bookingRepository,
        _storageService = storageService,
        super(const HomeInitial()) {
    on<HomeStarted>(_onStarted);
    on<HomeLocationUpdated>(_onLocationUpdated);
    on<HomePollNearbyBookings>(_onPollNearbyBookings);
    on<HomeToggleDutyStatus>(_onToggleDutyStatus);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    try {
      final userId = await _storageService.getUserId() ?? '';
      final profile = await _driverRepository.getProfile(userId);
      // Login side-effect sets IsOnDuty=true, so driver is on duty after login
      emit(HomeLoaded(
        profile: profile,
        isOnDuty: true,
        nearbyBookings: const [],
      ));
    } catch (e) {
      emit(HomeError(message: e.toString()));
    }
  }

  Future<void> _onLocationUpdated(
    HomeLocationUpdated event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is HomeLoaded) {
      emit(current.copyWith(
        currentLat: event.latitude,
        currentLng: event.longitude,
      ));
    }
  }

  Future<void> _onPollNearbyBookings(
    HomePollNearbyBookings event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is! HomeLoaded) return;
    try {
      final bookings = await _bookingRepository.getNearbyBookings(
        lat: event.latitude,
        lng: event.longitude,
      );
      emit(current.copyWith(nearbyBookings: bookings));
    } catch (_) {
      // Non-fatal — keep existing state
    }
  }

  Future<void> _onToggleDutyStatus(
    HomeToggleDutyStatus event,
    Emitter<HomeState> emit,
  ) async {
    final current = state;
    if (current is! HomeLoaded) return;
    try {
      await _driverRepository.updateDutyStatus(event.isOnDuty);
      emit(current.copyWith(isOnDuty: event.isOnDuty));
    } catch (e) {
      emit(HomeError(message: e.toString()));
      // Restore previous state after showing error
      emit(current);
    }
  }
}
