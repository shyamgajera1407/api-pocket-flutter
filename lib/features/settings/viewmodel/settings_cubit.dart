import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'settings_state.dart';

/// ViewModel orchestrating app preferences, theme persistence, secure API
/// token management, and history clearing on the Settings screen.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._settingsRepository,
    required this._historyRepository,
  }) : super(const SettingsState());

  final SettingsRepository _settingsRepository;
  final HistoryRepository _historyRepository;

  /// Loads persisted [AppSettings] and checks non-sensitive token metadata.
  Future<void> loadSettings() async {
    emit(
      state.copyWith(
        status: SettingsStatus.loading,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final settingsResult = _settingsRepository.getSettings();
    final tokensMetadata = await _resolveTokenMetadata();
    if (isClosed) return;

    switch (settingsResult) {
      case Success<AppSettings>(data: final settings):
        emit(
          state.copyWith(
            status: SettingsStatus.loaded,
            settings: settings,
            hasToken: tokensMetadata.hasToken,
            tokenCount: tokensMetadata.count,
            activeTokenTitle: tokensMetadata.activeTitle,
            clearActiveTokenTitle: tokensMetadata.activeTitle == null,
            clearError: true,
          ),
        );
      case Failure<AppSettings>(message: final message):
        emit(
          state.copyWith(
            status: SettingsStatus.error,
            errorMessage: message.isNotEmpty
                ? message
                : AppStrings.failedToLoadSettings,
          ),
        );
    }
  }

  /// Reloads preferences and token status from repositories.
  Future<void> refresh() => loadSettings();

  /// Persists the selected [ThemeMode] (light or dark) via [SettingsRepository].
  Future<bool> setThemeMode(ThemeMode mode) async {
    final normalized = mode == ThemeMode.dark
        ? ThemeMode.dark
        : ThemeMode.light;
    final result = await _settingsRepository.setThemeMode(normalized);
    if (isClosed) return false;

    switch (result) {
      case Success<ThemeMode>(data: final updatedMode):
        emit(
          state.copyWith(
            settings: state.settings.copyWith(
              themeMode: AppSettings.themeModeToString(updatedMode),
            ),
            clearFeedback: true,
          ),
        );
        return true;
      case Failure<ThemeMode>(message: final message):
        emit(state.copyWith(feedbackMessage: message, feedbackIsError: true));
        return false;
    }
  }

  /// Switches explicitly between Dark and Light appearance modes.
  Future<bool> setDarkMode(bool enabled) {
    return setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }

  /// Updates whether Authorization headers are masked when saved to history.
  Future<bool> setMaskTokenInHistory(bool enabled) async {
    final updated = state.settings.copyWith(maskTokenInHistory: enabled);
    final result = await _settingsRepository.updateSettings(updated);
    if (isClosed) return false;

    switch (result) {
      case Success<AppSettings>(data: final saved):
        emit(state.copyWith(settings: saved, clearFeedback: true));
        return true;
      case Failure<AppSettings>(message: final message):
        emit(state.copyWith(feedbackMessage: message, feedbackIsError: true));
        return false;
    }
  }

  /// Updates the HTTP request timeout duration in seconds.
  Future<bool> setRequestTimeoutSeconds(int seconds) async {
    if (seconds <= 0) return false;
    final updated = state.settings.copyWith(requestTimeoutSeconds: seconds);
    final result = await _settingsRepository.updateSettings(updated);
    if (isClosed) return false;

    switch (result) {
      case Success<AppSettings>(data: final saved):
        emit(state.copyWith(settings: saved, clearFeedback: true));
        return true;
      case Failure<AppSettings>(message: final message):
        emit(state.copyWith(feedbackMessage: message, feedbackIsError: true));
        return false;
    }
  }

  /// Validates and saves a titled API token in encrypted secure storage and
  /// marks it as the active token.
  Future<bool> saveNamedToken({
    required String title,
    required String token,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedToken = token.trim();
    if (trimmedTitle.isEmpty) {
      emit(
        state.copyWith(
          feedbackMessage: AppStrings.tokenTitleEmptyError,
          feedbackIsError: true,
        ),
      );
      return false;
    }
    if (trimmedToken.isEmpty) {
      emit(
        state.copyWith(
          feedbackMessage: AppStrings.tokenEmptyError,
          feedbackIsError: true,
        ),
      );
      return false;
    }

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await _settingsRepository.saveNamedToken(
      title: trimmedTitle,
      token: trimmedToken,
      setActive: true,
    );
    if (isClosed) return false;

    switch (result) {
      case Success<List<ApiTokenModel>>(data: final tokens):
        final active = _findActive(tokens);
        emit(
          state.copyWith(
            isSubmitting: false,
            hasToken: tokens.isNotEmpty,
            tokenCount: tokens.length,
            activeTokenTitle: active?.title,
            clearActiveTokenTitle: active == null,
            feedbackMessage: AppStrings.tokenSavedFeedback,
            feedbackIsError: false,
          ),
        );
        return true;
      case Failure<List<ApiTokenModel>>(message: final message):
        emit(
          state.copyWith(
            isSubmitting: false,
            feedbackMessage: message,
            feedbackIsError: true,
          ),
        );
        return false;
    }
  }

  /// Validates and stores [rawToken] directly in secure storage without keeping
  /// the secret value in ViewModel state.
  Future<bool> saveToken(String rawToken) async {
    final trimmed = rawToken.trim();
    if (trimmed.isEmpty) {
      emit(
        state.copyWith(
          feedbackMessage: AppStrings.tokenEmptyError,
          feedbackIsError: true,
        ),
      );
      return false;
    }

    final wasConfigured = state.hasToken;
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await _settingsRepository.saveToken(trimmed);
    if (isClosed) return false;

    switch (result) {
      case Success<void>():
        emit(
          state.copyWith(
            isSubmitting: false,
            hasToken: true,
            tokenCount: state.tokenCount > 0 ? state.tokenCount : 1,
            feedbackMessage: wasConfigured
                ? AppStrings.tokenUpdatedFeedback
                : AppStrings.tokenSavedFeedback,
            feedbackIsError: false,
          ),
        );
        return true;
      case Failure<void>(message: final message):
        emit(
          state.copyWith(
            isSubmitting: false,
            feedbackMessage: message,
            feedbackIsError: true,
          ),
        );
        return false;
    }
  }

  /// Removes only the active access token when multiple named tokens exist,
  /// or clears secure token storage when at most one token is saved.
  Future<bool> deleteToken() async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    List<ApiTokenModel>? currentTokens;
    try {
      final tokensResult = await _settingsRepository.getTokens();
      if (tokensResult is Success<List<ApiTokenModel>>) {
        currentTokens = tokensResult.data;
      }
    } catch (_) {
      // Fallback to deleteToken() when legacy mocks only stub deleteToken().
    }
    if (isClosed) return false;

    if (currentTokens != null && currentTokens.length > 1) {
      final active = _findActive(currentTokens);
      if (active != null) {
        final result = await _settingsRepository.deleteTokenById(active.id);
        if (isClosed) return false;

        switch (result) {
          case Success<List<ApiTokenModel>>(data: final remaining):
            final nextActive = _findActive(remaining);
            emit(
              state.copyWith(
                isSubmitting: false,
                hasToken: remaining.isNotEmpty,
                tokenCount: remaining.length,
                activeTokenTitle: nextActive?.title,
                clearActiveTokenTitle: nextActive == null,
                feedbackMessage: AppStrings.tokenRemovedFeedback,
                feedbackIsError: false,
              ),
            );
            return true;
          case Failure<List<ApiTokenModel>>(message: final message):
            emit(
              state.copyWith(
                isSubmitting: false,
                feedbackMessage: message,
                feedbackIsError: true,
              ),
            );
            return false;
        }
      }
    }

    final result = await _settingsRepository.deleteToken();
    if (isClosed) return false;

    switch (result) {
      case Success<void>():
        emit(
          state.copyWith(
            isSubmitting: false,
            hasToken: false,
            tokenCount: 0,
            clearActiveTokenTitle: true,
            feedbackMessage: AppStrings.tokenRemovedFeedback,
            feedbackIsError: false,
          ),
        );
        return true;
      case Failure<void>(message: final message):
        emit(
          state.copyWith(
            isSubmitting: false,
            feedbackMessage: message,
            feedbackIsError: true,
          ),
        );
        return false;
    }
  }

  /// Clears saved request history without modifying any stored API token.
  Future<bool> clearHistory() async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await _historyRepository.clearAll();
    if (isClosed) return false;

    switch (result) {
      case Success<void>():
        emit(
          state.copyWith(
            isSubmitting: false,
            feedbackMessage: AppStrings.historyClearedFeedback,
            feedbackIsError: false,
          ),
        );
        return true;
      case Failure<void>(message: final message):
        emit(
          state.copyWith(
            isSubmitting: false,
            feedbackMessage: message,
            feedbackIsError: true,
          ),
        );
        return false;
    }
  }

  /// Resets supported [AppSettings] preferences back to defaults without
  /// deleting secure tokens or saved request history.
  Future<bool> resetPreferences() async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await _settingsRepository.resetSettings();
    if (isClosed) return false;

    switch (result) {
      case Success<AppSettings>(data: final defaults):
        emit(
          state.copyWith(
            isSubmitting: false,
            settings: defaults,
            feedbackMessage: AppStrings.preferencesResetFeedback,
            feedbackIsError: false,
          ),
        );
        return true;
      case Failure<AppSettings>(message: final message):
        emit(
          state.copyWith(
            isSubmitting: false,
            feedbackMessage: message,
            feedbackIsError: true,
          ),
        );
        return false;
    }
  }

  /// Clears one-shot feedback after it has been displayed.
  void clearFeedback() {
    if (state.feedbackMessage == null) return;
    emit(state.copyWith(clearFeedback: true, feedbackIsError: false));
  }

  Future<({bool hasToken, int count, String? activeTitle})>
  _resolveTokenMetadata() async {
    try {
      final tokensResult = await _settingsRepository.getTokens();
      if (tokensResult is Success<List<ApiTokenModel>>) {
        final tokens = tokensResult.data;
        if (tokens.isNotEmpty) {
          final active = _findActive(tokens);
          return (
            hasToken: true,
            count: tokens.length,
            activeTitle: active?.title,
          );
        }
      }
    } catch (_) {
      // Fallback to hasToken when legacy mocks only stub hasToken().
    }

    final tokenResult = await _settingsRepository.hasToken();
    final hasToken = switch (tokenResult) {
      Success<bool>(data: final exists) => exists,
      Failure<bool>() => false,
    };
    return (hasToken: hasToken, count: hasToken ? 1 : 0, activeTitle: null);
  }

  static ApiTokenModel? _findActive(List<ApiTokenModel> tokens) {
    for (final token in tokens) {
      if (token.isActive) return token;
    }
    return tokens.isNotEmpty ? tokens.first : null;
  }
}
