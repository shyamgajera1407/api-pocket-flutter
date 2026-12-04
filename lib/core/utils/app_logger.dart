import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Centralized terminal logger built on top of [Logger].
///
/// Logs navigation events, HTTP responses, and errors while redacting
/// sensitive headers so secrets never appear in terminal output.
class AppLogger {
  AppLogger([Logger? logger])
    : _logger =
          logger ??
          Logger(
            level: kReleaseMode ? Level.off : Level.debug,
            printer: PrettyPrinter(
              methodCount: 0,
              errorMethodCount: 5,
              lineLength: 100,
              colors: true,
              printEmojis: true,
              dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
            ),
          );

  static const Set<String> _sensitiveHeaders = {
    'authorization',
    'proxy-authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
  };

  final Logger _logger;

  /// Logs a debug message to the terminal.
  void debug(String message) => _logger.d(message);

  /// Logs an informational message to the terminal.
  void info(String message) => _logger.i(message);

  /// Logs a warning message to the terminal.
  void warning(String message) => _logger.w(message);

  /// Logs an error with optional [error] object and [stackTrace].
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  /// Logs route transitions observed by the router's [NavigatorObserver].
  void logNavigation({
    required String action,
    String? routeName,
    String? previousRouteName,
    Object? arguments,
  }) {
    final from = previousRouteName ?? 'none';
    final to = routeName ?? 'unknown';
    final buffer = StringBuffer('[NAV][$action] $from -> $to');
    if (arguments != null) {
      buffer.write(' | args: $arguments');
    }
    _logger.i(buffer.toString());
  }

  /// Logs HTTP response metadata without exposing sensitive header values or bodies.
  void logHttpResponse({
    required String method,
    required Uri uri,
    required int statusCode,
    required int durationMs,
    required int bodyBytes,
    Map<String, String>? headers,
  }) {
    final sanitizedHeaders = headers?.map(
      (key, value) => MapEntry(
        key,
        _sensitiveHeaders.contains(key.toLowerCase()) ? '***' : value,
      ),
    );

    final summary =
        '[HTTP] ${method.toUpperCase()} $uri -> $statusCode '
        '(${durationMs}ms, $bodyBytes B)';

    final message = sanitizedHeaders == null || sanitizedHeaders.isEmpty
        ? summary
        : '$summary\nHeaders: $sanitizedHeaders';

    if (statusCode >= 500) {
      _logger.e(message);
    } else if (statusCode >= 400) {
      _logger.w(message);
    } else {
      _logger.i(message);
    }
  }
}
