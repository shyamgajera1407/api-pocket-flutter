import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Lifecycle states for the Settings screen.
enum SettingsStatus { initial, loading, loaded, error }

/// Immutable ViewModel state for [SettingsCubit].
///
/// Never stores raw API token values; tracks only non-sensitive metadata
/// (whether a token exists, token count, and active token title).
class SettingsState extends Equatable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.settings = const AppSettings(),
    this.hasToken = false,
    this.tokenCount = 0,
    this.activeTokenTitle,
    this.isSubmitting = false,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final SettingsStatus status;
  final AppSettings settings;
  final bool hasToken;
  final int tokenCount;
  final String? activeTokenTitle;
  final bool isSubmitting;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;

  /// Active [ThemeMode] derived from persisted [settings].
  ThemeMode get themeMode => settings.themeModeValue;

  /// True when theme follows the device system preference.
  bool get followSystemTheme => themeMode == ThemeMode.system;

  /// True when Authorization headers are masked in saved history.
  bool get maskTokenInHistory => settings.maskTokenInHistory;

  /// True while settings are being loaded initially.
  bool get isLoading => status == SettingsStatus.loading;

  /// True when initial settings loading failed.
  bool get hasError => status == SettingsStatus.error;

  SettingsState copyWith({
    SettingsStatus? status,
    AppSettings? settings,
    bool? hasToken,
    int? tokenCount,
    String? activeTokenTitle,
    bool clearActiveTokenTitle = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      hasToken: hasToken ?? this.hasToken,
      tokenCount: tokenCount ?? this.tokenCount,
      activeTokenTitle: clearActiveTokenTitle
          ? null
          : (activeTokenTitle ?? this.activeTokenTitle),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
    );
  }

  @override
  List<Object?> get props => [
    status,
    settings,
    hasToken,
    tokenCount,
    activeTokenTitle,
    isSubmitting,
    errorMessage,
    feedbackMessage,
    feedbackIsError,
  ];
}
