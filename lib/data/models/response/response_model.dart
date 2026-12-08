import 'package:api_pocket/core/utils/validators.dart';
import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive_ce.dart';

part 'response_model.g.dart';

/// Immutable HTTP response snapshot with timing, size, and status helpers.
///
/// Hive typeId: 3 (stable field indexes: 0=statusCode, 1=statusMessage,
/// 2=headers, 3=body, 4=durationMs, 5=sizeBytes, 6=receivedAt).
@HiveType(typeId: 3)
class ResponseModel extends Equatable {
  const ResponseModel({
    required this.statusCode,
    required this.statusMessage,
    this.headers = const {},
    required this.body,
    required this.durationMs,
    required this.sizeBytes,
    required this.receivedAt,
    this.isBinaryPayload = false,
  });

  factory ResponseModel.fromJson(Map<String, dynamic> json) {
    final rawHeaders = json['headers'] as Map<String, dynamic>? ?? const {};
    return ResponseModel(
      statusCode: json['statusCode'] as int? ?? 0,
      statusMessage: json['statusMessage'] as String? ?? '',
      headers: rawHeaders.map((k, v) => MapEntry(k, v.toString())),
      body: json['body'] as String? ?? '',
      durationMs: json['durationMs'] as int? ?? 0,
      sizeBytes: json['sizeBytes'] as int? ?? 0,
      receivedAt:
          DateTime.tryParse(json['receivedAt'] as String? ?? '') ??
          DateTime.now(),
      isBinaryPayload: json['isBinaryPayload'] as bool? ?? false,
    );
  }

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

  @HiveField(0)
  final int statusCode;

  @HiveField(1)
  final String statusMessage;

  @HiveField(2, defaultValue: <String, String>{})
  final Map<String, String> headers;

  @HiveField(3)
  final String body;

  @HiveField(4)
  final int durationMs;

  @HiveField(5)
  final int sizeBytes;

  @HiveField(6)
  final DateTime receivedAt;

  @HiveField(7, defaultValue: false)
  final bool isBinaryPayload;

  /// True for 2xx HTTP status codes.
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Case-insensitive `Content-Type` header value, if present.
  String? get contentType {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'content-type') {
        final trimmed = entry.value.trim();
        return trimmed.isEmpty ? null : trimmed;
      }
    }
    return null;
  }

  /// Lowercased media type extracted from [contentType] without parameters.
  String get mimeType {
    final ct = contentType;
    if (ct == null) return '';
    return ct.split(';').first.trim().toLowerCase();
  }

  /// True when the payload is binary based on media type, payload flag, or NUL bytes.
  bool get isBinary {
    if (isBinaryPayload) return true;
    if (body.contains('\u0000')) return true;
    if (sizeBytes <= 0) return false;
    final mime = mimeType;
    if (mime.isEmpty) return false;
    if (_binaryMimePrefixes.any(mime.startsWith)) return true;
    if (_binaryMimeTypes.contains(mime)) return true;
    if (mime.startsWith('application/vnd.openxmlformats-')) return true;
    return false;
  }

  /// True when the response has no displayable text body and is not binary.
  bool get isEmptyBody => !isBinary && body.trim().isEmpty;

  /// True when the response appears to be JSON (via header or valid JSON payload).
  bool get isJson {
    if (isBinary || body.trim().isEmpty) return false;
    final mime = mimeType;
    if (mime.contains('json')) return true;
    final trimmed = body.trimLeft();
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      return Validators.isValidJson(body);
    }
    return false;
  }

  /// True when the response `Content-Type` indicates HTML markup.
  bool get isHtml {
    final mime = mimeType;
    return mime == 'text/html' || mime == 'application/xhtml+xml';
  }

  /// Human-readable payload size in B, KB, or MB.
  String get formattedSize {
    if (sizeBytes < 1024) {
      return '$sizeBytes B';
    }
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(2)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// Human-readable response duration in ms or s.
  String get formattedDuration {
    if (durationMs < 1000) {
      return '${durationMs}ms';
    }
    return '${(durationMs / 1000).toStringAsFixed(2)}s';
  }

  /// Standard HTTP status class label.
  String get statusCategory {
    if (statusCode >= 100 && statusCode < 200) return 'Informational';
    if (statusCode >= 200 && statusCode < 300) return 'Success';
    if (statusCode >= 300 && statusCode < 400) return 'Redirection';
    if (statusCode >= 400 && statusCode < 500) return 'Client Error';
    if (statusCode >= 500 && statusCode < 600) return 'Server Error';
    return 'Unknown';
  }

  ResponseModel copyWith({
    int? statusCode,
    String? statusMessage,
    Map<String, String>? headers,
    String? body,
    int? durationMs,
    int? sizeBytes,
    DateTime? receivedAt,
    bool? isBinaryPayload,
  }) {
    return ResponseModel(
      statusCode: statusCode ?? this.statusCode,
      statusMessage: statusMessage ?? this.statusMessage,
      headers: headers ?? this.headers,
      body: body ?? this.body,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      receivedAt: receivedAt ?? this.receivedAt,
      isBinaryPayload: isBinaryPayload ?? this.isBinaryPayload,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'statusCode': statusCode,
      'statusMessage': statusMessage,
      'headers': headers,
      'body': body,
      'durationMs': durationMs,
      'sizeBytes': sizeBytes,
      'receivedAt': receivedAt.toIso8601String(),
      if (isBinaryPayload) 'isBinaryPayload': true,
    };
  }

  @override
  List<Object?> get props => [
    statusCode,
    statusMessage,
    headers,
    body,
    durationMs,
    sizeBytes,
    receivedAt,
    isBinaryPayload,
  ];
}
