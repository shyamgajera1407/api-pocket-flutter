import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:equatable/equatable.dart';

import '../model/history_filter.dart';

/// Lifecycle states for the Request History screen.
enum HistoryStatus { initial, loading, loaded, empty, error }

/// Immutable ViewModel state for [HistoryCubit].
class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.initial,
    this.allItems = const [],
    this.filteredItems = const [],
    this.groupedItems = const [],
    this.searchQuery = '',
    this.selectedFilter = HistoryMethodFilter.all,
    this.errorMessage,
  });

  final HistoryStatus status;
  final List<HistoryItem> allItems;
  final List<HistoryItem> filteredItems;
  final List<HistoryDateGroup> groupedItems;
  final String searchQuery;
  final HistoryMethodFilter selectedFilter;
  final String? errorMessage;

  /// True while history items are being loaded.
  bool get isLoading => status == HistoryStatus.loading;

  /// True when no saved history exists at all.
  bool get isEmpty => status == HistoryStatus.empty;

  /// True when loading or mutation failed.
  bool get hasError => status == HistoryStatus.error;

  /// True when a search query or HTTP method filter is active.
  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedFilter != HistoryMethodFilter.all;

  /// True when history exists, but active search/filter criteria match nothing.
  bool get isFilteredEmpty =>
      !isEmpty && filteredItems.isEmpty && hasActiveFilters;

  /// True when the Clear History action should be enabled.
  bool get canClearAll => allItems.isNotEmpty && !isLoading;

  HistoryState copyWith({
    HistoryStatus? status,
    List<HistoryItem>? allItems,
    List<HistoryItem>? filteredItems,
    List<HistoryDateGroup>? groupedItems,
    String? searchQuery,
    HistoryMethodFilter? selectedFilter,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HistoryState(
      status: status ?? this.status,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      groupedItems: groupedItems ?? this.groupedItems,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    allItems,
    filteredItems,
    groupedItems,
    searchQuery,
    selectedFilter,
    errorMessage,
  ];
}
