import 'dart:convert';

import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:http/http.dart' as http;

/// Centralized HTTP client backed by `package:http` with cancellation support,
/// response timing, and terminal logging via [AppLogger].
class AppHttpClient {
  AppHttpClient(this._client, this._logger);

  static const Duration defaultTimeout = Duration(seconds: 30);

  final http.Client _client;
  final AppLogger _logger;

  /// Executes an HTTP request, measures elapsed time, and logs the response.
  Future<http.Response> send({
    required String method,
    required Uri uri,
    Map<String, String>? headers,
    String? body,
    Future<void>? abortTrigger,
    Duration timeout = defaultTimeout,
  }) async {
    final request = http.AbortableRequest(
      method.toUpperCase(),
      uri,
      abortTrigger: abortTrigger,
    );

    if (headers != null && headers.isNotEmpty) {
      request.headers.addAll(headers);
    }
    if (body != null && body.isNotEmpty) {
      // Assign raw UTF-8 bytes instead of `request.body` so `package:http`
      // does not implicitly inject a `Content-Type` header.
      request.bodyBytes = utf8.encode(body);
    }

    final stopwatch = Stopwatch()..start();
    try {
      final response = await () async {
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      }().timeout(timeout);
      stopwatch.stop();

      _logger.logHttpResponse(
        method: method,
        uri: uri,
        statusCode: response.statusCode,
        durationMs: stopwatch.elapsedMilliseconds,
        bodyBytes: response.bodyBytes.length,
        headers: response.headers,
      );

      return response;
    } catch (e, st) {
      stopwatch.stop();
      _logger.error(
        '[HTTP] ${method.toUpperCase()} $uri failed after ${stopwatch.elapsedMilliseconds}ms',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Releases underlying HTTP resources.
  void close() {
    _client.close();
  }
}
