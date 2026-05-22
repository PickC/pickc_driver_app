import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../constants/map_constants.dart';
import '../constants/app_colors.dart';

class MapService {
  MapService._();

  /// Request location permission and return current position.
  /// Throws a descriptive string if permission denied or service off.
  static Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled. Please enable GPS.';
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permission denied.';
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw 'deniedForever'; // special sentinel — caller opens settings
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on TimeoutException {
      // High-accuracy GPS timed out (weak signal / indoors) — fall back to medium
      return Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
    }
  }

  /// Check permission status without requesting.
  static Future<bool> hasLocationPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// Stream of position updates for live tracking (~3 s cadence on Android).
  static Stream<Position> positionStream() {
    return Geolocator.getPositionStream(
      locationSettings: AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
        intervalDuration: const Duration(seconds: 3),
        // No timeLimit — prevents stream closing when driver is stationary
      ),
    );
  }

  /// Fetch a driving route between two points.
  /// Returns list of LatLng points or empty list on failure.
  static Future<List<LatLng>> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final polylinePoints = PolylinePoints(apiKey: MapConstants.googleMapsApiKey);
      final result = await polylinePoints.getRouteBetweenCoordinates(
        request: PolylineRequest(
          origin: PointLatLng(origin.latitude, origin.longitude),
          destination: PointLatLng(destination.latitude, destination.longitude),
          mode: TravelMode.driving,
        ),
      );
      if (result.points.isNotEmpty) {
        return result.points
            .map((p) => LatLng(p.latitude, p.longitude))
            .toList();
      }
    } catch (_) {}
    // Fallback: straight line
    return [origin, destination];
  }

  /// Returns the correct vehicle marker icon based on vehicleType.
  /// 1300 = Open → open.png, 1301 = Closed → closed.png
  /// Size ~72px — similar to Uber's compact driver icon.
  static Future<BitmapDescriptor> truckMarkerIcon({int? vehicleType}) async {
    final asset = vehicleType == 1301
        ? 'assets/images/closed.png'
        : 'assets/images/open.png'; // default to open
    try {
      return await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(72, 72)),
        asset,
      );
    } catch (_) {
      // Fallback: draw a simple yellow circle marker
      return _drawFallbackMarker();
    }
  }

  static Future<BitmapDescriptor> _drawFallbackMarker({int size = 80}) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final double r = size / 2;
    final paint = Paint()
      ..color = const Color(0xFFFFC107);
    canvas.drawCircle(Offset(r, r), r - 4, paint);
    paint
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(Offset(r, r), r - 4, paint);
    final picture = recorder.endRecording();
    final image = await picture.toImage(size, size);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  /// Build a driver marker. Pass a custom [icon] for the truck pin.
  static Marker driverMarker(LatLng position, {BitmapDescriptor? icon}) {
    return Marker(
      markerId: const MarkerId('driver'),
      position: position,
      icon: icon ??
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
      anchor: const Offset(0.5, 0.5),
      rotation: 0,
      flat: true,
      zIndexInt: 2,
      infoWindow: const InfoWindow(title: 'You'),
    );
  }

  /// Build a pickup marker (green).
  static Marker pickupMarker(LatLng position, {String label = 'Pickup'}) {
    return Marker(
      markerId: const MarkerId('pickup'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      zIndexInt: 1,
      infoWindow: InfoWindow(title: label),
    );
  }

  /// Build a drop marker (red).
  static Marker dropMarker(LatLng position, {String label = 'Drop'}) {
    return Marker(
      markerId: const MarkerId('drop'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      zIndexInt: 1,
      infoWindow: InfoWindow(title: label),
    );
  }

  /// Build a yellow route polyline (active trip).
  static Polyline tripPolyline(List<LatLng> points) {
    return Polyline(
      polylineId: const PolylineId('trip_route'),
      points: points,
      color: AppColors.accentYellow,
      width: 4,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    );
  }

  /// Build a dashed blue polyline (driver → pickup).
  static Polyline toPickupPolyline(List<LatLng> points) {
    return Polyline(
      polylineId: const PolylineId('to_pickup'),
      points: points,
      color: const Color(0xFF4A90D9),
      width: 3,
      patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
    );
  }

  /// Animate camera to fit all given LatLng bounds.
  static Future<void> fitBounds(
    GoogleMapController controller,
    List<LatLng> points, {
    double padding = 80,
  }) async {
    if (points.isEmpty) return;
    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;
    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        padding,
      ),
    );
  }
}
