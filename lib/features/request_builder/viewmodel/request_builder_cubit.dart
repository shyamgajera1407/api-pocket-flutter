import 'dart:async';

import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/utils/json_formatter.dart';
import 'package:api_pocket/core/utils/validators.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'request_builder_state.dart';

/// ViewModel managing request construction, validation, and formatting.
class RequestBuilderCubit extends Cubit<RequestBuilderState> {
  RequestBuilderCubit({
    required this._settingsRepository,
    Uuid? uuid,
    this._debounceDuration = const Duration(milliseconds: 300),
  }) : _uuid = uuid ?? const Uuid(),
       super(const RequestBuilderState());

  final SettingsRepository _settingsRepository;
  final Uuid _uuid;
  final Duration _debounceDuration;

  Timer? _validationDebounce;

  /// Checks whether an access token exists in secure storage without caching it.
  Future<void> init() async {
    emit(state.copyWith(status: RequestBuilderStatus.loading));
    final result = await _settingsRepository.readToken();
    if (isClosed) return;

    final hasToken = switch (result) {
      Success<String?>(data: final token) =>
        token != null && token.trim().isNotEmpty,
      Failure<String?>() => false,
    };

    emit(
      state.copyWith(
        hasToken: hasToken,
        status: state.isValid
            ? RequestBuilderStatus.ready
            : RequestBuilderStatus.initial,
      ),
    );
  }

