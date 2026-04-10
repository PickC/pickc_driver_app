import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/signalr_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../data/models/trip.dart';
import '../../data/repositories/trip_repository.dart';
import 'trip_event.dart';
import 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  final TripRepository _tripRepository;
  final SignalRService _signalR;
  final StorageService _storageService;

  // Tracks current active trip ID for GPS broadcasting
  String? _activeTripId;
  String? _activeVehicleNo;

  // Throttle REST audit trail to every 30s
  DateTime? _lastRestReport;
  static const _restInterval = Duration(seconds: 30);

  // Track last position for bearing calculation
  double? _lastLat;
  double? _lastLng;

  TripBloc({
    required TripRepository tripRepository,
    required SignalRService signalR,
    required StorageService storageService,
  })  : _tripRepository = tripRepository,
        _signalR = signalR,
        _storageService = storageService,
        super(const TripInitial()) {
    on<TripCheckCurrent>(_onCheckCurrent);
    on<TripStarted>(_onStarted);
    on<TripLocationTick>(_onLocationTick);
    on<TripDistanceUpdated>(_onDistanceUpdated);
    on<TripEnded>(_onEnded);
    on<TripGpsReported>(_onGpsReported);
  }

  // ── Check current trip on app resume ─────────────────────────────────────

  Future<void> _onCheckCurrent(
    TripCheckCurrent event,
    Emitter<TripState> emit,
  ) async {
    emit(const TripLoading());
    try {
      final trip = await _tripRepository.getCurrentTrip(event.driverId);
      if (trip != null) {
        _activeTripId = trip.tripID;
        _activeVehicleNo = trip.vehicleNo;
        // Reconnect SignalR if there's an active trip (app resumed mid-trip)
        await _signalR.connect();
        emit(TripActive(trip: trip));
      } else {
        emit(const TripNone());
      }
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  // ── Start trip ────────────────────────────────────────────────────────────

  Future<void> _onStarted(TripStarted event, Emitter<TripState> emit) async {
    emit(const TripLoading());
    try {
      await _tripRepository.startTrip(event.request);

      // Re-fetch to get server-assigned tripID
      final trip = await _tripRepository.getCurrentTrip(event.request.driverID);
      if (trip != null) {
        _activeTripId = trip.tripID;
        _activeVehicleNo = trip.vehicleNo;

        // Connect SignalR — customers can now start watching
        await _signalR.connect();

        emit(TripActive(trip: trip));
      } else {
        emit(const TripActionSuccess(message: 'Trip started'));
      }
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  // ── GPS tick — core of live tracking ─────────────────────────────────────

  Future<void> _onLocationTick(
    TripLocationTick event,
    Emitter<TripState> emit,
  ) async {
    final tripId = _activeTripId;
    if (tripId == null) return;

    // Calculate bearing from previous position if not supplied
    double? bearing = event.bearing;
    if (bearing == null && _lastLat != null && _lastLng != null) {
      bearing = calculateBearing(
        fromLat: _lastLat!,
        fromLng: _lastLng!,
        toLat: event.latitude,
        toLng: event.longitude,
      );
    }

    // ── 1. SignalR push (every tick ~3s) — real-time customer map ──────────
    await _signalR.sendLocation(
      tripId: tripId,
      latitude: event.latitude,
      longitude: event.longitude,
      bearing: bearing,
      speedKmh: event.speedKmh,
    );

    // ── 2. REST audit trail (every 30s) — DB record ────────────────────────
    final now = DateTime.now();
    final shouldRestReport = _lastRestReport == null ||
        now.difference(_lastRestReport!) >= _restInterval;

    if (shouldRestReport && _activeVehicleNo != null) {
      _lastRestReport = now;
      final driverId = await _storageService.getUserId() ?? '';
      await _tripRepository.reportGpsLocation(TripMonitorRequest(
        driverID: driverId,
        tripID: tripId,
        vehicleNo: _activeVehicleNo!,
        latitude: event.latitude,
        longitude: event.longitude,
        tripType: 1, // in transit
      ));
    }

    // Save for next bearing calculation
    _lastLat = event.latitude;
    _lastLng = event.longitude;
  }

  // ── Distance update (silent, background) ─────────────────────────────────

  Future<void> _onDistanceUpdated(
    TripDistanceUpdated event,
    Emitter<TripState> emit,
  ) async {
    await _tripRepository.updateDistance(event.tripId, event.distanceTravelled);
  }

  // ── End trip ──────────────────────────────────────────────────────────────

  Future<void> _onEnded(TripEnded event, Emitter<TripState> emit) async {
    emit(const TripLoading());
    try {
      await _tripRepository.endTrip(event.request);

      // Notify customers the trip is done, then disconnect
      final tripId = _activeTripId;
      if (tripId != null) {
        await _signalR.notifyTripEnded(tripId);
      }
      await _signalR.disconnect();

      // Clear active trip state
      _activeTripId = null;
      _activeVehicleNo = null;
      _lastRestReport = null;
      _lastLat = null;
      _lastLng = null;

      emit(const TripNone());
    } catch (e) {
      emit(TripError(message: e.toString()));
    }
  }

  // ── Manual GPS report (legacy event — kept for compatibility) ─────────────

  Future<void> _onGpsReported(
    TripGpsReported event,
    Emitter<TripState> emit,
  ) async {
    await _tripRepository.reportGpsLocation(event.request);
  }

  @override
  Future<void> close() async {
    await _signalR.disconnect();
    return super.close();
  }
}
