import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHiveService extends Mock implements HiveService {}

void main() {
  late MockHiveService hiveService;

  setUpAll(() {
    registerFallbackValue(ThemeMode.light);
  });

  setUp(() {
    hiveService = MockHiveService();
    when(() => hiveService.saveThemeMode(any())).thenAnswer((_) async {});
  });

  group('ThemeCubit', () {
    test('initial state is ThemeInitial with ThemeMode.light', () {
      final cubit = ThemeCubit(hiveService);
      addTearDown(cubit.close);

      expect(cubit.state, const ThemeInitial());
      expect(cubit.state.themeMode, ThemeMode.light);
    });

    test('loadTheme restores saved ThemeMode from HiveService', () {
      when(() => hiveService.getThemeMode()).thenReturn(ThemeMode.dark);

      final cubit = ThemeCubit(hiveService);
      addTearDown(cubit.close);

      cubit.loadTheme();

      expect(cubit.state, const ThemeLoaded(ThemeMode.dark));
    });

    test('loadTheme falls back safely to ThemeMode.light on error', () {
      when(() => hiveService.getThemeMode())
          .thenThrow(Exception('Corrupt box'));

      final cubit = ThemeCubit(hiveService);
      addTearDown(cubit.close);

      cubit.loadTheme();

      expect(cubit.state, const ThemeLoaded(ThemeMode.light));
    });

    test(
      'setThemeMode updates state and persists light or dark via HiveService',
      () async {
        final cubit = ThemeCubit(hiveService);
        addTearDown(cubit.close);

        await cubit.setThemeMode(ThemeMode.dark);

        expect(cubit.state, const ThemeLoaded(ThemeMode.dark));
        verify(() => hiveService.saveThemeMode(ThemeMode.dark)).called(1);

        await cubit.setThemeMode(ThemeMode.system);

        expect(cubit.state, const ThemeLoaded(ThemeMode.light));
        verify(() => hiveService.saveThemeMode(ThemeMode.light)).called(1);
      },
    );

    test(
      'toggleTheme switches strictly between light and dark modes',
      () async {
        final cubit = ThemeCubit(hiveService);
        addTearDown(cubit.close);

        await cubit.toggleTheme();
        expect(cubit.state.themeMode, ThemeMode.dark);

        await cubit.toggleTheme();
        expect(cubit.state.themeMode, ThemeMode.light);
      },
    );
  });
}
