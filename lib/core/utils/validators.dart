import 'dart:convert';

/// Input validation helpers for URLs, JSON request bodies, and HTTP headers.
abstract final class Validators {
  static final RegExp _invalidHeaderKeyChars = RegExp(r'[\s:]');

  /// Returns true when [url] is a valid http or https URL with a non-empty host.
  static bool isValidUrl(String? url) {
    if (url == null) return false;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) return false;

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return false;

    return uri.host.isNotEmpty;
  }

  /// Validates a URL and returns a user-friendly error message or null.
  static String? validateUrl(String? url) {
    if (url == null || url.trim().isEmpty) {
      return 'URL is required.';
    }
    if (!isValidUrl(url)) {
      return 'Enter a valid URL starting with http:// or https://.';
    }
    return null;
  }

  /// Returns true when [input] parses as valid JSON.
  static bool isValidJson(String? input) {
    if (input == null) return false;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return false;

    try {
      jsonDecode(trimmed);
      return true;
    } on FormatException {
      return false;
    }
  }

  /// Validates an optional JSON request body, allowing empty/whitespace input.
  static String? validateJsonBody(String? body) {
    if (body == null || body.trim().isEmpty) {
      return null;
    }
    if (!isValidJson(body)) {
      return 'Request body must be valid JSON.';
    }
    return null;
  }

  /// Returns true when [key] is a valid non-empty HTTP header name.
  static bool isValidHeaderKey(String? key) {
    if (key == null) return false;
    final trimmed = key.trim();
    if (trimmed.isEmpty) return false;
    return !_invalidHeaderKeyChars.hasMatch(trimmed);
  }

  /// Validates a header key and returns a user-friendly error message or null.
  static String? validateHeaderKey(String? key) {
    if (key == null || key.trim().isEmpty) {
      return 'Header key cannot be empty.';
    }
    if (!isValidHeaderKey(key)) {
      return 'Header key cannot contain spaces or colons.';
    }
    return null;
  }
}
