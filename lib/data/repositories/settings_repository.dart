import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/core/storage/secure_storage_service.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// Repository managing app preferences (Hive) and access tokens (secure storage).
class SettingsRepository {
  SettingsRepository({
    required this._hiveService,
    required this._secureStorageService,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  final HiveService _hiveService;
  final SecureStorageService _secureStorageService;
  final Uuid _uuid;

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

  /// Reads the stored active access token from secure storage.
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

  /// Deletes the stored active access token from secure storage.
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

  /// Checks whether a non-empty access token exists in secure storage.
  Future<ApiResult<bool>> hasToken() async {
    try {
      final exists = await _secureStorageService.hasAccessToken();
      return Success(exists);
    } catch (_) {
      return const Failure(
        message: 'Failed to check access token status.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Returns all saved named API tokens from secure storage.
  Future<ApiResult<List<ApiTokenModel>>> getTokens() async {
    try {
      final rawEntries = await _secureStorageService.readTokenEntries();
      final tokens = rawEntries
          .map(ApiTokenModel.fromJson)
          .where((item) => item.token.trim().isNotEmpty)
          .toList();
      if (tokens.isNotEmpty && !tokens.any((t) => t.isActive)) {
        tokens[0] = tokens[0].copyWith(isActive: true);
      }
      return Success(tokens);
    } catch (_) {
      return const Failure(
        message: 'Failed to load saved API tokens.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Adds a new named token or updates an existing entry by [id].
  Future<ApiResult<List<ApiTokenModel>>> saveNamedToken({
    String? id,
    required String title,
    required String token,
    bool setActive = true,
  }) async {
    try {
      final trimmedTitle = title.trim();
      final trimmedToken = token.trim();
      final currentResult = await getTokens();
      if (currentResult is Failure<List<ApiTokenModel>>) {
        return currentResult;
      }
      final current = (currentResult as Success<List<ApiTokenModel>>).data;

      final List<ApiTokenModel> updated;
      if (id != null && current.any((item) => item.id == id)) {
        updated = current.map((item) {
          if (item.id == id) {
            return item.copyWith(
              title: trimmedTitle,
              token: trimmedToken,
              isActive: setActive ? true : item.isActive,
            );
          }
          return setActive ? item.copyWith(isActive: false) : item;
        }).toList();
      } else {
        final shouldActivate = setActive || current.isEmpty;
        final created = ApiTokenModel(
          id: _uuid.v4(),
          title: trimmedTitle,
          token: trimmedToken,
          isActive: shouldActivate,
          createdAt: DateTime.now(),
        );
        final base = shouldActivate
            ? current.map((item) => item.copyWith(isActive: false)).toList()
            : current;
        updated = [created, ...base];
      }

      await _secureStorageService.writeTokenEntries(
        updated.map((item) => item.toJson()).toList(),
      );
      return Success(updated);
    } catch (_) {
      return const Failure(
        message: 'Failed to save access token securely.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Marks the token with [id] as the active Bearer token for outgoing requests.
  Future<ApiResult<List<ApiTokenModel>>> setActiveToken(String id) async {
    try {
      final currentResult = await getTokens();
      if (currentResult is Failure<List<ApiTokenModel>>) {
        return currentResult;
      }
      final current = (currentResult as Success<List<ApiTokenModel>>).data;

      final updated = current
          .map((item) => item.copyWith(isActive: item.id == id))
          .toList();

      await _secureStorageService.writeTokenEntries(
        updated.map((item) => item.toJson()).toList(),
      );
      return Success(updated);
    } catch (_) {
      return const Failure(
        message: 'Failed to update active token.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Deletes a saved token by [id] and promotes the next available token if
  /// the active token was removed.
  Future<ApiResult<List<ApiTokenModel>>> deleteTokenById(String id) async {
    try {
      final currentResult = await getTokens();
      if (currentResult is Failure<List<ApiTokenModel>>) {
        return currentResult;
      }
      final current = (currentResult as Success<List<ApiTokenModel>>).data;

      final remaining = current.where((item) => item.id != id).toList();
      if (remaining.isNotEmpty && !remaining.any((item) => item.isActive)) {
        remaining[0] = remaining[0].copyWith(isActive: true);
      }

      await _secureStorageService.writeTokenEntries(
        remaining.map((item) => item.toJson()).toList(),
      );
      return Success(remaining);
    } catch (_) {
      return const Failure(
        message: 'Failed to delete access token.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Resets persisted [AppSettings] preferences back to their defaults without
  /// modifying secure tokens or request history.
  Future<ApiResult<AppSettings>> resetSettings() async {
    try {
      const defaults = AppSettings();
      await _hiveService.saveAppSettings(defaults);
      return const Success(defaults);
    } catch (_) {
      return const Failure(
        message: 'Failed to reset app preferences.',
        type: ApiFailureType.unknown,
      );
    }
  }
}
