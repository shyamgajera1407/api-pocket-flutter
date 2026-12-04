import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:equatable/equatable.dart';

/// Lifecycle states for the Saved API Tokens screen.
enum ApiTokensStatus { initial, loading, loaded, error }

/// Immutable ViewModel state for [ApiTokensCubit].
class ApiTokensState extends Equatable {
  const ApiTokensState({
    this.status = ApiTokensStatus.initial,
    this.tokens = const [],
    this.isSubmitting = false,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final ApiTokensStatus status;
  final List<ApiTokenModel> tokens;
  final bool isSubmitting;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;

  bool get isLoading => status == ApiTokensStatus.loading;

  bool get hasError => status == ApiTokensStatus.error;

  bool get isEmpty => status == ApiTokensStatus.loaded && tokens.isEmpty;

  ApiTokensState copyWith({
    ApiTokensStatus? status,
    List<ApiTokenModel>? tokens,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
  }) {
    return ApiTokensState(
      status: status ?? this.status,
      tokens: tokens ?? this.tokens,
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
    tokens,
    isSubmitting,
    errorMessage,
    feedbackMessage,
    feedbackIsError,
  ];
}
