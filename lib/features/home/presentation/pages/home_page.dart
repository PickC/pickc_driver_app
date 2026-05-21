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
import '../../../../core/services/storage_service.dart';
import '../../../../core/utils/app_router.dart';
import '../../../../core/utils/map_service.dart';
import '../../../../core/widgets/duty_status_pill.dart';
import '../../../../core/widgets/pickc_bottom_sheet.dart';
import '../../../../core/widgets/pickc_button.dart';
import '../../../booking/data/models/booking.dart';
import '../../../driver/data/models/driver_profile.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Completer<GoogleMapController> _mapControllerCompleter = Completer();
  GoogleMapController? _mapController;

  int _selectedTab = 0;
  LatLng _driverPosition = MapConstants.defaultCenter;
  bool _locationLoaded = false;
  BitmapDescriptor? _truckIcon;

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  StreamSubscription<Position>? _locationSub;
  Timer? _bookingPollTimer;

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeStarted());
    _initLocation();
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _bookingPollTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  // ── Location ────────────────────────────────────────────────────────────────

  Future<void> _initLocation() async {
    try {
      final position = await MapService.getCurrentPosition();
      if (position != null && mounted) {
        final latLng = LatLng(position.latitude, position.longitude);
        final state = context.read<HomeBloc>().state;
        final vehicleType = state is HomeLoaded ? state.profile.vehicleType : null;
        _truckIcon = await MapService.truckMarkerIcon(vehicleType: vehicleType);
        if (!mounted) return;
        setState(() {
          _driverPosition = latLng;
          _locationLoaded = true;
          _markers.add(MapService.driverMarker(latLng, icon: _truckIcon));
        });
        _animateCameraToDriver();
        _startLocationTracking();
        _startBookingPolling(latLng);
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString();
      if (msg == 'deniedForever') {
        _showLocationSettingsDialog();
      } else {
        final display = (e is TimeoutException)
            ? 'Could not get GPS location. Tap RETRY when outdoors.'
            : msg;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(display),
            action: SnackBarAction(
              label: 'RETRY',
              onPressed: _initLocation,
            ),
            duration: const Duration(seconds: 8),
          ),
        );
      }
    }
  }

  void _showLocationSettingsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        title: const Text(
          'Location Permission Required',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
        ),
        content: const Text(
          'Location permission has been permanently denied. Please enable it from app settings.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Geolocator.openAppSettings();
            },
            child: const Text('OPEN SETTINGS',
                style: TextStyle(color: AppColors.accentYellow)),
          ),
        ],
      ),
    );
  }

  void _startLocationTracking() {
    _locationSub = MapService.positionStream().listen((position) {
      if (!mounted) return;
      final latLng = LatLng(position.latitude, position.longitude);
      setState(() {
        _driverPosition = latLng;
        _markers.removeWhere((m) => m.markerId.value == 'driver');
        _markers.add(MapService.driverMarker(latLng, icon: _truckIcon));
      });
      context.read<HomeBloc>().add(HomeLocationUpdated(
            latitude: position.latitude,
            longitude: position.longitude,
          ));
    });
  }

  /// Poll for nearby bookings every 30 seconds
  void _startBookingPolling(LatLng initial) {
    context.read<HomeBloc>().add(HomePollNearbyBookings(
          latitude: initial.latitude,
          longitude: initial.longitude,
        ));
    _bookingPollTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      context.read<HomeBloc>().add(HomePollNearbyBookings(
            latitude: _driverPosition.latitude,
            longitude: _driverPosition.longitude,
          ));
    });
  }

  Future<void> _animateCameraToDriver() async {
    final controller = await _mapControllerCompleter.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _driverPosition, zoom: MapConstants.driverZoom),
      ),
    );
  }

  // ── Duty toggle ─────────────────────────────────────────────────────────────

  Future<void> _goOffDuty() async {
    final confirmed = await showPickCConfirmDialog(
      context: context,
      title: AppStrings.goOffDuty.tr,
      message: AppStrings.goOffDutyConfirmMessage.tr,
      confirmLabel: AppStrings.goOffline.tr,
    );
    if (confirmed == true && mounted) {
      context.read<HomeBloc>().add(const HomeToggleDutyStatus(isOnDuty: false));
    }
  }

  Future<void> _goOnDuty() async {
    if (mounted) {
      context.read<HomeBloc>().add(const HomeToggleDutyStatus(isOnDuty: true));
    }
  }

  // ── Incoming booking sheet ──────────────────────────────────────────────────

  void _showIncomingBooking(Booking booking) {
    showPickCBottomSheet(
      context: context,
      child: _IncomingBookingSheet(
        booking: booking,
        driverVehicleNo: context.read<StorageService>().getUserId().toString(),
        onAccept: () {
          Navigator.of(context).pop();
          context.push(AppRoutes.bookingDetail, extra: {'booking': booking});
        },
        onReject: () => Navigator.of(context).pop(),
      ),
    );
  }


  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return BlocListener<HomeBloc, HomeState>(
      listener: (context, state) {
        if (state is HomeLoaded && state.nearbyBookings.isNotEmpty) {
          // Show sheet for first unconfirmed booking
          final unconfirmed =
              state.nearbyBookings.where((b) => !b.isConfirm).toList();
          if (unconfirmed.isNotEmpty) {
            _showIncomingBooking(unconfirmed.first);
          }
        }
      },
      child: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final isOnDuty = state is HomeLoaded ? state.isOnDuty : true;
          final driverName = state is HomeLoaded
              ? state.profile.driverName
              : AppStrings.appName.tr;
          final vehicleInfo = state is HomeLoaded
              ? _vehicleSubtitle(state.profile)
              : null;

          return Scaffold(
            backgroundColor: AppColors.bgPrimary,
            appBar: _buildAppBar(driverName, isOnDuty, vehicleInfo),
            body: Stack(
              children: [
                _buildMap(),
                // Error banner
                if (state is HomeError)
                  Positioned(
                    top: 8,
                    left: 16,
                    right: 16,
                    child: _ErrorBanner(message: state.message),
                  ),
                // Loading indicator
                if (state is HomeLoading)
                  const Positioned(
                    top: 8,
                    right: 16,
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: AppColors.accentYellow,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                // Centre FAB
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: _buildCentreFab(),
                ),
                // Off-duty overlay
                if (!isOnDuty) _buildOffDutyOverlay(),
              ],
            ),
            bottomNavigationBar: _buildBottomNav(),
          );
        },
      ),
    );
  }

  String? _vehicleSubtitle(DriverProfile profile) {
    final parts = <String>[];
    if (profile.vehicleNo.isNotEmpty) parts.add(profile.vehicleNo);
    final group = profile.vehicleGroupName;
    final type = profile.vehicleTypeName;
    if (group != null || type != null) {
      final detail = [
        if (group != null && group.isNotEmpty) group,
        if (type != null && type.isNotEmpty) type,
      ].join(' - ');
      if (detail.isNotEmpty) parts.add(detail);
    }
    return parts.isEmpty ? null : parts.join(' | ');
  }

  PreferredSizeWidget _buildAppBar(
      String driverName, bool isOnDuty, String? vehicleInfo) {
    return AppBar(
      backgroundColor: AppColors.bgPrimary,
      elevation: 0,
      toolbarHeight: vehicleInfo != null ? 64 : kToolbarHeight,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppColors.textPrimary),
        onPressed: () => context.push(AppRoutes.more),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.appName.tr,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.accentYellow,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            driverName,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          if (vehicleInfo != null)
            Text(
              vehicleInfo,
              style: TextStyle(
                fontSize: 10,
                color: AppColors.accentYellow.withValues(alpha: 0.65),
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: DutyStatusPill(
            isOnDuty: isOnDuty,
            onTap: isOnDuty ? _goOffDuty : _goOnDuty,
          ),
        ),
      ],
    );
  }

  Widget _buildMap() {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _driverPosition,
        zoom: MapConstants.defaultZoom,
      ),
      onMapCreated: (controller) {
        _mapController = controller;
        if (!_mapControllerCompleter.isCompleted) {
          _mapControllerCompleter.complete(controller);
        }
        if (_locationLoaded) _animateCameraToDriver();
      },
      markers: _markers,
      polylines: _polylines,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      compassEnabled: false,
      mapToolbarEnabled: false,
      buildingsEnabled: true,
      trafficEnabled: false,
    );
  }

  Widget _buildCentreFab() {
    return FloatingActionButton.small(
      backgroundColor: AppColors.bgCard,
      onPressed: _animateCameraToDriver,
      child: const Icon(
        Icons.my_location,
        color: AppColors.accentYellow,
        size: 20,
      ),
    );
  }

  Widget _buildOffDutyOverlay() {
    return Container(
      color: AppColors.bgOverlay,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider, width: 0.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.power_settings_new,
                color: AppColors.dutyOff,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.youAreOffDuty.tr,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.offDutyMessage.tr,
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              PickCButton(label: AppStrings.goOnline.tr, onPressed: _goOnDuty),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBar _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _selectedTab,
      onTap: (i) {
        setState(() => _selectedTab = i);
        if (i == 1) context.push(AppRoutes.accounts);
        if (i == 2) context.push(AppRoutes.profile);
      },
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home),
          label: AppStrings.home.tr,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.receipt_long_outlined),
          activeIcon: const Icon(Icons.receipt_long),
          label: AppStrings.trips.tr,
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline),
          activeIcon: const Icon(Icons.person),
          label: AppStrings.profile.tr,
        ),
      ],
    );
  }
}

