import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/settings/viewmodel/settings_cubit.dart';
import 'package:api_pocket/features/settings/viewmodel/settings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockHistoryRepository extends Mock implements HistoryRepository {}

void main() {
  late MockSettingsRepository settingsRepository;
  late MockHistoryRepository historyRepository;

  setUpAll(() {
    registerFallbackValue(const AppSettings());
    registerFallbackValue(ThemeMode.light);
  });

  setUp(() {
    settingsRepository = MockSettingsRepository();
    historyRepository = MockHistoryRepository();
  });

  SettingsCubit createCubit() => SettingsCubit(
    settingsRepository: settingsRepository,
    historyRepository: historyRepository,
  );

  group('SettingsCubit', () {
    test('initial state has expected defaults', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      expect(cubit.state.status, SettingsStatus.initial);
      expect(cubit.state.settings, const AppSettings());
      expect(cubit.state.themeMode, ThemeMode.light);
      expect(cubit.state.isDarkMode, isFalse);
      expect(cubit.state.hasToken, isFalse);
      expect(cubit.state.maskTokenInHistory, isTrue);
      expect(cubit.state.errorMessage, isNull);
    });

    test('loadSettings emits loading then loaded with preferences and token existence', () async {
      const saved = AppSettings(themeMode: 'dark', maskTokenInHistory: false);
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(saved));
      when(() => settingsRepository.hasToken())
          .thenAnswer((_) async => const Success(true));

      final cubit = createCubit();
      addTearDown(cubit.close);

      final emitted = <SettingsState>[];
      final sub = cubit.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      await cubit.loadSettings();

      expect(emitted.length, 2);
      expect(emitted.first.status, SettingsStatus.loading);
      expect(emitted.last.status, SettingsStatus.loaded);
      expect(emitted.last.settings, saved);
      expect(emitted.last.themeMode, ThemeMode.dark);
      expect(emitted.last.hasToken, isTrue);
      expect(emitted.last.maskTokenInHistory, isFalse);
    });

    test('loadSettings emits error on Failure and refresh recovers', () async {
      when(() => settingsRepository.getSettings()).thenReturn(
        const Failure(
          message: 'Failed to load settings.',
          type: ApiFailureType.unknown,
        ),
      );
      when(() => settingsRepository.hasToken())
          .thenAnswer((_) async => const Success(false));

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadSettings();

      expect(cubit.state.status, SettingsStatus.error);
      expect(cubit.state.errorMessage, 'Failed to load settings.');

      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));

      await cubit.refresh();

      expect(cubit.state.status, SettingsStatus.loaded);
      expect(cubit.state.errorMessage, isNull);
    });

    test(
      'setThemeMode and setDarkMode persist strictly light or dark ThemeMode',
      () async {
        when(() => settingsRepository.getSettings())
            .thenReturn(const Success(AppSettings()));
        when(() => settingsRepository.hasToken())
            .thenAnswer((_) async => const Success(false));
        when(() => settingsRepository.setThemeMode(any())).thenAnswer(
          (invocation) async =>
              Success(invocation.positionalArguments.first as ThemeMode),
        );

        final cubit = createCubit();
        addTearDown(cubit.close);
        await cubit.loadSettings();

        final darkSwitchOk = await cubit.setDarkMode(true);
        expect(darkSwitchOk, isTrue);
        expect(cubit.state.themeMode, ThemeMode.dark);
        expect(cubit.state.isDarkMode, isTrue);
        verify(() => settingsRepository.setThemeMode(ThemeMode.dark)).called(1);

        final lightSwitchOk = await cubit.setDarkMode(false);
        expect(lightSwitchOk, isTrue);
        expect(cubit.state.themeMode, ThemeMode.light);
        expect(cubit.state.isDarkMode, isFalse);
        verify(() => settingsRepository.setThemeMode(ThemeMode.light))
            .called(1);

        final sysNormalizedOk = await cubit.setThemeMode(ThemeMode.system);
        expect(sysNormalizedOk, isTrue);
        expect(cubit.state.themeMode, ThemeMode.light);
        verify(() => settingsRepository.setThemeMode(ThemeMode.light))
            .called(1);
      },
    );

    test(
      'setMaskTokenInHistory updates AppSettings via SettingsRepository',
      () async {
        when(() => settingsRepository.getSettings())
            .thenReturn(const Success(AppSettings()));
        when(() => settingsRepository.hasToken())
            .thenAnswer((_) async => const Success(false));
        when(() => settingsRepository.updateSettings(any())).thenAnswer(
          (invocation) async =>
              Success(invocation.positionalArguments.first as AppSettings),
        );

        final cubit = createCubit();
        addTearDown(cubit.close);
        await cubit.loadSettings();

        final ok = await cubit.setMaskTokenInHistory(false);
        expect(ok, isTrue);
        expect(cubit.state.maskTokenInHistory, isFalse);
      },
    );

    test('saveToken validates empty input, saves/updates securely, and deleteToken removes token', () async {
      const dummyToken = 'test-sample-token-123';
      const updatedToken = 'test-updated-token-456';

      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));
      when(() => settingsRepository.hasToken())
          .thenAnswer((_) async => const Success(false));
      when(() => settingsRepository.saveToken(any()))
          .thenAnswer((_) async => const Success(null));
      when(() => settingsRepository.deleteToken())
          .thenAnswer((_) async => const Success(null));

      final cubit = createCubit();
      addTearDown(cubit.close);
      await cubit.loadSettings();

      final emptyResult = await cubit.saveToken('   ');
      expect(emptyResult, isFalse);
      expect(cubit.state.feedbackMessage, AppStrings.tokenEmptyError);
      expect(cubit.state.feedbackIsError, isTrue);
      verifyNever(() => settingsRepository.saveToken(any()));

      final saveResult = await cubit.saveToken(' $dummyToken ');
      expect(saveResult, isTrue);
      expect(cubit.state.hasToken, isTrue);
      expect(cubit.state.feedbackMessage, AppStrings.tokenSavedFeedback);
      expect(cubit.state.feedbackIsError, isFalse);
      verify(() => settingsRepository.saveToken(dummyToken)).called(1);

      final updateResult = await cubit.saveToken(updatedToken);
      expect(updateResult, isTrue);
      expect(cubit.state.hasToken, isTrue);
      expect(cubit.state.feedbackMessage, AppStrings.tokenUpdatedFeedback);
      verify(() => settingsRepository.saveToken(updatedToken)).called(1);

      final deleteResult = await cubit.deleteToken();
      expect(deleteResult, isTrue);
      expect(cubit.state.hasToken, isFalse);
      expect(cubit.state.feedbackMessage, AppStrings.tokenRemovedFeedback);
      verify(() => settingsRepository.deleteToken()).called(1);
    });

    test('clearHistory clears only history and preserves API tokens', () async {
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));
      when(() => settingsRepository.hasToken())
          .thenAnswer((_) async => const Success(true));
      when(() => historyRepository.clearAll())
          .thenAnswer((_) async => const Success(null));

      final cubit = createCubit();
      addTearDown(cubit.close);
      await cubit.loadSettings();

      final ok = await cubit.clearHistory();
      expect(ok, isTrue);
      expect(cubit.state.hasToken, isTrue);
      expect(cubit.state.feedbackMessage, AppStrings.historyClearedFeedback);
      verify(() => historyRepository.clearAll()).called(1);
      verifyNever(() => settingsRepository.deleteToken());
    });

    test(
      'resetPreferences restores defaults without touching tokens or history',
      () async {
        when(() => settingsRepository.getSettings()).thenReturn(
          const Success(
            AppSettings(themeMode: 'dark', maskTokenInHistory: false),
          ),
        );
        when(() => settingsRepository.hasToken())
            .thenAnswer((_) async => const Success(true));
        when(() => settingsRepository.resetSettings())
            .thenAnswer((_) async => const Success(AppSettings()));

        final cubit = createCubit();
        addTearDown(cubit.close);
        await cubit.loadSettings();

        final ok = await cubit.resetPreferences();
        expect(ok, isTrue);
        expect(cubit.state.settings, const AppSettings());
        expect(cubit.state.themeMode, ThemeMode.light);
        expect(cubit.state.hasToken, isTrue);
        expect(
          cubit.state.feedbackMessage,
          AppStrings.preferencesResetFeedback,
        );
        verify(() => settingsRepository.resetSettings()).called(1);
        verifyNever(() => historyRepository.clearAll());
        verifyNever(() => settingsRepository.deleteToken());
      },
    );

    test('maps repository Failures to error feedback', () async {
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));
      when(() => settingsRepository.hasToken())
          .thenAnswer((_) async => const Success(false));
      when(() => settingsRepository.saveToken(any())).thenAnswer(
        (_) async => const Failure(
          message: 'Failed to save access token securely.',
          type: ApiFailureType.unknown,
        ),
      );
      when(() => historyRepository.clearAll()).thenAnswer(
        (_) async => const Failure(
          message: 'Failed to clear history.',
          type: ApiFailureType.unknown,
        ),
      );

      final cubit = createCubit();
      addTearDown(cubit.close);
      await cubit.loadSettings();

      expect(await cubit.saveToken('dummy-token'), isFalse);
      expect(cubit.state.feedbackIsError, isTrue);
      expect(
        cubit.state.feedbackMessage,
        'Failed to save access token securely.',
      );

      expect(await cubit.clearHistory(), isFalse);
      expect(cubit.state.feedbackIsError, isTrue);
      expect(cubit.state.feedbackMessage, 'Failed to clear history.');
    });

    test(
      'saveNamedToken validates title/token and updates active token metadata',
      () async {
        final token = ApiTokenModel(
          id: 'tok-1',
          title: 'Production',
          token: 'prod-token-9999',
          isActive: true,
          createdAt: DateTime(2026, 12, 4),
        );
        when(() => settingsRepository.getSettings())
            .thenReturn(const Success(AppSettings()));
        when(() => settingsRepository.hasToken())
            .thenAnswer((_) async => const Success(false));
        when(
          () => settingsRepository.saveNamedToken(
            title: 'Production',
            token: 'prod-token-9999',
            setActive: true,
          ),
        ).thenAnswer((_) async => Success([token]));

        final cubit = createCubit();
        addTearDown(cubit.close);
        await cubit.loadSettings();

        expect(await cubit.saveNamedToken(title: '   ', token: 'abc'), isFalse);
        expect(cubit.state.feedbackMessage, AppStrings.tokenTitleEmptyError);

        expect(await cubit.saveNamedToken(title: 'Dev', token: '  '), isFalse);
        expect(cubit.state.feedbackMessage, AppStrings.tokenEmptyError);

        final saved = await cubit.saveNamedToken(
          title: ' Production ',
          token: ' prod-token-9999 ',
        );
        expect(saved, isTrue);
        expect(cubit.state.hasToken, isTrue);
        expect(cubit.state.tokenCount, 1);
        expect(cubit.state.activeTokenTitle, 'Production');
        expect(cubit.state.feedbackMessage, AppStrings.tokenSavedFeedback);
      },
    );

    test(
      'deleteToken deletes only the active token when multiple tokens exist',
      () async {
        final token1 = ApiTokenModel(
          id: 'tok-1',
          title: 'Production',
          token: 'prod-token-1111',
          isActive: true,
          createdAt: DateTime(2026, 12, 4),
        );
        final token2 = ApiTokenModel(
          id: 'tok-2',
          title: 'Staging',
          token: 'stage-token-2222',
          isActive: false,
          createdAt: DateTime(2026, 12, 4),
        );

        when(() => settingsRepository.getSettings())
            .thenReturn(const Success(AppSettings()));
        when(() => settingsRepository.getTokens())
            .thenAnswer((_) async => Success([token1, token2]));
        when(
          () => settingsRepository.deleteTokenById('tok-1'),
        ).thenAnswer((_) async => Success([token2.copyWith(isActive: true)]));

        final cubit = createCubit();
        addTearDown(cubit.close);
        await cubit.loadSettings();

        final ok = await cubit.deleteToken();
        expect(ok, isTrue);
        expect(cubit.state.hasToken, isTrue);
        expect(cubit.state.tokenCount, 1);
        expect(cubit.state.activeTokenTitle, 'Staging');
        verify(() => settingsRepository.deleteTokenById('tok-1')).called(1);
        verifyNever(() => settingsRepository.deleteToken());
      },
    );

    test('setRequestTimeoutSeconds updates AppSettings timeout', () async {
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));
      when(() => settingsRepository.hasToken())
          .thenAnswer((_) async => const Success(false));
      when(() => settingsRepository.updateSettings(any())).thenAnswer(
        (invocation) async =>
            Success(invocation.positionalArguments.first as AppSettings),
      );

      final cubit = createCubit();
      addTearDown(cubit.close);
      await cubit.loadSettings();

      expect(await cubit.setRequestTimeoutSeconds(0), isFalse);
      expect(await cubit.setRequestTimeoutSeconds(60), isTrue);
      expect(cubit.state.settings.requestTimeoutSeconds, 60);
    });
  });
}
