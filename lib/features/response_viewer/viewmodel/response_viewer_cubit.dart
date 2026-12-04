import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/network/http_client.dart';
import 'package:api_pocket/core/utils/json_formatter.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/api_repository.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'response_cookie.dart';
import 'response_viewer_state.dart';

/// ViewModel orchestrating HTTP request execution, cancellation, and formatting
/// for the Response Viewer screen.
class ResponseViewerCubit extends Cubit<ResponseViewerState> {
  ResponseViewerCubit({
    required this._apiRepository,
    required this._settingsRepository,
    this._historyRepository,
  }) : super(const ResponseViewerState());

  static const int maxPrettyPrintLength = 512 * 1024;

  final ApiRepository _apiRepository;
  final SettingsRepository _settingsRepository;
  final HistoryRepository? _historyRepository;

  /// Executes [request] using the configured timeout and updates state.
  ///
  /// Ignores duplicate invocations while a request is already in flight.
  Future<void> sendRequest(
    RequestModel request, {
    bool attachAuthToken = false,
  }) async {
    if (state.isLoading) return;

    final timeout = _resolveTimeout();

    emit(
      state.copyWith(
        request: request,
        attachAuthToken: attachAuthToken,
        status: ResponseStatus.loading,
        clearResponse: true,
        clearError: true,
        clearFailureType: true,
        clearDuration: true,
        clearSize: true,
        formattedBody: '',
        cookies: const [],
      ),
    );

    final result = await _apiRepository.sendRequest(
      request,
      attachAuthToken: attachAuthToken,
      timeout: timeout,
    );

    if (isClosed) return;

    switch (result) {
      case Success<ResponseModel>(data: final response):
        final shouldPrettyPrint =
            !response.isBinary &&
            response.isJson &&
            response.body.length <= maxPrettyPrintLength;
        final formattedBody = shouldPrettyPrint
            ? JsonFormatter.prettyPrint(response.body)
            : response.body;
        final setCookieHeader = _findHeaderCaseInsensitive(
          response.headers,
          'set-cookie',
        );
        final cookies = ResponseCookie.parseAll(setCookieHeader);

        // Persist executed request & response in local history without blocking display.
        await _historyRepository?.saveToHistory(
          request: request,
          response: response,
        );
        if (isClosed) return;

        emit(
          state.copyWith(
            response: response,
            status: ResponseStatus.success,
            durationMs: response.durationMs,
            sizeBytes: response.sizeBytes,
            formattedBody: formattedBody,
            cookies: cookies,
            clearError: true,
            clearFailureType: true,
          ),
        );
      case Failure<ResponseModel>(message: final message, type: final type):
        if (type != ApiFailureType.cancelled) {
          await _historyRepository?.saveToHistory(
            request: request,
            errorMessage: message,
          );
          if (isClosed) return;
        }
        emit(
          state.copyWith(
            status: type == ApiFailureType.cancelled
                ? ResponseStatus.cancelled
                : ResponseStatus.error,
            errorMessage: message,
            failureType: type,
          ),
        );
    }
  }

  /// Cancels the currently in-flight request, if any.
  void cancelRequest() {
    if (!state.isLoading) return;
    _apiRepository.cancelRequest();
  }

  /// Re-executes the most recent request with the same auth attachment setting.
  Future<void> retryRequest() async {
    final currentRequest = state.request;
    if (currentRequest == null || state.isLoading) return;
    await sendRequest(currentRequest, attachAuthToken: state.attachAuthToken);
  }

  /// Switches the active Response Viewer tab.
  void setActiveTab(ResponseTab tab) {
    emit(state.copyWith(activeTab: tab));
  }

  /// Switches between pretty-printed JSON and raw response text.
  void setBodyViewMode(BodyViewMode mode) {
    emit(state.copyWith(bodyViewMode: mode));
  }

  /// Clears the active response/error state while retaining the current request.
  void clearResponse() {
    emit(
      ResponseViewerState(
        request: state.request,
        attachAuthToken: state.attachAuthToken,
        activeTab: state.activeTab,
        bodyViewMode: state.bodyViewMode,
      ),
    );
  }

  Duration _resolveTimeout() {
    final settingsResult = _settingsRepository.getSettings();
    final seconds = switch (settingsResult) {
      Success<AppSettings>(data: final settings) =>
        settings.requestTimeoutSeconds,
      Failure<AppSettings>() => AppHttpClient.defaultTimeout.inSeconds,
    };
    return seconds > 0
        ? Duration(seconds: seconds)
        : AppHttpClient.defaultTimeout;
  }

  static String? _findHeaderCaseInsensitive(
    Map<String, String> headers,
    String targetKey,
  ) {
    final lowerTarget = targetKey.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == lowerTarget) {
        return entry.value;
      }
    }
    return null;
  }

  @override
  Future<void> close() {
    if (state.isLoading) {
      _apiRepository.cancelRequest();
    }
    return super.close();
  }
}
