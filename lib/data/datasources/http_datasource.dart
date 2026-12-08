import 'dart:convert';
import 'dart:typed_data';

import 'package:api_pocket/core/network/http_client.dart';
import 'package:api_pocket/core/utils/validators.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';

/// Remote datasource executing user-defined HTTP requests via [AppHttpClient].
///
/// Exceptions intentionally bubble up so repositories map them to [ApiResult].
class HttpDataSource {
  HttpDataSource(this._httpClient);

  final AppHttpClient _httpClient;

  static const Set<String> _binaryMimePrefixes = {
    'image/',
    'audio/',
    'video/',
    'font/',
  };

  static const Set<String> _binaryMimeTypes = {
    'application/octet-stream',
    'application/pdf',
    'application/zip',
    'application/gzip',
    'application/x-gzip',
    'application/x-tar',
    'application/x-rar-compressed',
    'application/x-7z-compressed',
    'application/wasm',
    'application/protobuf',
    'application/x-protobuf',
    'application/msword',
    'application/vnd.ms-excel',
    'application/vnd.ms-powerpoint',
  };

  /// Sends [request] and converts the raw response into a [ResponseModel].
  Future<ResponseModel> send(
    RequestModel request, {
    Future<void>? abortTrigger,
    Duration? timeout,
  }) async {
    final trimmedUrl = request.url.trim();
    if (!Validators.isValidUrl(trimmedUrl)) {
      throw FormatException('Invalid URL: ${request.url}');
    }

    final uri = Uri.parse(trimmedUrl);
    final stopwatch = Stopwatch()..start();

    final response = await _httpClient.send(
      method: request.method.label,
      uri: uri,
      headers: request.enabledHeadersMap,
      body: request.method.supportsBody ? request.body : null,
      abortTrigger: abortTrigger,
      timeout: timeout ?? AppHttpClient.defaultTimeout,
    );

    stopwatch.stop();

    final reason = response.reasonPhrase;
    final statusMessage = (reason != null && reason.isNotEmpty)
        ? reason
        : _defaultStatusMessage(response.statusCode);

    final bytes = response.bodyBytes;
    final contentTypeHeader = _findHeaderCaseInsensitive(
      response.headers,
      'content-type',
    );
    final isBinary = _isBinaryPayload(contentTypeHeader, bytes);
    final decodedBody = isBinary
        ? ''
        : _decodeTextBody(bytes, contentTypeHeader);

    return ResponseModel(
      statusCode: response.statusCode,
      statusMessage: statusMessage,
      headers: Map<String, String>.unmodifiable(response.headers),
      body: decodedBody,
      durationMs: stopwatch.elapsedMilliseconds,
      sizeBytes: bytes.length,
      receivedAt: DateTime.now(),
      isBinaryPayload: isBinary,
    );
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

  static bool _isBinaryPayload(String? contentType, Uint8List bytes) {
    if (bytes.isEmpty) return false;
    if (contentType != null && contentType.trim().isNotEmpty) {
      final mime = contentType.split(';').first.trim().toLowerCase();
      if (_binaryMimePrefixes.any(mime.startsWith) ||
          _binaryMimeTypes.contains(mime) ||
          mime.startsWith('application/vnd.openxmlformats-')) {
        return true;
      }
    }
    // Check a bounded prefix for NUL bytes to identify unlabeled binary blobs.
    final sampleLimit = bytes.length < 4096 ? bytes.length : 4096;
    for (var i = 0; i < sampleLimit; i++) {
      if (bytes[i] == 0) return true;
    }
    return false;
  }

  static String _decodeTextBody(Uint8List bytes, String? contentType) {
    if (bytes.isEmpty) return '';

    final encoding = _resolveEncoding(contentType);
    if (encoding != null) {
      try {
        return encoding.decode(bytes);
      } on FormatException {
        // Fall back to permissive UTF-8 below if declared charset fails.
      }
    }
    // Default to UTF-8 (unlike `http.Response.body`'s latin1 fallback) so
    // non-ASCII JSON/text without an explicit charset decodes cleanly.
    return utf8.decode(bytes, allowMalformed: true);
  }

  static Encoding? _resolveEncoding(String? contentType) {
    if (contentType == null) return null;
    for (final part in contentType.split(';').skip(1)) {
      final trimmed = part.trim();
      final eqIndex = trimmed.indexOf('=');
      if (eqIndex <= 0) continue;
      final key = trimmed.substring(0, eqIndex).trim().toLowerCase();
      if (key != 'charset') continue;
      final rawCharset = trimmed
          .substring(eqIndex + 1)
          .trim()
          .replaceAll('"', '')
          .replaceAll("'", '');
      if (rawCharset.isEmpty) return null;
      return Encoding.getByName(rawCharset);
    }
    return null;
  }

  static String _defaultStatusMessage(int statusCode) {
    return switch (statusCode) {
      200 => 'OK',
      201 => 'Created',
      202 => 'Accepted',
      204 => 'No Content',
      301 => 'Moved Permanently',
      302 => 'Found',
      304 => 'Not Modified',
      307 => 'Temporary Redirect',
      308 => 'Permanent Redirect',
      400 => 'Bad Request',
      401 => 'Unauthorized',
      403 => 'Forbidden',
      404 => 'Not Found',
      405 => 'Method Not Allowed',
      408 => 'Request Timeout',
      409 => 'Conflict',
      422 => 'Unprocessable Entity',
      429 => 'Too Many Requests',
      500 => 'Internal Server Error',
      502 => 'Bad Gateway',
      503 => 'Service Unavailable',
      504 => 'Gateway Timeout',
      _ => 'HTTP $statusCode',
    };
  }
}
