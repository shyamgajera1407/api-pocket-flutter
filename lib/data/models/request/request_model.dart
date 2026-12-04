import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive_ce.dart';

part 'request_model.g.dart';

/// Immutable representation of a user-configured HTTP request.
///
/// Never stores raw access tokens from secure storage; auth headers are
/// attached ephemerally only at send time when requested.
///
/// Hive typeId: 2 (stable field indexes: 0=id, 1=name, 2=method, 3=url,
/// 4=headers, 5=body, 6=createdAt).
@HiveType(typeId: 2)
class RequestModel extends Equatable {
  const RequestModel({
    required this.id,
    this.name,
    required this.method,
    required this.url,
    this.headers = const [],
    this.body,
    required this.createdAt,
  });

  factory RequestModel.fromJson(Map<String, dynamic> json) {
    final rawHeaders = json['headers'] as List<dynamic>? ?? const [];
    return RequestModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String?,
      method: HttpMethodType.fromString(json['method'] as String? ?? 'GET'),
      url: json['url'] as String? ?? '',
      headers: rawHeaders
          .whereType<Map<String, dynamic>>()
          .map(HeaderModel.fromJson)
          .toList(),
      body: json['body'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String? name;

  @HiveField(2)
  final HttpMethodType method;

  @HiveField(3)
  final String url;

  @HiveField(4, defaultValue: <HeaderModel>[])
  final List<HeaderModel> headers;

  @HiveField(5)
  final String? body;

  @HiveField(6)
  final DateTime createdAt;

  /// Active headers keyed by trimmed header name, skipping disabled/blank rows.
  Map<String, String> get enabledHeadersMap {
    final map = <String, String>{};
    for (final header in headers) {
      final trimmedKey = header.key.trim();
      if (header.isEnabled && trimmedKey.isNotEmpty) {
        map[trimmedKey] = header.value;
      }
    }
    return Map.unmodifiable(map);
  }

  RequestModel copyWith({
    String? id,
    String? name,
    bool clearName = false,
    HttpMethodType? method,
    String? url,
    List<HeaderModel>? headers,
    String? body,
    bool clearBody = false,
    DateTime? createdAt,
  }) {
    return RequestModel(
      id: id ?? this.id,
      name: clearName ? null : (name ?? this.name),
      method: method ?? this.method,
      url: url ?? this.url,
      headers: headers ?? this.headers,
      body: clearBody ? null : (body ?? this.body),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'method': method.label,
      'url': url,
      'headers': headers.map((h) => h.toJson()).toList(),
      'body': body,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, method, url, headers, body, createdAt];
}