// ── Incoming booking bottom sheet ───────────────────────────────────────────

class _IncomingBookingSheet extends StatefulWidget {
  const _IncomingBookingSheet({
    required this.booking,
    required this.driverVehicleNo,
    required this.onAccept,
    required this.onReject,
  });

  final Booking booking;
  final String driverVehicleNo;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  State<_IncomingBookingSheet> createState() => _IncomingBookingSheetState();
}

class _IncomingBookingSheetState extends State<_IncomingBookingSheet> {
  late int _secondsLeft;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _secondsLeft = 30;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        if (mounted) widget.onReject(); // auto-reject on timeout
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Vehicle group lookup (1000=Mini, 1001=Small, 1002=Medium, 1003=Large)
  String _vehicleGroupLabel(String raw) {
    switch (raw) {
      case '1000':
        return 'Mini';
      case '1001':
        return 'Small';
      case '1002':
        return 'Medium';
      case '1003':
        return 'Large';
      default:
        return raw;
    }
  }

  // Vehicle type lookup (1300=Open, 1301=Closed)
  String _vehicleTypeLabel(String raw) {
    switch (raw) {
      case '1300':
        return 'Open';
      case '1301':
        return 'Closed';
      default:
        return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return PickCBottomSheetContent(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              const Icon(Icons.notifications_active,
                  color: AppColors.accentYellow, size: 22),
              const SizedBox(width: 8),
              const Text(
                'New Booking!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              // Countdown pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _secondsLeft <= 10
                      ? AppColors.accentRed.withValues(alpha: 0.15)
                      : AppColors.bgSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _secondsLeft <= 10
                        ? AppColors.accentRed
                        : AppColors.divider,
                  ),
                ),
                child: Text(
                  '00:${_secondsLeft.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _secondsLeft <= 10
                        ? AppColors.accentRed
                        : AppColors.accentYellow,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 16),

          // From
          _LocationRow(
            icon: Icons.radio_button_checked,
            iconColor: AppColors.accentGreen,
            label: 'FROM',
            address: b.locationFrom,
          ),
          const SizedBox(height: 4),
          const Padding(
            padding: EdgeInsets.only(left: 10),
            child: SizedBox(
              height: 20,
              child: VerticalDivider(
                  color: AppColors.divider, width: 1, thickness: 1),
            ),
          ),
          const SizedBox(height: 4),
          // To
          _LocationRow(
            icon: Icons.location_on,
            iconColor: AppColors.accentRed,
            label: 'TO',
            address: b.locationTo,
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.divider, height: 1),
          const SizedBox(height: 12),

          // Vehicle card type row (like Uber's car type)
          Row(
            children: [
              if (b.vehicleGroup != null) ...[
                _DetailChip(
                  icon: Icons.local_shipping_outlined,
                  label: _vehicleGroupLabel(b.vehicleGroup!),
                ),
                const SizedBox(width: 8),
              ],
              if (b.vehicleType != null)
                _DetailChip(
                  icon: Icons.category_outlined,
                  label: _vehicleTypeLabel(b.vehicleType!),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Cargo details row
          Row(
            children: [
              if (b.cargoDescription != null)
                _DetailChip(
                    icon: Icons.inventory_2_outlined,
                    label: b.cargoDescription!),
              if (b.payLoad != null) ...[
                const SizedBox(width: 8),
                _DetailChip(
                    icon: Icons.scale_outlined, label: b.payLoad!),
              ],
            ],
          ),
          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: PickCButton(
                  label: 'REJECT',
                  variant: PickCButtonVariant.secondary,
                  onPressed: widget.onReject,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PickCButton(
                  label: 'ACCEPT',
                  onPressed: widget.onAccept,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _LocationRow extends StatelessWidget {
  const _LocationRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.address,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.accentRed.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
