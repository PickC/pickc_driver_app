import 'package:dio/dio.dart';
import '../services/storage_service.dart';

class AuthInterceptor extends Interceptor {
  final StorageService storageService;
  final Dio dio;

  AuthInterceptor({required this.storageService, required this.dio});

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await storageService.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        final accessToken = await storageService.getAccessToken();
        final refreshToken = await storageService.getRefreshToken();

        if (accessToken == null || refreshToken == null) {
          await storageService.clearAll();
          return handler.next(err);
        }

        final refreshDio = Dio(BaseOptions(baseUrl: dio.options.baseUrl));
        final response = await refreshDio.post('auth/refresh', data: {
          'accessToken': accessToken,
          'refreshToken': refreshToken,
        });

        final newAccessToken = response.data['accessToken'] as String;
        final newRefreshToken = response.data['refreshToken'] as String;
        final userId = response.data['userId'] as String;

        await storageService.saveAuthData(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
          userId: userId,
        );

        err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final retried = await dio.fetch(err.requestOptions);
        return handler.resolve(retried);
      } catch (_) {
        await storageService.clearAll();
      }
    }
    handler.next(err);
  }
}
