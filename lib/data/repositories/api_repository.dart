import 'dart:async';
import 'dart:io';

import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/storage/secure_storage_service.dart';
import 'package:api_pocket/core/utils/validators.dart';
import 'package:api_pocket/data/datasources/http_datasource.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:http/http.dart' as http;

/// Repository responsible for executing API requests, optional Bearer token
/// injection from secure storage, request cancellation, and error mapping.
class ApiRepository {
  ApiRepository({
    required this._httpDataSource,
    required this._secureStorageService,
  });

  final HttpDataSource _httpDataSource;
  final SecureStorageService _secureStorageService;

  final Set<Completer<void>> _activeAbortCompleters = <Completer<void>>{};

  /// Sends [request] and maps network/TLS/timeout errors to [Failure].
  ///
  /// When [attachAuthToken] is true and a token is stored in
  /// [SecureStorageService], an `Authorization: Bearer <token>` header is
  /// attached ephemerally to the outgoing request only.
  Future<ApiResult<ResponseModel>> sendRequest(
    RequestModel request, {
    bool attachAuthToken = false,
    Duration? timeout,
  }) async {
    if (!Validators.isValidUrl(request.url)) {
      return const Failure(
        message: 'Please enter a valid URL starting with http:// or https://.',
        type: ApiFailureType.invalidUrl,
      );
    }

    var effectiveRequest = request;
    if (attachAuthToken) {
      final token = await _secureStorageService.readAccessToken();
      if (token != null && token.trim().isNotEmpty) {
        final hasAuthHeader = request.headers.any(
          (h) => h.isEnabled && h.key.trim().toLowerCase() == 'authorization',
        );
        if (!hasAuthHeader) {
          effectiveRequest = request.copyWith(
            headers: [
              ...request.headers,
              HeaderModel(
                id: '_ephemeral_auth',
                key: 'Authorization',
                value: 'Bearer ${token.trim()}',
              ),
            ],
          );
        }
      }
    }

    final abortCompleter = Completer<void>();
    _activeAbortCompleters.add(abortCompleter);

    try {
      final response = await _httpDataSource.send(
        effectiveRequest,
        abortTrigger: abortCompleter.future,
        timeout: timeout,
      );
      return Success(response);
    } on http.RequestAbortedException {
      return const Failure(
        message: 'Request was cancelled.',
        type: ApiFailureType.cancelled,
      );
    } on TimeoutException {
      return const Failure(
        message: 'Request timed out. Check your connection or timeout setting.',
        type: ApiFailureType.timeout,
      );
    } on HandshakeException {
      return const Failure(
        message: 'SSL/TLS handshake failed for this host.',
        type: ApiFailureType.sslError,
      );
    } on TlsException {
      return const Failure(
        message: 'A secure TLS connection could not be established.',
        type: ApiFailureType.sslError,
      );
    } on SocketException catch (e) {
      return Failure(
        message: _mapSocketMessage(e.message),
        type: ApiFailureType.noInternet,
      );
    } on FormatException {
      return const Failure(
        message: 'The request URL format is invalid.',
        type: ApiFailureType.invalidUrl,
      );
    } on ArgumentError {
      return const Failure(
        message: 'The request URL or parameters are invalid.',
        type: ApiFailureType.invalidUrl,
      );
    } on http.ClientException catch (e) {
      return _mapClientException(e);
    } catch (_) {
      return const Failure(
        message: 'Something went wrong while sending the request.',
        type: ApiFailureType.unknown,
      );
    } finally {
      _activeAbortCompleters.remove(abortCompleter);
    }
  }

  /// Cancels all currently in-flight requests, if any.
  void cancelRequest() {
    final completers = List<Completer<void>>.from(_activeAbortCompleters);
    for (final completer in completers) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  String _mapSocketMessage(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    if (lower.contains('host lookup') || lower.contains('no address')) {
      return 'Unable to resolve host. Check the URL and your internet connection.';
    }
    if (lower.contains('connection refused')) {
      return 'Connection refused by the server.';
    }
    return 'No internet connection or unable to reach host.';
  }

  Failure<ResponseModel> _mapClientException(http.ClientException exception) {
    final lower = exception.message.toLowerCase();
    if (lower.contains('socket') ||
        lower.contains('host lookup') ||
        lower.contains('connection refused') ||
        lower.contains('network is unreachable')) {
      return Failure(
        message: _mapSocketMessage(exception.message),
        type: ApiFailureType.noInternet,
      );
    }
    if (lower.contains('handshake') || lower.contains('certificate')) {
      return const Failure(
        message: 'SSL/TLS certificate verification failed.',
        type: ApiFailureType.sslError,
      );
    }
    if (lower.contains('timed out')) {
      return const Failure(
        message: 'Request timed out.',
        type: ApiFailureType.timeout,
      );
    }
    return const Failure(
      message: 'Failed to complete HTTP request.',
      type: ApiFailureType.unknown,
    );
  }
}
