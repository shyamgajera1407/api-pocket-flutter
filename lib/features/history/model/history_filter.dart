import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

/// Filter options for narrowing Request History by HTTP verb.
enum HistoryMethodFilter {
  all,
  get,
  post,
  put,
  delete;

  /// Human-readable filter chip label.
  String get label {
    return switch (this) {
      HistoryMethodFilter.all => AppStrings.filterAll,
      HistoryMethodFilter.get => HttpMethodType.get.label,
      HistoryMethodFilter.post => HttpMethodType.post.label,
      HistoryMethodFilter.put => HttpMethodType.put.label,
      HistoryMethodFilter.delete => HttpMethodType.delete.label,
    };
  }

  /// Matching [HttpMethodType], or null when [all] is selected.
  HttpMethodType? get methodType {
    return switch (this) {
      HistoryMethodFilter.all => null,
      HistoryMethodFilter.get => HttpMethodType.get,
      HistoryMethodFilter.post => HttpMethodType.post,
      HistoryMethodFilter.put => HttpMethodType.put,
      HistoryMethodFilter.delete => HttpMethodType.delete,
    };
  }
}

/// Logical date bucket grouping [HistoryItem] entries for display.
class HistoryDateGroup extends Equatable {
  const HistoryDateGroup({required this.label, required this.items});

  final String label;
  final List<HistoryItem> items;

  /// Groups [items] by calendar day (`Today`, `Yesterday`, or formatted date)
  /// while preserving their existing order.
  static List<HistoryDateGroup> group(
    List<HistoryItem> items, {
    DateTime? now,
  }) {
    if (items.isEmpty) return const [];

    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateFormatter = DateFormat.yMMMd();

    final buckets = <String, List<HistoryItem>>{};
    for (final item in items) {
      final created = item.createdAt;
      final itemDay = DateTime(created.year, created.month, created.day);

      final String label;
      if (itemDay == today) {
        label = AppStrings.todayLabel;
      } else if (itemDay == yesterday) {
        label = AppStrings.yesterdayLabel;
      } else {
        label = dateFormatter.format(itemDay);
      }

      buckets.putIfAbsent(label, () => <HistoryItem>[]).add(item);
    }

    return buckets.entries
        .map(
          (entry) => HistoryDateGroup(
            label: entry.key,
            items: List<HistoryItem>.unmodifiable(entry.value),
          ),
        )
        .toList(growable: false);
  }

  @override
  List<Object?> get props => [label, items];
}
