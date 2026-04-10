import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/storage_service.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final StorageService _storageService;

  AuthRepository({
    required ApiClient apiClient,
    required StorageService storageService,
  })  : _apiClient = apiClient,
        _storageService = storageService;

  Future<LoginResponse> login({
    required String driverId,
    required String password,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        'auth/driver/login',
        data: LoginRequest(
          driverId: driverId,
          password: password,
          latitude: latitude,
          longitude: longitude,
        ).toJson(),
      );

      final loginResponse =
          LoginResponse.fromJson(response.data as Map<String, dynamic>);

      await _storageService.saveAuthData(
        accessToken: loginResponse.accessToken,
        refreshToken: loginResponse.refreshToken,
        userId: loginResponse.userId,
      );

      return loginResponse;
    } on DioException catch (e) {
      final data = e.response?.data;
      final serverMessage =
          (data is Map<String, dynamic>) ? data['message'] as String? : null;
      throw serverMessage ?? _dioErrorMessage(e);
    }
  }

  Future<void> logout() async {
    final driverId = await _storageService.getUserId();
    try {
      await _apiClient.dio.post('auth/logout', data: {
        'driverId': driverId,
        'userType': 'DRIVER',
      });
    } catch (_) {
      // Always clear local storage even if server call fails
    } finally {
      await _storageService.clearAll();
    }
  }

  Future<bool> isLoggedIn() => _storageService.isLoggedIn();

  Future<String?> getSavedUserId() => _storageService.getUserId();

  String _dioErrorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your network.';
      case DioExceptionType.connectionError:
        return 'Unable to connect to server. Please check your network.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
