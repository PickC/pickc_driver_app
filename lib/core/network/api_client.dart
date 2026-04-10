import 'package:dio/dio.dart';
import '../services/storage_service.dart';
import 'auth_interceptor.dart';

class ApiClient {
  static const _baseUrl =
      'https://pickcapi-atgcb7d4afccanav.centralindia-01.azurewebsites.net/api/';
  static const _connectTimeout = Duration(seconds: 30);
  static const _receiveTimeout = Duration(seconds: 30);

  late final Dio dio;

  ApiClient({required StorageService storageService}) {
    dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: _connectTimeout,
        receiveTimeout: _receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      AuthInterceptor(storageService: storageService, dio: dio),
    );
  }
}