  /// Changes the HTTP method and clears body errors for body-less methods.
  void setMethod(HttpMethodType method) {
    _validationDebounce?.cancel();
    final updated = state.copyWith(
      method: method,
      clearBodyError: !method.supportsBody,
    );
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Updates the URL and schedules debounced validation.
  void setUrl(String url) {
    emit(state.copyWith(url: url));
    _scheduleValidation();
  }

  /// Appends a new header row (empty by default).
  void addHeader({String key = '', String value = ''}) {
    final newHeader = HeaderModel(id: _uuid.v4(), key: key, value: value);
    final updated = state.copyWith(headers: [...state.headers, newHeader]);
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Adds a quick-preset header or updates/enables it if already present.
  void addQuickHeader({required String key, required String value}) {
    final normalizedKey = key.trim().toLowerCase();
    final existingIndex = state.headers.indexWhere(
      (h) => h.key.trim().toLowerCase() == normalizedKey,
    );

    final List<HeaderModel> nextHeaders;
    if (existingIndex >= 0) {
      nextHeaders = [
        for (var i = 0; i < state.headers.length; i++)
          if (i == existingIndex)
            state.headers[i].copyWith(value: value, isEnabled: true)
          else
            state.headers[i],
      ];
    } else {
      nextHeaders = [
        ...state.headers,
        HeaderModel(id: _uuid.v4(), key: key, value: value),
      ];
    }

    final updated = state.copyWith(headers: nextHeaders);
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Updates key or value for an existing header row and schedules validation.
  void updateHeader({required String id, String? key, String? value}) {
    final nextHeaders = state.headers.map((header) {
      if (header.id != id) return header;
      return header.copyWith(key: key, value: value);
    }).toList();

    emit(state.copyWith(headers: nextHeaders));
    _scheduleValidation();
  }

  /// Removes a header row by [id] and re-validates remaining headers.
  void removeHeader(String id) {
    _validationDebounce?.cancel();
    final nextHeaders = state.headers
        .where((header) => header.id != id)
        .toList();
    final updated = state.copyWith(headers: nextHeaders);
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Toggles whether a header row is active and re-validates.
  void toggleHeader(String id) {
    _validationDebounce?.cancel();
    final nextHeaders = state.headers.map((header) {
      if (header.id != id) return header;
      return header.copyWith(isEnabled: !header.isEnabled);
    }).toList();

    final updated = state.copyWith(headers: nextHeaders);
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Updates the raw request body and schedules debounced JSON validation.
  void setBody(String body) {
    emit(state.copyWith(body: body));
    _scheduleValidation();
  }

  /// Pretty-prints the body when valid JSON, or surfaces an inline JSON error.
  void formatBody() {
    _validationDebounce?.cancel();
    if (state.body.trim().isEmpty) return;

    if (!Validators.isValidJson(state.body)) {
      emit(
        state.copyWith(
          bodyError: AppStrings.invalidJsonError,
          isValid: false,
          status: RequestBuilderStatus.invalid,
        ),
      );
      return;
    }

    final formatted = JsonFormatter.prettyPrint(state.body);
    final updated = state.copyWith(body: formatted, clearBodyError: true);
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Clears the request body and any inline body error.
  void clearBody() {
    _validationDebounce?.cancel();
    final updated = state.copyWith(body: '', clearBodyError: true);
    emit(_validateState(updated, strictUrl: state.url.trim().isNotEmpty));
  }

  /// Toggles whether the saved Bearer token should be attached on send.
  void setAttachAuthToken(bool attach) {
    emit(state.copyWith(attachAuthToken: attach));
  }

  /// Switches the active editor tab.
  void setActiveTab(RequestBuilderTab tab) {
    emit(state.copyWith(activeTab: tab));
  }

  /// Resets the form back to initial defaults while preserving [hasToken].
  void reset() {
    _validationDebounce?.cancel();
    emit(RequestBuilderState(hasToken: state.hasToken));
  }

  /// Hydrates the builder from an existing [RequestModel] (e.g. history re-run).
  void loadFromRequest(RequestModel request) {
    _validationDebounce?.cancel();
    final loaded = RequestBuilderState(
      method: request.method,
      url: request.url,
      headers: List<HeaderModel>.from(request.headers),
      body: request.body ?? '',
      hasToken: state.hasToken,
      activeTab: state.activeTab,
    );
    emit(_validateState(loaded, strictUrl: true, strictEmptyHeaders: true));
  }

  /// Validates all fields immediately and returns a [RequestModel] if valid.
  RequestModel? buildRequest() {
    _validationDebounce?.cancel();
    final validated = _validateState(
      state,
      strictUrl: true,
      strictEmptyHeaders: true,
    );
    emit(validated);

    if (!validated.isValid) {
      return null;
    }

    final trimmedBody = validated.body.trim();
    return RequestModel(
      id: _uuid.v4(),
      method: validated.method,
      url: validated.url.trim(),
      headers: List<HeaderModel>.unmodifiable(validated.headers),
      body: validated.method.supportsBody && trimmedBody.isNotEmpty
          ? validated.body
          : null,
      createdAt: DateTime.now(),
    );
  }

  void _scheduleValidation() {
    _validationDebounce?.cancel();
    if (_debounceDuration == Duration.zero) {
      if (!isClosed) {
        emit(_validateState(state, strictUrl: state.url.trim().isNotEmpty));
      }
      return;
    }

    _validationDebounce = Timer(_debounceDuration, () {
      if (isClosed) return;
      emit(_validateState(state, strictUrl: state.url.trim().isNotEmpty));
    });
  }

  RequestBuilderState _validateState(
    RequestBuilderState target, {
    required bool strictUrl,
    bool strictEmptyHeaders = false,
  }) {
    final urlValidation = Validators.validateUrl(target.url);
    final shownUrlError = strictUrl ? urlValidation : null;

    final bodyValidation = target.method.supportsBody
        ? Validators.validateJsonBody(target.body)
        : null;

    final headerErrors = <String, String>{};
    final seenKeys = <String>{};

    for (final header in target.headers) {
      if (!header.isEnabled) continue;

      final trimmedKey = header.key.trim();
      if (trimmedKey.isEmpty) {
        if (strictEmptyHeaders || header.value.trim().isNotEmpty) {
          final keyError = Validators.validateHeaderKey(header.key);
          if (keyError != null) {
            headerErrors[header.id] = keyError;
          }
        }
        continue;
      }

      final keyError = Validators.validateHeaderKey(trimmedKey);
      if (keyError != null) {
        headerErrors[header.id] = keyError;
        continue;
      }

      final normalized = trimmedKey.toLowerCase();
      if (!seenKeys.add(normalized)) {
        headerErrors[header.id] = AppStrings.duplicateHeaderError;
      }
    }

    final isValid =
        urlValidation == null && bodyValidation == null && headerErrors.isEmpty;

    return target.copyWith(
      urlError: shownUrlError,
      clearUrlError: shownUrlError == null,
      bodyError: bodyValidation,
      clearBodyError: bodyValidation == null,
      headerErrors: headerErrors,
      isValid: isValid,
      status: isValid
          ? RequestBuilderStatus.ready
          : (strictUrl || bodyValidation != null || headerErrors.isNotEmpty)
          ? RequestBuilderStatus.invalid
          : RequestBuilderStatus.initial,
    );
  }

  @override
  Future<void> close() {
    _validationDebounce?.cancel();
    return super.close();
  }
}
