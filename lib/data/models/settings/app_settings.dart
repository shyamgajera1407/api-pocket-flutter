import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive_ce.dart';

part 'app_settings.g.dart';

/// Immutable user preferences persisted in Hive.
///
/// Access tokens are never stored here; they live exclusively in secure storage.
///
/// Hive typeId: 5 (stable field indexes: 0=themeMode, 1=requestTimeoutSeconds,
/// 2=maskTokenInHistory, 3=maxHistoryItems).
@HiveType(typeId: 5)
class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = 'light',
    this.requestTimeoutSeconds = 30,
    this.maskTokenInHistory = true,
    this.maxHistoryItems = 100,
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: json['themeMode'] as String? ?? 'light',
      requestTimeoutSeconds: json['requestTimeoutSeconds'] as int? ?? 30,
      maskTokenInHistory: json['maskTokenInHistory'] as bool? ?? true,
      maxHistoryItems: json['maxHistoryItems'] as int? ?? 100,
    );
  }

  @HiveField(0, defaultValue: 'light')
  final String themeMode;

  @HiveField(1, defaultValue: 30)
  final int requestTimeoutSeconds;

  @HiveField(2, defaultValue: true)
  final bool maskTokenInHistory;

  @HiveField(3, defaultValue: 100)
  final int maxHistoryItems;

  /// Converts stored [themeMode] string into Flutter's [ThemeMode].
  ///
  /// Only light and dark modes are supported; any unknown or legacy value
  /// falls back to [ThemeMode.light].
  ThemeMode get themeModeValue {
    return switch (themeMode) {
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
  }

  /// Converts a [ThemeMode] enum into its persisted string representation.
  static String themeModeToString(ThemeMode mode) {
    return mode == ThemeMode.dark ? 'dark' : 'light';
  }

  AppSettings copyWith({
    String? themeMode,
    int? requestTimeoutSeconds,
    bool? maskTokenInHistory,
    int? maxHistoryItems,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      requestTimeoutSeconds:
          requestTimeoutSeconds ?? this.requestTimeoutSeconds,
      maskTokenInHistory: maskTokenInHistory ?? this.maskTokenInHistory,
      maxHistoryItems: maxHistoryItems ?? this.maxHistoryItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode,
      'requestTimeoutSeconds': requestTimeoutSeconds,
      'maskTokenInHistory': maskTokenInHistory,
      'maxHistoryItems': maxHistoryItems,
    };
  }

  @override
  List<Object?> get props => [
    themeMode,
    requestTimeoutSeconds,
    maskTokenInHistory,
    maxHistoryItems,
  ];
}
