import 'package:hive_ce/hive_ce.dart';

part 'http_method_type.g.dart';

/// Hive typeId registry for API Pocket models (never reuse IDs or field indexes):
/// - 0: HttpMethodType
/// - 1: HeaderModel
/// - 2: RequestModel
/// - 3: ResponseModel
/// - 4: HistoryItem
/// - 5: AppSettings
@HiveType(typeId: 0)
enum HttpMethodType {
  @HiveField(0, defaultValue: true)
  get,

  @HiveField(1)
  post,

  @HiveField(2)
  put,

  @HiveField(3)
  delete;

  /// Uppercase HTTP verb label.
  String get label => name.toUpperCase();

  /// Whether this method typically carries a request body.
  bool get supportsBody =>
      this == HttpMethodType.post || this == HttpMethodType.put;

  /// Parses a case-insensitive method string, defaulting to [HttpMethodType.get].
  static HttpMethodType fromString(String value) {
    return switch (value.trim().toUpperCase()) {
      'POST' => HttpMethodType.post,
      'PUT' => HttpMethodType.put,
      'DELETE' => HttpMethodType.delete,
      _ => HttpMethodType.get,
    };
  }
}
