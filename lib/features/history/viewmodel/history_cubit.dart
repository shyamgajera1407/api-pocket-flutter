import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/history_filter.dart';
import 'history_state.dart';

/// ViewModel managing history loading, search, HTTP method filtering,
/// single-item deletion, and clearing all history.
class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit({required this._historyRepository, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const HistoryState());

  final HistoryRepository _historyRepository;
  final DateTime Function() _clock;

  /// Loads persisted history entries from [HistoryRepository].
  Future<void> loadHistory() async {
    emit(state.copyWith(status: HistoryStatus.loading, clearError: true));

    final result = _historyRepository.getHistory();
    if (isClosed) return;

    switch (result) {
      case Success<List<HistoryItem>>(data: final items):
        _emitDerivedItems(
          allItems: items,
          searchQuery: state.searchQuery,
          selectedFilter: state.selectedFilter,
        );
      case Failure<List<HistoryItem>>(message: final message):
        emit(
          state.copyWith(
            status: HistoryStatus.error,
            errorMessage: message.isNotEmpty
                ? message
                : AppStrings.failedToLoadHistory,
          ),
        );
    }
  }

  /// Reloads history from local storage.
  Future<void> refresh() => loadHistory();

  /// Updates the search query and filters [HistoryState.allItems] in memory.
  void search(String query) {
    if (state.isLoading || state.hasError) {
      emit(state.copyWith(searchQuery: query));
      return;
    }

    _emitDerivedItems(
      allItems: state.allItems,
      searchQuery: query,
      selectedFilter: state.selectedFilter,
    );
  }

  /// Updates the active HTTP method filter and recomputes filtered results.
  void setFilter(HistoryMethodFilter filter) {
    if (state.isLoading || state.hasError) {
      emit(state.copyWith(selectedFilter: filter));
      return;
    }

    _emitDerivedItems(
      allItems: state.allItems,
      searchQuery: state.searchQuery,
      selectedFilter: filter,
    );
  }

  /// Resets active search query and HTTP method filter back to defaults.
  void clearFilters() {
    _emitDerivedItems(
      allItems: state.allItems,
      searchQuery: '',
      selectedFilter: HistoryMethodFilter.all,
    );
  }

  /// Deletes a single history item matching [id] and updates the visible list.
  Future<bool> deleteItem(String id) async {
    final result = await _historyRepository.delete(id);
    if (isClosed) return false;

    switch (result) {
      case Success<void>():
        final remaining = state.allItems
            .where((item) => item.id != id)
            .toList(growable: false);
        _emitDerivedItems(
          allItems: remaining,
          searchQuery: state.searchQuery,
          selectedFilter: state.selectedFilter,
        );
        return true;
      case Failure<void>(message: final message):
        emit(
          state.copyWith(status: HistoryStatus.error, errorMessage: message),
        );
        return false;
    }
  }

  /// Clears all saved request history entries.
  Future<bool> clearAll() async {
    final result = await _historyRepository.clearAll();
    if (isClosed) return false;

    switch (result) {
      case Success<void>():
        emit(const HistoryState(status: HistoryStatus.empty));
        return true;
      case Failure<void>(message: final message):
        emit(
          state.copyWith(status: HistoryStatus.error, errorMessage: message),
        );
        return false;
    }
  }

  void _emitDerivedItems({
    required List<HistoryItem> allItems,
    required String searchQuery,
    required HistoryMethodFilter selectedFilter,
  }) {
    final normalizedAll = List<HistoryItem>.unmodifiable(allItems);
    if (normalizedAll.isEmpty) {
      emit(
        state.copyWith(
          status: HistoryStatus.empty,
          allItems: const [],
          filteredItems: const [],
          groupedItems: const [],
          searchQuery: searchQuery,
          selectedFilter: selectedFilter,
          clearError: true,
        ),
      );
      return;
    }

    final filtered = _applyFilters(
      normalizedAll,
      query: searchQuery,
      filter: selectedFilter,
    );
    final grouped = HistoryDateGroup.group(filtered, now: _clock());

    emit(
      state.copyWith(
        status: HistoryStatus.loaded,
        allItems: normalizedAll,
        filteredItems: filtered,
        groupedItems: grouped,
        searchQuery: searchQuery,
        selectedFilter: selectedFilter,
        clearError: true,
      ),
    );
  }

  List<HistoryItem> _applyFilters(
    List<HistoryItem> items, {
    required String query,
    required HistoryMethodFilter filter,
  }) {
    final methodFilter = filter.methodType;
    final normalizedQuery = query.trim().toLowerCase();

    return items
        .where((item) {
          if (methodFilter != null && item.request.method != methodFilter) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }

          final urlMatch = item.request.url.toLowerCase().contains(
            normalizedQuery,
          );
          final methodMatch = item.request.method.label.toLowerCase().contains(
            normalizedQuery,
          );
          final nameMatch = (item.request.name ?? '').toLowerCase().contains(
            normalizedQuery,
          );
          final statusMatch =
              item.response?.statusCode.toString().contains(normalizedQuery) ??
              false;

          return urlMatch || methodMatch || nameMatch || statusMatch;
        })
        .toList(growable: false);
  }
}
