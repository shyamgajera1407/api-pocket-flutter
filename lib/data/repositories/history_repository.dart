import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/datasources/local_history_datasource.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:uuid/uuid.dart';

/// Repository coordinating request history persistence, search, and masking.
class HistoryRepository {
  HistoryRepository({
    required this._localDataSource,
    required this._settingsRepository,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid();

  static const Set<String> _authHeaderKeys = {
    'authorization',
    'proxy-authorization',
    'x-api-key',
    'x-auth-token',
    'cookie',
    'set-cookie',
  };

  static const int _maxPersistedBodyChars = 256 * 1024;
  static const String _maskedValue = '••••••••';

  final LocalHistoryDataSource _localDataSource;
  final SettingsRepository _settingsRepository;
  final Uuid _uuid;

  /// Saves an executed request and its response/error to local history.
  ///
  /// Masks sensitive Authorization headers when `maskTokenInHistory` is enabled.
  Future<ApiResult<HistoryItem>> saveToHistory({
    required RequestModel request,
    ResponseModel? response,
    String? errorMessage,
  }) async {
    try {
      final settingsResult = _settingsRepository.getSettings();
      final settings = switch (settingsResult) {
        Success<AppSettings>(data: final data) => data,
        Failure<AppSettings>() => const AppSettings(),
      };

      final sanitizedRequest = settings.maskTokenInHistory
          ? _maskSensitiveHeaders(request)
          : request;

      final persistedResponse = _capResponseBodyForStorage(response);

      final item = HistoryItem(
        id: _uuid.v4(),
        request: sanitizedRequest,
        response: persistedResponse,
        errorMessage: errorMessage,
        createdAt: DateTime.now(),
      );

      await _localDataSource.add(item, maxItems: settings.maxHistoryItems);
      return Success(item);
    } catch (_) {
      return const Failure(
        message: 'Failed to save request to history.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Returns all saved history items sorted newest first.
  ApiResult<List<HistoryItem>> getHistory() {
    try {
      return Success(_localDataSource.getAll());
    } catch (_) {
      return const Failure(
        message: 'Failed to load request history.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Filters history items by URL, HTTP method, or request name.
  ApiResult<List<HistoryItem>> search(String query) {
    try {
      final items = _localDataSource.getAll();
      final normalized = query.trim().toLowerCase();
      if (normalized.isEmpty) {
        return Success(items);
      }

      final filtered = items.where((item) {
        final urlMatch = item.request.url.toLowerCase().contains(normalized);
        final methodMatch = item.request.method.label.toLowerCase().contains(
          normalized,
        );
        final nameMatch = (item.request.name ?? '').toLowerCase().contains(
          normalized,
        );
        final statusMatch =
            item.response?.statusCode.toString().contains(normalized) ?? false;
        return urlMatch || methodMatch || nameMatch || statusMatch;
      }).toList();

      return Success(filtered);
    } catch (_) {
      return const Failure(
        message: 'Failed to search request history.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Deletes a single history entry by [id].
  Future<ApiResult<void>> delete(String id) async {
    try {
      await _localDataSource.delete(id);
      return const Success(null);
    } catch (_) {
      return const Failure(
        message: 'Failed to delete history item.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Clears all saved history items.
  Future<ApiResult<void>> clearAll() async {
    try {
      await _localDataSource.clearAll();
      return const Success(null);
    } catch (_) {
      return const Failure(
        message: 'Failed to clear history.',
        type: ApiFailureType.unknown,
      );
    }
  }

  /// Toggles favorite status for the history item matching [id].
  Future<ApiResult<HistoryItem>> toggleFavorite(String id) async {
    try {
      final updated = await _localDataSource.toggleFavorite(id);
      if (updated == null) {
        return const Failure(
          message: 'History item not found.',
          type: ApiFailureType.unknown,
        );
      }
      return Success(updated);
    } catch (_) {
      return const Failure(
        message: 'Failed to update favorite status.',
        type: ApiFailureType.unknown,
      );
    }
  }

  RequestModel _maskSensitiveHeaders(RequestModel request) {
    final maskedHeaders = request.headers.map((header) {
      if (!_authHeaderKeys.contains(header.key.trim().toLowerCase())) {
        return header;
      }
      final masked = _maskHeaderValue(header.value);
      return HeaderModel(
        id: header.id,
        key: header.key,
        value: masked,
        isEnabled: header.isEnabled,
      );
    }).toList();

    return request.copyWith(headers: maskedHeaders);
  }

  String _maskHeaderValue(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return value;
    if (trimmed.toLowerCase().startsWith('bearer ')) {
      return 'Bearer $_maskedValue';
    }
    return _maskedValue;
  }

  ResponseModel? _capResponseBodyForStorage(ResponseModel? response) {
    if (response == null || response.body.length <= _maxPersistedBodyChars) {
      return response;
    }
    return response.copyWith(
      body:
          '${response.body.substring(0, _maxPersistedBodyChars)}\n\n... [truncated in history]',
    );
  }
}
