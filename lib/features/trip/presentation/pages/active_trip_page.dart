import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/bloc/language/language_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/map_constants.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/services/booking_signalr_service.dart';
import '../../../../core/utils/app_router.dart';
import '../../../../core/utils/map_service.dart';
import '../../../../core/widgets/pickc_app_bar.dart';
import '../../../../core/widgets/pickc_card.dart';
import '../../../booking/data/models/booking.dart';
import '../../../booking/presentation/bloc/booking_bloc.dart';
import '../../../booking/presentation/bloc/booking_state.dart';
import '../../data/models/trip.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_state.dart';

// Local UI phase — distinct from BLoC's TripState
enum TripPhase { headingToPickup, atPickup, tripStarted, atDestination }

// Stub coords used when no booking is provided
const _pickupLatLng = LatLng(19.0178, 72.8478); // Mahalaxmi, Mumbai
const _dropLatLng = LatLng(19.1197, 72.8468);   // Andheri West, Mumbai

class ActiveTripPage extends StatefulWidget {
  const ActiveTripPage({super.key, this.booking, this.otp});

  /// Booking passed from BookingDetailPage after acceptance.
  final Booking? booking;

  /// OTP received from the confirm response — shown to driver at pickup.
  final String? otp;

  @override
  State<ActiveTripPage> createState() => _ActiveTripPageState();
}

class _ActiveTripPageState extends State<ActiveTripPage> {
  final Completer<GoogleMapController> _controllerCompleter = Completer();
  GoogleMapController? _mapController;

  TripPhase _tripPhase = TripPhase.headingToPickup;
  LatLng _driverPosition = MapConstants.defaultCenter;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  StreamSubscription<Position>? _locationSub;
  bool _routeLoaded = false;

