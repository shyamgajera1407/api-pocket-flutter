import 'dart:convert';

/// Formats JSON strings cleanly for display and editing.
abstract final class JsonFormatter {
  static const JsonEncoder _prettyEncoder = JsonEncoder.withIndent('  ');

  /// Pretty-prints valid JSON with 2-space indentation.
  /// Returns [raw] unchanged when it is empty or not valid JSON.
  static String prettyPrint(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return raw;

    try {
      final decoded = jsonDecode(trimmed);
      return _prettyEncoder.convert(decoded);
    } on FormatException {
      return raw;
    }
  }

  /// Compacts valid JSON into a single line, or returns [raw] if invalid.
  static String minify(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return raw;

    try {
      final decoded = jsonDecode(trimmed);
      return jsonEncode(decoded);
    } on FormatException {
      return raw;
    }
  }
}
