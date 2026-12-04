import 'package:equatable/equatable.dart';

/// Parsed representation of an HTTP `Set-Cookie` header entry.
class ResponseCookie extends Equatable {
  const ResponseCookie({
    required this.name,
    required this.value,
    this.domain,
    this.path,
    this.expires,
    this.isSecure = false,
    this.isHttpOnly = false,
  });

  final String name;
  final String value;
  final String? domain;
  final String? path;
  final String? expires;
  final bool isSecure;
  final bool isHttpOnly;

  /// Parses a raw (possibly comma-joined) `Set-Cookie` header string into
  /// individual [ResponseCookie] items without breaking `Expires=` dates.
  static List<ResponseCookie> parseAll(String? rawHeader) {
    if (rawHeader == null || rawHeader.trim().isEmpty) {
      return const [];
    }

    final cookieStrings = _splitSetCookieHeader(rawHeader);
    final result = <ResponseCookie>[];
    for (final entry in cookieStrings) {
      final parsed = _parseSingle(entry);
      if (parsed != null) {
        result.add(parsed);
      }
    }
    return List<ResponseCookie>.unmodifiable(result);
  }

  static List<String> _splitSetCookieHeader(String raw) {
    final cookies = <String>[];
    var start = 0;

    for (var i = 0; i < raw.length; i++) {
      if (raw[i] != ',') continue;

      final lookahead = _sliceUntilSeparator(raw, i + 1);
      final eqIndex = lookahead.indexOf('=');
      if (eqIndex > 0) {
        final candidateName = lookahead.substring(0, eqIndex).trim();
        // A cookie name never contains whitespace, unlike `Expires=Wed, 21 Oct...`.
        if (candidateName.isNotEmpty &&
            !RegExp(r'\s').hasMatch(candidateName)) {
          final segment = raw.substring(start, i).trim();
          if (segment.isNotEmpty) {
            cookies.add(segment);
          }
          start = i + 1;
        }
      }
    }

    final tail = raw.substring(start).trim();
    if (tail.isNotEmpty) {
      cookies.add(tail);
    }
    return cookies;
  }

  static String _sliceUntilSeparator(String input, int fromIndex) {
    for (var i = fromIndex; i < input.length; i++) {
      final ch = input[i];
      if (ch == ';' || ch == ',') {
        return input.substring(fromIndex, i);
      }
    }
    return input.substring(fromIndex);
  }

  static ResponseCookie? _parseSingle(String rawCookie) {
    final parts = rawCookie.split(';');
    if (parts.isEmpty) return null;

    final nameValue = parts.first.trim();
    final eqIndex = nameValue.indexOf('=');
    if (eqIndex <= 0) return null;

    final name = nameValue.substring(0, eqIndex).trim();
    final value = nameValue.substring(eqIndex + 1).trim();
    if (name.isEmpty) return null;

    String? domain;
    String? path;
    String? expires;
    var isSecure = false;
    var isHttpOnly = false;

    for (final attr in parts.skip(1)) {
      final trimmed = attr.trim();
      if (trimmed.isEmpty) continue;

      final attrEq = trimmed.indexOf('=');
      if (attrEq < 0) {
        final flag = trimmed.toLowerCase();
        if (flag == 'secure') isSecure = true;
        if (flag == 'httponly') isHttpOnly = true;
        continue;
      }

      final attrName = trimmed.substring(0, attrEq).trim().toLowerCase();
      final attrVal = trimmed.substring(attrEq + 1).trim();
      switch (attrName) {
        case 'domain':
          if (attrVal.isNotEmpty) domain = attrVal;
        case 'path':
          if (attrVal.isNotEmpty) path = attrVal;
        case 'expires':
          if (attrVal.isNotEmpty) expires = attrVal;
      }
    }

    return ResponseCookie(
      name: name,
      value: value,
      domain: domain,
      path: path,
      expires: expires,
      isSecure: isSecure,
      isHttpOnly: isHttpOnly,
    );
  }

  @override
  List<Object?> get props => [
    name,
    value,
    domain,
    path,
    expires,
    isSecure,
    isHttpOnly,
  ];
}
