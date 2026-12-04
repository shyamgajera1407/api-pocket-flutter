import 'package:api_pocket/core/constants/storage_keys.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Handles encrypted storage for sensitive credentials such as access tokens.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
    : _storage =
          storage ?? const FlutterSecureStorage(aOptions: AndroidOptions());

  final FlutterSecureStorage _storage;

  /// Persists the API access/bearer token securely.
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: StorageKeys.accessToken, value: token);
  }

  /// Reads the stored API access token, or null if none exists.
  Future<String?> readAccessToken() async {
    return _storage.read(key: StorageKeys.accessToken);
  }

  /// Deletes the stored API access token.
  Future<void> deleteAccessToken() async {
    await _storage.delete(key: StorageKeys.accessToken);
  }

  /// Returns true if an access token is currently stored.
  Future<bool> hasAccessToken() async {
    final token = await readAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Clears all keys managed by secure storage.
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
