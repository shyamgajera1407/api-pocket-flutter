import 'dart:convert';

import 'package:api_pocket/core/constants/storage_keys.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Handles encrypted storage for sensitive credentials such as access tokens.
class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
    : _storage =
          storage ?? const FlutterSecureStorage(aOptions: AndroidOptions());

  final FlutterSecureStorage _storage;

  /// Persists the active API access/bearer token securely.
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: StorageKeys.accessToken, value: token);
  }

  /// Reads the stored active API access token, or null if none exists.
  Future<String?> readAccessToken() async {
    return _storage.read(key: StorageKeys.accessToken);
  }

  /// Deletes the stored active API access token and any saved token list.
  Future<void> deleteAccessToken() async {
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.apiTokens);
  }

  /// Returns true if an active access token is currently stored.
  Future<bool> hasAccessToken() async {
    final token = await readAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Reads all encrypted token JSON entries from secure storage.
  ///
  /// If no structured entries exist yet but a legacy single token is stored
  /// under [StorageKeys.accessToken], migrates it into a single entry map.
  Future<List<Map<String, dynamic>>> readTokenEntries() async {
    final raw = await _storage.read(key: StorageKeys.apiTokens);
    if (raw != null && raw.trim().isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
    }

    final legacyToken = await readAccessToken();
    if (legacyToken != null && legacyToken.trim().isNotEmpty) {
      return [
        <String, dynamic>{
          'id': 'default',
          'title': 'Primary Token',
          'token': legacyToken.trim(),
          'isActive': true,
          'createdAt': DateTime.now().toIso8601String(),
        },
      ];
    }

    return const [];
  }

  /// Persists encrypted token JSON entries and synchronizes the active token
  /// under [StorageKeys.accessToken].
  Future<void> writeTokenEntries(List<Map<String, dynamic>> entries) async {
    if (entries.isEmpty) {
      await _storage.delete(key: StorageKeys.apiTokens);
      await deleteAccessToken();
      return;
    }

    await _storage.write(
      key: StorageKeys.apiTokens,
      value: jsonEncode(entries),
    );

    Map<String, dynamic>? active;
    for (final entry in entries) {
      if (entry['isActive'] == true) {
        active = entry;
        break;
      }
    }
    active ??= entries.first;
    final activeToken = (active['token'] as String? ?? '').trim();
    if (activeToken.isEmpty) {
      await deleteAccessToken();
    } else {
      await saveAccessToken(activeToken);
    }
  }

  /// Clears all keys managed by secure storage.
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
