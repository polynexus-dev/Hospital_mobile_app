import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:health192_patient/core/constants/storage_keys.dart';

class TokenHolder {
  static final TokenHolder _instance = TokenHolder._internal();
  factory TokenHolder() => _instance;
  TokenHolder._internal();

  String? _accessToken;

  String? get accessToken => _accessToken;

  void setAccessToken(String? token) {
    _accessToken = token;
  }

  void clear() {
    _accessToken = null;
  }
}

class SecureTokenStorage {
  final FlutterSecureStorage _storage;
  final TokenHolder _tokenHolder = TokenHolder();

  SecureTokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  String? get accessToken => _tokenHolder.accessToken;

  void setAccessToken(String token) {
    _tokenHolder.setAccessToken(token);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: StorageKeys.refreshToken, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: StorageKeys.refreshToken);
  }

  Future<void> clearAllTokens() async {
    _tokenHolder.clear();
    await _storage.delete(key: StorageKeys.refreshToken);
  }
}
