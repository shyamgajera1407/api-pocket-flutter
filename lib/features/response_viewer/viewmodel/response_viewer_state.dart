import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:equatable/equatable.dart';

import 'response_cookie.dart';

/// Lifecycle states for executing and inspecting an HTTP response.
enum ResponseStatus { initial, loading, success, error, cancelled }

/// Detail tabs displayed in the Response Viewer.
enum ResponseTab { body, headers, cookies, info }

/// Display modes for textual response bodies.
enum BodyViewMode { pretty, raw }

/// Immutable ViewModel state for [ResponseViewerCubit].
class ResponseViewerState extends Equatable {
  const ResponseViewerState({
    this.request,
    this.attachAuthToken = false,
    this.response,
    this.status = ResponseStatus.initial,
    this.errorMessage,
    this.failureType,
    this.durationMs,
    this.sizeBytes,
    this.activeTab = ResponseTab.body,
    this.bodyViewMode = BodyViewMode.pretty,
    this.formattedBody = '',
    this.cookies = const [],
  });

  final RequestModel? request;
  final bool attachAuthToken;
  final ResponseModel? response;
  final ResponseStatus status;
  final String? errorMessage;
  final ApiFailureType? failureType;
  final int? durationMs;
  final int? sizeBytes;
  final ResponseTab activeTab;
  final BodyViewMode bodyViewMode;
  final String formattedBody;
  final List<ResponseCookie> cookies;

  /// True while an HTTP request is actively in flight.
  bool get isLoading => status == ResponseStatus.loading;

  /// True when the active request can be cancelled by the user.
  bool get isCancellable => isLoading;

  /// True when a response payload has been received.
  bool get hasResponse => response != null;

  /// Text body corresponding to the currently selected [bodyViewMode].
  String get displayBody => bodyViewMode == BodyViewMode.pretty
      ? formattedBody
      : (response?.body ?? '');

  /// Unmodifiable response headers map, defaulting to empty.
  Map<String, String> get responseHeaders => response?.headers ?? const {};

  ResponseViewerState copyWith({
    RequestModel? request,
    bool? attachAuthToken,
    ResponseModel? response,
    bool clearResponse = false,
    ResponseStatus? status,
    String? errorMessage,
    bool clearError = false,
    ApiFailureType? failureType,
    bool clearFailureType = false,
    int? durationMs,
    bool clearDuration = false,
    int? sizeBytes,
    bool clearSize = false,
    ResponseTab? activeTab,
    BodyViewMode? bodyViewMode,
    String? formattedBody,
    List<ResponseCookie>? cookies,
  }) {
    return ResponseViewerState(
      request: request ?? this.request,
      attachAuthToken: attachAuthToken ?? this.attachAuthToken,
      response: clearResponse ? null : (response ?? this.response),
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      failureType: clearFailureType ? null : (failureType ?? this.failureType),
      durationMs: clearDuration ? null : (durationMs ?? this.durationMs),
      sizeBytes: clearSize ? null : (sizeBytes ?? this.sizeBytes),
      activeTab: activeTab ?? this.activeTab,
      bodyViewMode: bodyViewMode ?? this.bodyViewMode,
      formattedBody: formattedBody ?? this.formattedBody,
      cookies: cookies ?? this.cookies,
    );
  }

  @override
  List<Object?> get props => [
    request,
    attachAuthToken,
    response,
    status,
    errorMessage,
    failureType,
    durationMs,
    sizeBytes,
    activeTab,
    bodyViewMode,
    formattedBody,
    cookies,
  ];
}
