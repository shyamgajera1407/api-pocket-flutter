import 'package:api_pocket/core/constants/hive_boxes.dart';
import 'package:api_pocket/core/constants/storage_keys.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/hive_registrar.g.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Manages Hive CE initialization, adapter registration, and typed box access.
class HiveService {
  /// Initializes Hive CE for Flutter, registers all adapters, and opens boxes.
  static Future<void> init() async {
    await Hive.initFlutter();
    registerAdapters();
    await Future.wait([
      Hive.openBox<HistoryItem>(HiveBoxes.history),
      Hive.openBox<AppSettings>(HiveBoxes.settings),
    ]);
  }

  /// Registers all generated Hive CE TypeAdapters.
  static void registerAdapters() {
    Hive.registerAdapters();
  }

  /// Typed box storing persisted request history items.
  Box<HistoryItem> get historyBox => Hive.box<HistoryItem>(HiveBoxes.history);

  /// Typed box storing application settings.
  Box<AppSettings> get settingsBox => Hive.box<AppSettings>(HiveBoxes.settings);

  /// Opens (or returns if already open) a typed Hive box.
  Future<Box<T>> openBox<T>(String boxName) async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<T>(boxName);
    }
    return Hive.openBox<T>(boxName);
  }

  /// Reads persisted [AppSettings], falling back to defaults when unset.
  AppSettings getAppSettings() {
    return settingsBox.get(StorageKeys.appSettings) ?? const AppSettings();
  }

  /// Persists updated [AppSettings].
  Future<void> saveAppSettings(AppSettings settings) async {
    await settingsBox.put(StorageKeys.appSettings, settings);
  }

  /// Reads the persisted [ThemeMode], defaulting to [ThemeMode.light].
  ThemeMode getThemeMode() => getAppSettings().themeModeValue;

  /// Persists the selected [ThemeMode] into [AppSettings].
  Future<void> saveThemeMode(ThemeMode mode) async {
    final updated = getAppSettings().copyWith(
      themeMode: AppSettings.themeModeToString(mode),
    );
    await saveAppSettings(updated);
  }

  /// Closes all open Hive boxes.
  Future<void> closeAll() async {
    await Hive.close();
  }
}
