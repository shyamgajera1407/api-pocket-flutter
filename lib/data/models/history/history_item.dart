import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive_ce.dart';

part 'history_item.g.dart';

/// Immutable record of an executed request and its response or failure message.
///
/// Hive typeId: 4 (stable field indexes: 0=id, 1=request, 2=response,
/// 3=errorMessage, 4=createdAt, 5=isFavorite).
@HiveType(typeId: 4)
class HistoryItem extends Equatable {
  const HistoryItem({
    required this.id,
    required this.request,
    this.response,
    this.errorMessage,
    required this.createdAt,
    this.isFavorite = false,
  });

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    final rawResponse = json['response'] as Map<String, dynamic>?;
    return HistoryItem(
      id: json['id'] as String? ?? '',
      request: RequestModel.fromJson(
        json['request'] as Map<String, dynamic>? ?? const {},
      ),
      response: rawResponse != null
          ? ResponseModel.fromJson(rawResponse)
          : null,
      errorMessage: json['errorMessage'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  @HiveField(0)
  final String id;

  @HiveField(1)
  final RequestModel request;

  @HiveField(2)
  final ResponseModel? response;

  @HiveField(3)
  final String? errorMessage;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5, defaultValue: false)
  final bool isFavorite;

  bool get hasError => errorMessage != null && errorMessage!.isNotEmpty;

  bool get isSuccess => response?.isSuccess ?? false;

  HistoryItem copyWith({
    String? id,
    RequestModel? request,
    ResponseModel? response,
    bool clearResponse = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    DateTime? createdAt,
    bool? isFavorite,
  }) {
    return HistoryItem(
      id: id ?? this.id,
      request: request ?? this.request,
      response: clearResponse ? null : (response ?? this.response),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      createdAt: createdAt ?? this.createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request': request.toJson(),
      'response': response?.toJson(),
      'errorMessage': errorMessage,
      'createdAt': createdAt.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  @override
  List<Object?> get props => [
    id,
    request,
    response,
    errorMessage,
    createdAt,
    isFavorite,
  ];
}
