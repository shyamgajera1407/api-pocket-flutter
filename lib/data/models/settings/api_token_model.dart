import 'package:equatable/equatable.dart';

/// Immutable named API token stored exclusively in encrypted secure storage.
///
/// Never persisted in Hive, navigation arguments, or terminal logs.
class ApiTokenModel extends Equatable {
  const ApiTokenModel({
    required this.id,
    required this.title,
    required this.token,
    this.isActive = false,
    required this.createdAt,
  });

  factory ApiTokenModel.fromJson(Map<String, dynamic> json) {
    return ApiTokenModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      token: json['token'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String title;
  final String token;
  final bool isActive;
  final DateTime createdAt;

  /// Returns a masked Bearer preview keeping at most the trailing 4 characters
  /// visible for quick visual identification.
  String get maskedPreview {
    final trimmed = token.trim();
    if (trimmed.length <= 6) {
      return 'Bearer ••••••••';
    }
    final tail = trimmed.substring(trimmed.length - 4);
    return 'Bearer ••••••••$tail';
  }

  ApiTokenModel copyWith({
    String? id,
    String? title,
    String? token,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ApiTokenModel(
      id: id ?? this.id,
      title: title ?? this.title,
      token: token ?? this.token,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'token': token,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, title, token, isActive, createdAt];
}
