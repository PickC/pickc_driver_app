import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/booking.dart';

class BookingRepository {
  final ApiClient _apiClient;

  BookingRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Get single booking by booking number
  Future<Booking?> getBookingByNo(String bookingNo) async {
    try {
      final response =
          await _apiClient.dio.get('booking/bookings/$bookingNo');
      return Booking.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw _message(e, 'Failed to load booking');
    }
  }

  /// Nearby unconfirmed bookings (range in km)
  Future<List<Booking>> getNearbyBookings({
    required double lat,
    required double lng,
    int range = 10,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        'booking/bookings/nearby',
        queryParameters: {'lat': lat, 'lng': lng, 'range': range},
      );
      final list = response.data as List<dynamic>;
      return list
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _message(e, 'Failed to load nearby bookings');
    }
  }

  /// Bookings assigned to this driver
  Future<List<Booking>> getDriverBookings(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('booking/bookings/driver/$driverId');
      final list = response.data as List<dynamic>;
      return list
          .map((e) => Booking.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _message(e, 'Failed to load bookings');
    }
  }

  /// Accept / confirm a booking. Returns the OTP from the response body.
  Future<String?> confirmBooking(BookingConfirmRequest request) async {
    try {
      final response = await _apiClient.dio.put(
        'booking/bookings/confirm',
        data: request.toJson(),
      );
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data['otp'] as String?;
      }
      return null;
    } on DioException catch (e) {
      throw _message(e, 'Could not confirm booking');
    }
  }

  /// Reject / cancel a booking
  Future<void> cancelBooking(BookingCancelRequest request) async {
    try {
      await _apiClient.dio.put(
        'booking/bookings/cancel-by-driver',
        data: request.toJson(),
      );
    } on DioException catch (e) {
      throw _message(e, 'Could not cancel booking');
    }
  }

  Future<void> markReachedPickup(String bookingNo) async {
    try {
      await _apiClient.dio.put('booking/bookings/$bookingNo/reach-pickup');
    } on DioException catch (e) {
      throw _message(e, 'Failed to mark reached pickup');
    }
  }

  Future<void> markReachedDestination(String bookingNo) async {
    try {
      await _apiClient.dio
          .put('booking/bookings/$bookingNo/reach-destination');
    } on DioException catch (e) {
      throw _message(e, 'Failed to mark reached destination');
    }
  }

  Future<void> completeBooking(String bookingNo) async {
    try {
      await _apiClient.dio.put('booking/bookings/$bookingNo/complete');
    } on DioException catch (e) {
      throw _message(e, 'Failed to complete booking');
    }
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'] as String;
    }
    return fallback;
  }
}