  // Trip tracking
  DateTime? _tripStartTime;
  double _distanceTravelledKm = 0.0;
  Position? _lastPosition;
  String? _tripId; // populated from TripActive state after TripStarted

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final position = await MapService.getCurrentPosition();
    if (position != null && mounted) {
      _driverPosition = LatLng(position.latitude, position.longitude);
      _lastPosition = position;
    }
    _buildMarkers();
    await _loadRoute();
    _startTracking();
  }

  void _buildMarkers() {
    if (!mounted) return;
    final booking = widget.booking;
    final pickup = booking?.latitude != null && booking?.longitude != null
        ? LatLng(booking!.latitude!, booking.longitude!)
        : _pickupLatLng;
    final drop = booking?.toLatitude != null && booking?.toLongitude != null
        ? LatLng(booking!.toLatitude!, booking.toLongitude!)
        : _dropLatLng;

    setState(() {
      _markers
        ..clear()
        ..add(MapService.driverMarker(_driverPosition))
        ..add(MapService.pickupMarker(pickup,
            label: booking?.locationFrom ?? 'Pickup'))
        ..add(MapService.dropMarker(drop,
            label: booking?.locationTo ?? 'Destination'));
    });
  }

  LatLng get _pickupCoords {
    final b = widget.booking;
    return b?.latitude != null && b?.longitude != null
        ? LatLng(b!.latitude!, b.longitude!)
        : _pickupLatLng;
  }

  LatLng get _dropCoords {
    final b = widget.booking;
    return b?.toLatitude != null && b?.toLongitude != null
        ? LatLng(b!.toLatitude!, b.toLongitude!)
        : _dropLatLng;
  }

  Future<void> _loadRoute() async {
    final destination = _tripPhase.index < TripPhase.tripStarted.index
        ? _pickupCoords
        : _dropCoords;

    final routePoints = await MapService.getRoute(
      origin: _driverPosition,
      destination: destination,
    );

    if (!mounted) return;
    setState(() {
      _polylines.clear();
      if (_tripPhase.index < TripPhase.tripStarted.index) {
        _polylines.add(MapService.toPickupPolyline(routePoints));
      } else {
        _polylines.add(MapService.tripPolyline(routePoints));
      }
      _routeLoaded = true;
    });

    final controller = await _controllerCompleter.future;
    await MapService.fitBounds(controller, [_driverPosition, destination]);
  }

  void _startTracking() {
    _locationSub = MapService.positionStream().listen((pos) {
      if (!mounted) return;
      final latLng = LatLng(pos.latitude, pos.longitude);

      // Accumulate distance only while trip is in progress
      if (_tripPhase == TripPhase.tripStarted && _lastPosition != null) {
        _distanceTravelledKm += Geolocator.distanceBetween(
              _lastPosition!.latitude,
              _lastPosition!.longitude,
              pos.latitude,
              pos.longitude,
            ) /
            1000.0;
      }
      _lastPosition = pos;

      // Push live location to customers via SignalR (only during active transit)
      if (_tripPhase == TripPhase.tripStarted) {
        context.read<TripBloc>().add(TripLocationTick(
              latitude: pos.latitude,
              longitude: pos.longitude,
              speedKmh: pos.speed >= 0 ? pos.speed * 3.6 : null,
            ));
      }

      setState(() {
        _driverPosition = latLng;
        _markers.removeWhere((m) => m.markerId.value == 'driver');
        _markers.add(MapService.driverMarker(latLng));
      });
    });
  }

  // ── Action button handlers ────────────────────────────────────────────────

  void _onActionTap() {
    switch (_tripPhase) {
      case TripPhase.headingToPickup:
        setState(() => _tripPhase = TripPhase.atPickup);
        _loadRoute();

      case TripPhase.atPickup:
        _dispatchStartTrip();

      case TripPhase.tripStarted:
        setState(() => _tripPhase = TripPhase.atDestination);
        _loadRoute();

      case TripPhase.atDestination:
        _dispatchEndTrip();
    }
  }

  Future<void> _dispatchStartTrip() async {
    final booking = widget.booking;
    _tripStartTime = DateTime.now();

    if (booking == null) {
      // Stub mode — no real booking, just advance phase
      setState(() => _tripPhase = TripPhase.tripStarted);
      _loadRoute();
      return;
    }

    final storage = context.read<StorageService>();
    final savedUserId = await storage.getUserId();
    final driverId = (savedUserId != null && savedUserId.isNotEmpty)
        ? savedUserId
        : (booking.driverID ?? '');

    final request = StartTripRequest(
      customerMobile: booking.customerMobile ?? '',
      driverID: driverId,
      vehicleNo: (booking.vehicleNo != null && booking.vehicleNo!.isNotEmpty)
          ? booking.vehicleNo!
          : 'KA01AB1234',
      vehicleType: int.tryParse(booking.vehicleType ?? '1') ?? 1,
      vehicleGroup: int.tryParse(booking.vehicleGroup ?? '10') ?? 10,
      locationFrom: booking.locationFrom.isNotEmpty ? booking.locationFrom : 'Pickup',
      locationTo: booking.locationTo.isNotEmpty ? booking.locationTo : 'Destination',
      distance: 0.0,
      waitingMinutes: 0,
      totalWeight: (booking.payLoad != null && booking.payLoad!.isNotEmpty) ? booking.payLoad! : '0',
      cargoDescription: booking.cargoDescription ?? '',
      latitude: _driverPosition.latitude,
      longitude: _driverPosition.longitude,
      bookingNo: booking.bookingNo,
    );

    context.read<TripBloc>().add(TripStarted(request: request));
    setState(() => _tripPhase = TripPhase.tripStarted);
    _loadRoute();
  }

  void _dispatchEndTrip() {
    final tripId = _tripId;
    final minutes = _tripStartTime != null
        ? DateTime.now().difference(_tripStartTime!).inMinutes
        : 0;

    if (tripId == null || tripId.isEmpty) {
      // No server tripId yet — navigate directly (stub / offline mode)
      _navigateToConfirmPayment();
      return;
    }

    context.read<TripBloc>().add(TripEnded(
          request: EndTripRequest(
            tripID: tripId,
            tripEndLat: _driverPosition.latitude,
            tripEndLong: _driverPosition.longitude,
            distanceTravelled: _distanceTravelledKm,
            tripMinutes: minutes,
          ),
        ));
  }

  void _navigateToConfirmPayment() {
    final booking = widget.booking;
    context.push(
      AppRoutes.confirmPayment,
      extra: {
        'tripId': _tripId ?? '',
        'bookingNo': booking?.bookingNo ?? '',
        'locationFrom': booking?.locationFrom ?? '',
        'locationTo': booking?.locationTo ?? '',
      },
    );
  }

  void _showCancellationDialog(String bookingNo) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text(
          'Booking Cancelled',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Booking #$bookingNo was cancelled by the customer.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go(AppRoutes.home);
            },
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.accentYellow),
            ),
          ),
        ],
      ),
    );
  }

  // ── Labels ────────────────────────────────────────────────────────────────

  String get _buttonLabel {
    switch (_tripPhase) {
      case TripPhase.headingToPickup: return AppStrings.reachedPickup.tr;
      case TripPhase.atPickup:        return AppStrings.startTrip.tr;
      case TripPhase.tripStarted:     return AppStrings.reachedDestination.tr;
      case TripPhase.atDestination:   return AppStrings.endTrip.tr;
    }
  }

  Color get _buttonColor {
    switch (_tripPhase) {
      case TripPhase.headingToPickup: return AppColors.accentYellow;
      case TripPhase.atPickup:        return AppColors.accentGreen;
      case TripPhase.tripStarted:     return AppColors.accentYellow;
      case TripPhase.atDestination:   return AppColors.accentRed;
    }
  }

  Color get _buttonTextColor {
    switch (_tripPhase) {
      case TripPhase.headingToPickup: return AppColors.textOnYellow;
      case TripPhase.atPickup:        return AppColors.textPrimary;
      case TripPhase.tripStarted:     return AppColors.textOnYellow;
      case TripPhase.atDestination:   return AppColors.textPrimary;
    }
  }

  String get _appBarTitle {
    switch (_tripPhase) {
      case TripPhase.headingToPickup: return AppStrings.headingToPickup;
      case TripPhase.atPickup:        return AppStrings.atPickupLocation;
      case TripPhase.tripStarted:     return AppStrings.tripInProgress;
      case TripPhase.atDestination:   return AppStrings.atDestinationTitle;
    }
  }

  String get _destinationLabel {
    if (_tripPhase.index < TripPhase.tripStarted.index) {
      return widget.booking?.locationFrom ?? 'Warehouse A, Mahalaxmi';
    }
    return widget.booking?.locationTo ?? 'City Mall, Andheri West';
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<TripBloc, TripState>(
          listener: (context, state) {
            if (state is TripActive) {
              _tripId = state.trip.tripID;
            } else if (state is TripNone) {
              // Disconnect booking SignalR when trip ends
              context.read<BookingSignalRService>().disconnect();
              _navigateToConfirmPayment();
            } else if (state is TripError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ));
            }
          },
        ),
        BlocListener<BookingBloc, BookingState>(
          listener: (context, state) {
            if (state is BookingCancelledByCustomer) {
              _showCancellationDialog(state.bookingNo);
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: PickCAppBar(title: _appBarTitle),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _driverPosition,
                      zoom: MapConstants.defaultZoom,
                    ),
                    style: '''[
                      {"elementType":"geometry","stylers":[{"color":"#212121"}]},
                      {"elementType":"labels.text.fill","stylers":[{"color":"#757575"}]},
                      {"elementType":"labels.text.stroke","stylers":[{"color":"#212121"}]},
                      {"featureType":"road","elementType":"geometry","stylers":[{"color":"#373737"}]},
                      {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#3c3c3c"}]},
                      {"featureType":"water","elementType":"geometry","stylers":[{"color":"#000000"}]},
                      {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#2c2c2c"}]}
                    ]''',
                    onMapCreated: (controller) {
                      _mapController = controller;
                      if (!_controllerCompleter.isCompleted) {
                        _controllerCompleter.complete(controller);
                      }
                    },
                    markers: _markers,
                    polylines: _polylines,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    compassEnabled: false,
                    mapToolbarEnabled: false,
                  ),
                  // Phase chip
                  Positioned(
                    top: 12,
                    left: 0,
                    right: 0,
                    child: Center(child: _TripPhaseChip(phase: _tripPhase)),
                  ),
                  // Re-centre FAB
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: FloatingActionButton.small(
                      backgroundColor: AppColors.bgCard,
                      onPressed: _loadRoute,
                      child: const Icon(Icons.my_location,
                          color: AppColors.accentYellow, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom panel
            Container(
              color: AppColors.bgCard,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // OTP card — shown while heading to or at pickup
                  if (widget.otp != null &&
                      _tripPhase.index <= TripPhase.atPickup.index) ...[
                    PickCCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'OTP',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            widget.otp!,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.accentYellow,
                              letterSpacing: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  PickCCard(
                    margin: EdgeInsets.zero,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          _tripPhase.index < TripPhase.tripStarted.index
                              ? Icons.radio_button_checked
                              : Icons.location_on,
                          color: _tripPhase.index < TripPhase.tripStarted.index
                              ? AppColors.accentGreen
                              : AppColors.accentRed,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _destinationLabel,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (!_routeLoaded)
                                const Text(
                                  'Loading route...',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _onActionTap,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _buttonColor,
                        foregroundColor: _buttonTextColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      child: Text(
                        _buttonLabel,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripPhaseChip extends StatelessWidget {
  const _TripPhaseChip({required this.phase});
  final TripPhase phase;

  String get label {
    switch (phase) {
      case TripPhase.headingToPickup: return '● ${AppStrings.enRouteToPickup.tr}';
      case TripPhase.atPickup:        return '● ${AppStrings.atPickupChip.tr}';
      case TripPhase.tripStarted:     return '● ${AppStrings.tripStartedChip.tr}';
      case TripPhase.atDestination:   return '● ${AppStrings.atDestinationChip.tr}';
    }
  }

  Color get color {
    switch (phase) {
      case TripPhase.headingToPickup: return AppColors.accentYellow;
      case TripPhase.atPickup:        return AppColors.accentGreen;
      case TripPhase.tripStarted:     return AppColors.accentYellow;
      case TripPhase.atDestination:   return AppColors.accentRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 4)],
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
