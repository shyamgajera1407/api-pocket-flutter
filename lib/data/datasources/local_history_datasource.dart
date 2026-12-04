import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:hive_ce/hive_ce.dart';

/// Local Hive CE datasource for CRUD operations on [HistoryItem] records.
class LocalHistoryDataSource {
  LocalHistoryDataSource(this._hiveService);

  final HiveService _hiveService;

  Box<HistoryItem> get _box => _hiveService.historyBox;

  /// Returns all history items sorted newest first.
  List<HistoryItem> getAll() {
    final items = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  /// Finds a single history item by [id], or returns null if missing.
  HistoryItem? getById(String id) {
    return _box.get(id);
  }

  /// Inserts [item] and enforces [maxItems] capacity.
  Future<void> add(HistoryItem item, {int maxItems = 100}) async {
    await _box.put(item.id, item);
    await enforceMaxCap(maxItems);
  }

  /// Updates an existing [item].
  Future<void> update(HistoryItem item) async {
    await _box.put(item.id, item);
  }

  /// Deletes a single history item by [id].
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  /// Removes all history items.
  Future<void> clearAll() async {
    await _box.clear();
  }

  /// Toggles favorite status for [id] and returns the updated item if found.
  Future<HistoryItem?> toggleFavorite(String id) async {
    final existing = _box.get(id);
    if (existing == null) return null;

    final updated = existing.copyWith(isFavorite: !existing.isFavorite);
    await _box.put(id, updated);
    return updated;
  }

  /// Removes oldest non-favorite items first until box size <= [maxItems].
  Future<void> enforceMaxCap(int maxItems) async {
    if (maxItems < 0 || _box.length <= maxItems) return;

    final nonFavorites = _box.values.where((item) => !item.isFavorite).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    for (final item in nonFavorites) {
      if (_box.length <= maxItems) break;
      await _box.delete(item.id);
    }

    // If favorites alone exceed the cap, evict oldest remaining entries.
    if (_box.length > maxItems) {
      final remaining = _box.values.toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      for (final item in remaining) {
        if (_box.length <= maxItems) break;
        await _box.delete(item.id);
      }
    }
  }
}
