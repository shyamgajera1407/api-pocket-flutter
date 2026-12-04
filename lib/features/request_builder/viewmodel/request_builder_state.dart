import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:equatable/equatable.dart';

/// Active section tab inside the Request Builder screen.
enum RequestBuilderTab { headers, body, auth }

/// Validation/loading lifecycle status for the Request Builder form.
enum RequestBuilderStatus { initial, loading, ready, invalid }

/// Immutable ViewModel state for [RequestBuilderCubit].
///
/// Never stores raw access tokens; only tracks [hasToken] availability.
class RequestBuilderState extends Equatable {
  const RequestBuilderState({
    this.method = HttpMethodType.get,
    this.url = '',
    this.urlError,
    this.headers = const [],
    this.headerErrors = const {},
    this.body = '',
    this.bodyError,
    this.attachAuthToken = false,
    this.hasToken = false,
    this.activeTab = RequestBuilderTab.headers,
    this.isValid = false,
    this.status = RequestBuilderStatus.initial,
  });

  final HttpMethodType method;
  final String url;
  final String? urlError;
  final List<HeaderModel> headers;
  final Map<String, String> headerErrors;
  final String body;
  final String? bodyError;
  final bool attachAuthToken;
  final bool hasToken;
  final RequestBuilderTab activeTab;
  final bool isValid;
  final RequestBuilderStatus status;

  /// Body editing is enabled only for POST and PUT requests.
  bool get isBodyEditable => method.supportsBody;

  /// Number of currently enabled headers.
  int get enabledHeaderCount => headers.where((h) => h.isEnabled).length;

  RequestBuilderState copyWith({
    HttpMethodType? method,
    String? url,
    String? urlError,
    bool clearUrlError = false,
    List<HeaderModel>? headers,
    Map<String, String>? headerErrors,
    String? body,
    String? bodyError,
    bool clearBodyError = false,
    bool? attachAuthToken,
    bool? hasToken,
    RequestBuilderTab? activeTab,
    bool? isValid,
    RequestBuilderStatus? status,
  }) {
    return RequestBuilderState(
      method: method ?? this.method,
      url: url ?? this.url,
      urlError: clearUrlError ? null : (urlError ?? this.urlError),
      headers: headers ?? this.headers,
      headerErrors: headerErrors ?? this.headerErrors,
      body: body ?? this.body,
      bodyError: clearBodyError ? null : (bodyError ?? this.bodyError),
      attachAuthToken: attachAuthToken ?? this.attachAuthToken,
      hasToken: hasToken ?? this.hasToken,
      activeTab: activeTab ?? this.activeTab,
      isValid: isValid ?? this.isValid,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
    method,
    url,
    urlError,
    headers,
    headerErrors,
    body,
    bodyError,
    attachAuthToken,
    hasToken,
    activeTab,
    isValid,
    status,
  ];
}
