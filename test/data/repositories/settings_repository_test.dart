import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/core/storage/secure_storage_service.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHiveService extends Mock implements HiveService {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockHiveService hiveService;
  late MockSecureStorageService secureStorageService;
  late SettingsRepository repository;

  setUpAll(() {
    registerFallbackValue(const AppSettings());
    registerFallbackValue(ThemeMode.light);
  });

  setUp(() {
    hiveService = MockHiveService();
    secureStorageService = MockSecureStorageService();
    repository = SettingsRepository(
      hiveService: hiveService,
      secureStorageService: secureStorageService,
    );
  });

  group('SettingsRepository', () {
    test(
      'getSettings and updateSettings read and persist AppSettings',
      () async {
        const saved = AppSettings(themeMode: 'dark', maskTokenInHistory: false);
        when(() => hiveService.getAppSettings()).thenReturn(saved);
        when(() => hiveService.saveAppSettings(any())).thenAnswer((_) async {});

        final readResult = repository.getSettings();
        expect((readResult as Success<AppSettings>).data, saved);

        final updateResult = await repository.updateSettings(saved);
        expect((updateResult as Success<AppSettings>).data, saved);
        verify(() => hiveService.saveAppSettings(saved)).called(1);
      },
    );

    test(
      'setThemeMode and getThemeMode persist ThemeMode in HiveService',
      () async {
        when(() => hiveService.getThemeMode()).thenReturn(ThemeMode.system);
        when(() => hiveService.saveThemeMode(any())).thenAnswer((_) async {});

        final mode = repository.getThemeMode();
        expect((mode as Success<ThemeMode>).data, ThemeMode.system);

        final updated = await repository.setThemeMode(ThemeMode.dark);
        expect((updated as Success<ThemeMode>).data, ThemeMode.dark);
        verify(() => hiveService.saveThemeMode(ThemeMode.dark)).called(1);
      },
    );

    test(
      'resetSettings saves default AppSettings without touching secure storage',
      () async {
        when(() => hiveService.saveAppSettings(any())).thenAnswer((_) async {});

        final result = await repository.resetSettings();

        expect((result as Success<AppSettings>).data, const AppSettings());
        verify(() => hiveService.saveAppSettings(const AppSettings()))
            .called(1);
        verifyZeroInteractions(secureStorageService);
      },
    );

    test('saveToken, readToken, hasToken, and deleteToken use SecureStorageService', () async {
      const dummyToken = 'test-placeholder-token';
      when(() => secureStorageService.saveAccessToken(dummyToken))
          .thenAnswer((_) async {});
      when(() => secureStorageService.readAccessToken())
          .thenAnswer((_) async => dummyToken);
      when(() => secureStorageService.hasAccessToken())
          .thenAnswer((_) async => true);
      when(() => secureStorageService.deleteAccessToken())
          .thenAnswer((_) async {});

      expect(await repository.saveToken(dummyToken), isA<Success<void>>());
      expect(
        (await repository.readToken() as Success<String?>).data,
        dummyToken,
      );
      expect((await repository.hasToken() as Success<bool>).data, isTrue);
      expect(await repository.deleteToken(), isA<Success<void>>());

      verify(() => secureStorageService.saveAccessToken(dummyToken)).called(1);
      verify(() => secureStorageService.deleteAccessToken()).called(1);
      verifyZeroInteractions(hiveService);
    });

    test('maps storage exceptions to Failure results', () async {
      when(() => hiveService.getAppSettings())
          .thenThrow(Exception('Hive error'));
      when(() => secureStorageService.hasAccessToken())
          .thenThrow(Exception('Keychain error'));
      when(() => hiveService.saveAppSettings(any()))
          .thenThrow(Exception('Write error'));

      expect(repository.getSettings(), isA<Failure<AppSettings>>());
      expect(await repository.hasToken(), isA<Failure<bool>>());
      expect(await repository.resetSettings(), isA<Failure<AppSettings>>());
    });

    test('getTokens, saveNamedToken, setActiveToken, and deleteTokenById manage multi-token storage', () async {
      var entries = <Map<String, dynamic>>[];
      when(() => secureStorageService.readTokenEntries())
          .thenAnswer((_) async => entries);
      when(() => secureStorageService.writeTokenEntries(any())).thenAnswer((
        invocation,
      ) async {
        entries =
            (invocation.positionalArguments.first as List<Map<String, dynamic>>)
                .toList();
      });

      final savedFirst = await repository.saveNamedToken(
        title: 'Production',
        token: 'prod-token-1234',
      );
      final firstList = (savedFirst as Success).data;
      expect(firstList.length, 1);
      expect(firstList.first.title, 'Production');
      expect(firstList.first.isActive, isTrue);

      final savedSecond = await repository.saveNamedToken(
        title: 'Staging',
        token: 'stage-token-5678',
      );
      final secondList = (savedSecond as Success).data;
      expect(secondList.length, 2);
      expect(secondList.first.title, 'Staging');
      expect(secondList.first.isActive, isTrue);
      expect(secondList.last.isActive, isFalse);

      final reactivated = await repository.setActiveToken(firstList.first.id);
      final reactivatedList = (reactivated as Success).data;
      expect(
        reactivatedList.firstWhere((t) => t.title == 'Production').isActive,
        isTrue,
      );
      expect(
        reactivatedList.firstWhere((t) => t.title == 'Staging').isActive,
        isFalse,
      );

      final afterDelete = await repository.deleteTokenById(firstList.first.id);
      final remaining = (afterDelete as Success).data;
      expect(remaining.length, 1);
      expect(remaining.first.title, 'Staging');
      expect(remaining.first.isActive, isTrue);
    });
  });
}
