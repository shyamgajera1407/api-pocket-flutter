import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:equatable/equatable.dart';

/// Lifecycle states for loading recent request history on the Home dashboard.
enum HomeStatus { initial, loading, loaded, empty, error }

/// Immutable ViewModel state for [HomeCubit].
class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.recentRequests = const [],
    this.errorMessage,
  });

  final HomeStatus status;
  final List<HistoryItem> recentRequests;
  final String? errorMessage;

  /// True while recent requests are being fetched from [HistoryRepository].
  bool get isLoading => status == HomeStatus.loading;

  /// True when history loaded successfully with zero saved entries.
  bool get isEmpty => status == HomeStatus.empty;

  /// True when loading recent requests failed.
  bool get hasError => status == HomeStatus.error;

  HomeState copyWith({
    HomeStatus? status,
    List<HistoryItem>? recentRequests,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      recentRequests: recentRequests ?? this.recentRequests,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, recentRequests, errorMessage];
}
