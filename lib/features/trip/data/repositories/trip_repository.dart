import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/trip.dart';

class TripRepository {
  final ApiClient _apiClient;

  TripRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<Trip?> getCurrentTrip(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('trip/trips/driver/$driverId/current');
      return Trip.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _message(e, 'Failed to load current trip');
    }
  }

  Future<List<Trip>> getAllTrips(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('trip/trips/driver/$driverId');
      final list = response.data as List<dynamic>;
      return list
          .map((e) => Trip.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _message(e, 'Failed to load trips');
    }
  }

  /// Returns the server-generated tripId (required for SignalR connection).
  Future<String> startTrip(StartTripRequest request) async {
    try {
      final response =
          await _apiClient.dio.post('trip/trips', data: request.toJson());
      if (response.data is Map<String, dynamic>) {
        final data = response.data as Map<String, dynamic>;
        return data['tripId'] as String? ?? data['tripID'] as String? ?? '';
      }
      return '';
    } on DioException catch (e) {
      throw _message(e, 'Failed to start trip');
    }
  }

  Future<void> updateDistance(String tripId, double distanceTravelled) async {
    try {
      await _apiClient.dio.patch('trip/trips/distance', data: {
        'tripID': tripId,
        'distanceTravelled': distanceTravelled,
      });
    } on DioException catch (e) {
      throw _message(e, 'Failed to update distance');
    }
  }

  Future<void> endTrip(EndTripRequest request) async {
    try {
      await _apiClient.dio.put('trip/trips/end', data: request.toJson());
    } on DioException catch (e) {
      throw _message(e, 'Failed to end trip');
    }
  }

  Future<void> reportGpsLocation(TripMonitorRequest request) async {
    try {
      await _apiClient.dio.post('trip/monitors', data: request.toJson());
    } on DioException catch (e) {
      // GPS reporting failures are non-critical — log and swallow
      // ignore: avoid_print
      print('[TripRepository] GPS report failed: ${_message(e, '')}');
    }
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] != null) return data['message'] as String;
      if (data['title'] != null) return data['title'] as String;
      if (data['error'] != null) return data['error'] as String;
    }
    if (e.message != null && e.message!.isNotEmpty) {
      return e.message!;
    }
    return fallback;
  }
}
