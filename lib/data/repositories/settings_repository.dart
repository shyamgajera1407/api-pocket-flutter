import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/core/storage/secure_storage_service.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:flutter/material.dart';

/// Repository managing app preferences (Hive) and access tokens (secure storage).
class SettingsRepository {
  SettingsRepository({
    required this._hiveService,
    required this._secureStorageService,
  });

  final HiveService _hiveService;
  final SecureStorageService _secureStorageService;

  /// Reads current [AppSettings] from local storage.
  ApiResult<AppSettings> getSettings() {
    try {
      return Success(_hiveService.getAppSettings());
    } catch (_) {
      return const Failure(
        message: 'Failed to load settings.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Persists updated [AppSettings].
  Future<ApiResult<AppSettings>> updateSettings(AppSettings settings) async {
    try {
      await _hiveService.saveAppSettings(settings);
      return Success(settings);
    } catch (_) {
      return const Failure(
        message: 'Failed to save settings.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Reads the persisted [ThemeMode].
  ApiResult<ThemeMode> getThemeMode() {
    try {
      return Success(_hiveService.getThemeMode());
    } catch (_) {
      return const Failure(
        message: 'Failed to load theme mode.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Persists the selected [ThemeMode].
  Future<ApiResult<ThemeMode>> setThemeMode(ThemeMode mode) async {
    try {
      await _hiveService.saveThemeMode(mode);
      return Success(mode);
    } catch (_) {
      return const Failure(
        message: 'Failed to update theme mode.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Saves the API access token securely in platform Keystore/Keychain.
  Future<ApiResult<void>> saveToken(String token) async {
    try {
      await _secureStorageService.saveAccessToken(token);
      return const Success(null);
    } catch (_) {
      return const Failure(
        message: 'Failed to save access token securely.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Reads the stored access token from secure storage.
  Future<ApiResult<String?>> readToken() async {
    try {
      final token = await _secureStorageService.readAccessToken();
      return Success(token);
    } catch (_) {
      return const Failure(
        message: 'Failed to read access token.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Deletes the stored access token from secure storage.
  Future<ApiResult<void>> deleteToken() async {
    try {
      await _secureStorageService.deleteAccessToken();
      return const Success(null);
    } catch (_) {
      return const Failure(
        message: 'Failed to delete access token.',
        type: ApiFailureType.unknown,
      );
    }
  }
}
