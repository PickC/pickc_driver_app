import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapConstants {
  MapConstants._();

  static const String googleMapsApiKey = 'AIzaSyAcv7D6zbckc22vXM8fK1zmzZ2gObE5RWE';

  // Default center: Mumbai
  static const LatLng defaultCenter = LatLng(19.0760, 72.8777);
  static const double defaultZoom = 15.0;
  static const double driverZoom = 16.5;
  static const double routeZoom = 13.0;
}
