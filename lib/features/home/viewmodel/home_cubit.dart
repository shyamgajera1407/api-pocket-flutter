import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_state.dart';

/// ViewModel loading and refreshing recent API requests for the Home screen.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required this._historyRepository}) : super(const HomeState());

  /// Maximum number of recent requests displayed on the Home dashboard.
  static const int maxRecentRequests = 5;

  final HistoryRepository _historyRepository;

  /// Loads recent requests from [HistoryRepository] and maps empty/error states.
  Future<void> loadRecentRequests() async {
    emit(state.copyWith(status: HomeStatus.loading, clearError: true));

    final result = _historyRepository.getHistory();
    if (isClosed) return;

    switch (result) {
      case Success<List<HistoryItem>>(data: final items):
        if (items.isEmpty) {
          emit(
            state.copyWith(
              status: HomeStatus.empty,
              recentRequests: const [],
              clearError: true,
            ),
          );
        } else {
          final latest = items.take(maxRecentRequests).toList(growable: false);
          emit(
            state.copyWith(
              status: HomeStatus.loaded,
              recentRequests: latest,
              clearError: true,
            ),
          );
        }
      case Failure<List<HistoryItem>>(message: final message):
        emit(
          state.copyWith(
            status: HomeStatus.error,
            errorMessage: message.isNotEmpty
                ? message
                : AppStrings.failedToLoadRecent,
          ),
        );
    }
  }

  /// Refreshes the recent requests list.
  Future<void> refresh() => loadRecentRequests();
}
