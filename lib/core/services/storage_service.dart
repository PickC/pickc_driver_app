import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static const _keyAccessToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserId = 'user_id';

  final FlutterSecureStorage _secure;

  StorageService({FlutterSecureStorage? secure})
      : _secure = secure ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<void> saveAuthData({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    await Future.wait([
      _secure.write(key: _keyAccessToken, value: accessToken),
      _secure.write(key: _keyRefreshToken, value: refreshToken),
      _secure.write(key: _keyUserId, value: userId),
    ]);
  }

  Future<String?> getAccessToken() => _secure.read(key: _keyAccessToken);
  Future<String?> getRefreshToken() => _secure.read(key: _keyRefreshToken);
  Future<String?> getUserId() => _secure.read(key: _keyUserId);

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearAll() => _secure.deleteAll();
}
