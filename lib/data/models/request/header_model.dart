import 'package:equatable/equatable.dart';
import 'package:hive_ce/hive_ce.dart';

part 'header_model.g.dart';

/// Immutable HTTP header row persisted inside [RequestModel].
///
/// Hive typeId: 1 (stable field indexes: 0=id, 1=key, 2=value, 3=isEnabled).
@HiveType(typeId: 1)
class HeaderModel extends Equatable {
  const HeaderModel({
    required this.id,
    required this.key,
    required this.value,
    this.isEnabled = true,
  });

  factory HeaderModel.fromJson(Map<String, dynamic> json) {
    return HeaderModel(
      id: json['id'] as String? ?? '',
      key: json['key'] as String? ?? '',
      value: json['value'] as String? ?? '',
      isEnabled: json['isEnabled'] as bool? ?? true,
    );
  }

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String key;

  @HiveField(2)
  final String value;

  @HiveField(3, defaultValue: true)
  final bool isEnabled;

  HeaderModel copyWith({
    String? id,
    String? key,
    String? value,
    bool? isEnabled,
  }) {
    return HeaderModel(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'key': key, 'value': value, 'isEnabled': isEnabled};
  }

  @override
  List<Object?> get props => [id, key, value, isEnabled];
}
