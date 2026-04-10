import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/driver_profile.dart';

class DriverRepository {
  final ApiClient _apiClient;

  DriverRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<DriverProfile> getProfile(String driverId) async {
    try {
      final response =
          await _apiClient.dio.get('master/drivers/$driverId');
      return DriverProfile.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<void> updateDutyStatus(bool isOnDuty) async {
    try {
      await _apiClient.dio.put(
        'auth/driver/duty-status',
        data: {'isOnDuty': isOnDuty},
      );
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  Future<void> changePassword({
    required String driverId,
    required String newPassword,
  }) async {
    try {
      await _apiClient.dio.put(
        'master/drivers/password',
        data: {
          'driverID': driverId,
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw _message(e);
    }
  }

  String _message(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'] as String;
    }
    final status = e.response?.statusCode;
    if (status != null) return 'Server error ($status)';
    return e.message ?? 'Network error';
  }
}
