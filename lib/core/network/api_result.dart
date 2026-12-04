import 'package:equatable/equatable.dart';

/// Categorized failure reasons returned by repositories.
enum ApiFailureType {
  noInternet,
  timeout,
  invalidUrl,
  sslError,
  cancelled,
  unknown,
}

/// Sealed result wrapper separating domain success and failure outcomes.
sealed class ApiResult<T> extends Equatable {
  const ApiResult();

  /// Pattern-matches on [Success] and [Failure] states.
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure<T> failure) failure,
  }) {
    return switch (this) {
      Success<T>(data: final data) => success(data),
      Failure<T>() => failure(this as Failure<T>),
    };
  }
}

/// Successful operation result wrapping [data].
final class Success<T> extends ApiResult<T> {
  const Success(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

/// Failed operation result with a user-friendly [message], [type], and optional [statusCode].
final class Failure<T> extends ApiResult<T> {
  const Failure({required this.message, required this.type, this.statusCode});

  final String message;
  final ApiFailureType type;
  final int? statusCode;

  @override
  List<Object?> get props => [message, type, statusCode];
}
