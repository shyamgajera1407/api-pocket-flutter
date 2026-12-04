import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'api_tokens_state.dart';

/// ViewModel managing the list of saved titled API tokens stored in encrypted
/// secure storage.
class ApiTokensCubit extends Cubit<ApiTokensState> {
  ApiTokensCubit({required this._settingsRepository})
    : super(const ApiTokensState());

  final SettingsRepository _settingsRepository;

  /// Loads all saved tokens from secure storage.
  Future<void> loadTokens() async {
    emit(
      state.copyWith(
        status: ApiTokensStatus.loading,
        clearError: true,
        clearFeedback: true,
      ),
    );

    final result = await _settingsRepository.getTokens();
    if (isClosed) return;

    switch (result) {
      case Success<List<ApiTokenModel>>(data: final tokens):
        emit(
          state.copyWith(
            status: ApiTokensStatus.loaded,
            tokens: tokens,
            clearError: true,
          ),
        );
      case Failure<List<ApiTokenModel>>(message: final message):
        emit(
          state.copyWith(status: ApiTokensStatus.error, errorMessage: message),
        );
    }
  }

  /// Adds a new token or updates an existing token by [id].
  Future<bool> saveToken({
    String? id,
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
      id: id,
      title: trimmedTitle,
      token: trimmedToken,
      setActive: true,
    );
    if (isClosed) return false;

    switch (result) {
      case Success<List<ApiTokenModel>>(data: final updated):
        emit(
          state.copyWith(
            status: ApiTokensStatus.loaded,
            tokens: updated,
            isSubmitting: false,
            feedbackMessage: id != null
                ? AppStrings.tokenUpdatedFeedback
                : AppStrings.tokenSavedFeedback,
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

  /// Marks [id] as the active Bearer token used by Request Builder.
  Future<bool> setActiveToken(String id) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await _settingsRepository.setActiveToken(id);
    if (isClosed) return false;

    switch (result) {
      case Success<List<ApiTokenModel>>(data: final updated):
        emit(
          state.copyWith(
            tokens: updated,
            isSubmitting: false,
            feedbackMessage: AppStrings.tokenActivatedFeedback,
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

  /// Deletes the saved token matching [id].
  Future<bool> deleteToken(String id) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await _settingsRepository.deleteTokenById(id);
    if (isClosed) return false;

    switch (result) {
      case Success<List<ApiTokenModel>>(data: final updated):
        emit(
          state.copyWith(
            tokens: updated,
            isSubmitting: false,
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

  /// Clears one-shot feedback after it has been displayed.
  void clearFeedback() {
    if (state.feedbackMessage == null) return;
    emit(state.copyWith(clearFeedback: true, feedbackIsError: false));
  }
}
