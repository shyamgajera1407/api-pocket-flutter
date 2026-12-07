import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Immutable theme state backed by [Equatable].
sealed class ThemeState extends Equatable {
  const ThemeState(this.themeMode);

  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

/// Initial state before reading the persisted theme preference.
final class ThemeInitial extends ThemeState {
  const ThemeInitial() : super(ThemeMode.light);
}

/// Active theme state once loaded or updated.
final class ThemeLoaded extends ThemeState {
  const ThemeLoaded(super.themeMode);
}

/// ViewModel managing the app's [ThemeMode] and persisting changes in Hive.
class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._hiveService) : super(const ThemeInitial());

  final HiveService _hiveService;

  ThemeMode _normalizeThemeMode(ThemeMode mode) {
    return mode == ThemeMode.dark ? ThemeMode.dark : ThemeMode.light;
  }

  /// Loads the saved theme mode from Hive, falling back safely to light mode
  /// if stored preferences are missing or unreadable.
  void loadTheme() {
    try {
      final savedMode = _hiveService.getThemeMode();
      emit(ThemeLoaded(_normalizeThemeMode(savedMode)));
    } catch (_) {
      emit(const ThemeLoaded(ThemeMode.light));
    }
  }

  /// Updates and persists a specific [ThemeMode] (light or dark).
  Future<void> setThemeMode(ThemeMode mode) async {
    final normalized = _normalizeThemeMode(mode);
    emit(ThemeLoaded(normalized));
    await _hiveService.saveThemeMode(normalized);
  }

  /// Toggles between light and dark theme modes and persists the result.
  Future<void> toggleTheme() async {
    final nextMode = state.themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(nextMode);
  }
}
