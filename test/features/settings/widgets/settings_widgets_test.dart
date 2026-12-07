import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/core/theme/theme_cubit.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/home/home.dart';
import 'package:api_pocket/features/settings/settings.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';

class MockHiveService extends Mock implements HiveService {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockHistoryRepository extends Mock implements HistoryRepository {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(const AppSettings());
    registerFallbackValue(ThemeMode.light);
  });

  late MockHiveService hiveService;
  late MockSettingsRepository settingsRepository;
  late MockHistoryRepository historyRepository;
  late AppSettings storedSettings;
  late List<ApiTokenModel> storedTokens;

  setUp(() async {
    await sl.reset();
    hiveService = MockHiveService();
    settingsRepository = MockSettingsRepository();
    historyRepository = MockHistoryRepository();
    storedSettings = const AppSettings();
    storedTokens = [];

    when(() => hiveService.getThemeMode())
        .thenAnswer((_) => storedSettings.themeModeValue);
    when(() => hiveService.saveThemeMode(any())).thenAnswer((invocation) async {
      final mode = invocation.positionalArguments.first as ThemeMode;
      storedSettings = storedSettings.copyWith(
        themeMode: AppSettings.themeModeToString(mode),
      );
    });

    when(() => settingsRepository.getSettings())
        .thenAnswer((_) => Success(storedSettings));
    when(() => settingsRepository.setThemeMode(any()))
        .thenAnswer((invocation) async {
          final mode = invocation.positionalArguments.first as ThemeMode;
          storedSettings = storedSettings.copyWith(
            themeMode: AppSettings.themeModeToString(mode),
          );
          return Success(mode);
        });
    when(() => settingsRepository.updateSettings(any()))
        .thenAnswer((invocation) async {
          storedSettings = invocation.positionalArguments.first as AppSettings;
          return Success(storedSettings);
        });
    when(() => settingsRepository.resetSettings()).thenAnswer((_) async {
      storedSettings = const AppSettings();
      return Success(storedSettings);
    });
    when(() => settingsRepository.hasToken())
        .thenAnswer((_) async => Success(storedTokens.isNotEmpty));
    when(() => settingsRepository.getTokens())
        .thenAnswer((_) async => Success(storedTokens));
    when(
      () => settingsRepository.saveNamedToken(
        id: any(named: 'id'),
        title: any(named: 'title'),
        token: any(named: 'token'),
        setActive: any(named: 'setActive'),
      ),
    ).thenAnswer((invocation) async {
      final title = invocation.namedArguments[#title] as String;
      final token = invocation.namedArguments[#token] as String;
      final newEntry = ApiTokenModel(
        id: 'tok-${storedTokens.length + 1}',
        title: title,
        token: token,
        isActive: true,
        createdAt: DateTime(2026, 12, 4),
      );
      storedTokens = [
        newEntry,
        ...storedTokens.map((e) => e.copyWith(isActive: false)),
      ];
      return Success(storedTokens);
    });
    when(() => settingsRepository.setActiveToken(any()))
        .thenAnswer((invocation) async {
          final id = invocation.positionalArguments.first as String;
          storedTokens = storedTokens
              .map((e) => e.copyWith(isActive: e.id == id))
              .toList();
          return Success(storedTokens);
        });
    when(() => settingsRepository.deleteTokenById(any()))
        .thenAnswer((invocation) async {
          final id = invocation.positionalArguments.first as String;
          storedTokens = storedTokens.where((e) => e.id != id).toList();
          if (storedTokens.isNotEmpty && !storedTokens.any((e) => e.isActive)) {
            storedTokens[0] = storedTokens[0].copyWith(isActive: true);
          }
          return Success(storedTokens);
        });
    when(() => settingsRepository.deleteToken()).thenAnswer((_) async {
      storedTokens = [];
      return const Success(null);
    });

    when(() => historyRepository.getHistory())
        .thenReturn(const Success(<HistoryItem>[]));
    when(() => historyRepository.clearAll())
        .thenAnswer((_) async => const Success(null));

    sl
      ..registerFactory<ThemeCubit>(() => ThemeCubit(hiveService))
      ..registerFactory<HomeCubit>(
        () => HomeCubit(historyRepository: historyRepository),
      )
      ..registerFactory<SettingsCubit>(
        () => SettingsCubit(
          settingsRepository: settingsRepository,
          historyRepository: historyRepository,
        ),
      )
      ..registerFactory<ApiTokensCubit>(
        () => ApiTokensCubit(settingsRepository: settingsRepository),
      );
  });

  tearDown(() async {
    await sl.reset();
  });

  GoRouter buildTestRouter({String initialLocation = AppRoutes.settings}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
        GoRoute(
          path: AppRoutes.settings,
          builder: (_, _) => const SettingsPage(),
        ),
        GoRoute(
          path: AppRoutes.apiTokens,
          builder: (_, _) => const ApiTokensPage(),
        ),
        GoRoute(
          path: AppRoutes.appGuide,
          builder: (_, _) => const AppGuidePage(),
        ),
        GoRoute(
          path: AppRoutes.history,
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('History Destination'))),
        ),
        GoRoute(
          path: AppRoutes.requestBuilder,
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('Request Builder'))),
        ),
      ],
    );
  }

  Widget buildAppWithTheme({
    required ThemeCubit themeCubit,
    String initialLocation = AppRoutes.settings,
  }) {
    return BlocProvider<ThemeCubit>.value(
      value: themeCubit,
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeState.themeMode,
            routerConfig: buildTestRouter(initialLocation: initialLocation),
          );
        },
      ),
    );
  }

  group('SettingsPage', () {
    testWidgets(
      'renders all sections in light and dark themes at 320dp without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          final themeCubit = ThemeCubit(hiveService);
          addTearDown(themeCubit.close);
          await themeCubit.setThemeMode(mode);

          await tester.pumpWidget(buildAppWithTheme(themeCubit: themeCubit));
          await tester.pumpAndSettle();

          expect(find.text(AppStrings.settingsTitle), findsOneWidget);
          expect(find.text(AppStrings.settingsSubtitle), findsOneWidget);
          expect(find.text(AppStrings.appearanceSectionTitle), findsOneWidget);
          expect(find.text(AppStrings.darkModeTitle), findsOneWidget);
          expect(
            find.byKey(const ValueKey('appearance_system_theme_switch')),
            findsNothing,
          );
          expect(find.text(AppStrings.apiAuthSectionTitle), findsOneWidget);
          expect(find.byType(AppBottomNavigation), findsOneWidget);

          final tokenTitleCenter = tester.getCenter(
            find.text(AppStrings.apiTokenTitle),
          );
          final addTokenCenter = tester.getCenter(
            find.text(AppStrings.addTokenAction),
          );
          expect(addTokenCenter.dx, greaterThan(tokenTitleCenter.dx));
          expect((addTokenCenter.dy - tokenTitleCenter.dy).abs(), lessThan(24));

          // Long pressing the Bearer Access Token row activates down-to-top fill.
          final longPress = await tester.startGesture(tokenTitleCenter);
          await tester.pump(const Duration(milliseconds: 600));
          await tester.pump(const Duration(milliseconds: 120));
          expect(find.byType(FractionallySizedBox), findsOneWidget);
          await longPress.up();
          await tester.pumpAndSettle();

          await tester.scrollUntilVisible(
            find.text(AppStrings.aboutSectionTitle),
            200,
          );
          expect(find.text(AppStrings.aboutSectionTitle), findsOneWidget);
          expect(find.text(AppStrings.appName), findsNWidgets(2));
          expect(
            find.text(
              'v${AppStrings.appVersionValue} (${AppStrings.appBuildNumber})',
            ),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets('renders skeleton loading view and error retry view', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: SettingsLoadingView()),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.byKey(const ValueKey('settings_loading_skeleton')),
        findsOneWidget,
      );

      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SettingsErrorView(
              message: 'Failed to load settings.',
              onRetry: () => retried = true,
            ),
          ),
        ),
      );
      expect(find.text('Failed to load settings.'), findsOneWidget);
      await tester.tap(find.text(AppStrings.retryRequest));
      expect(retried, isTrue);
    });

    testWidgets(
      'navigates from Home to Settings, keeps bottom navigation visible, and updates ThemeCubit via Switches',
      (tester) async {
        final themeCubit = ThemeCubit(hiveService)..loadTheme();
        addTearDown(themeCubit.close);

        await tester.pumpWidget(
          buildAppWithTheme(
            themeCubit: themeCubit,
            initialLocation: AppRoutes.home,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.navSettings));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.settingsSubtitle), findsOneWidget);
        expect(find.byType(AppBottomNavigation), findsOneWidget);
        expect(themeCubit.state.themeMode, ThemeMode.light);

        await tester.tap(
          find.byKey(const ValueKey('appearance_dark_mode_switch')),
        );
        await tester.pumpAndSettle();
        expect(themeCubit.state.themeMode, ThemeMode.dark);
        verify(() => settingsRepository.setThemeMode(ThemeMode.dark)).called(1);

        await tester.tap(
          find.byKey(const ValueKey('appearance_dark_mode_switch')),
        );
        await tester.pumpAndSettle();
        expect(themeCubit.state.themeMode, ThemeMode.light);
        verify(() => settingsRepository.setThemeMode(ThemeMode.light))
            .called(1);
      },
    );

    testWidgets(
      'supports adding titled token via bottom sheet, navigating to View All Tokens, and deleting token',
      (tester) async {
        const dummyTitle = 'Production API';
        const dummyToken = 'sample-test-token-value';
        final themeCubit = ThemeCubit(hiveService)..loadTheme();
        addTearDown(themeCubit.close);

        await tester.pumpWidget(buildAppWithTheme(themeCubit: themeCubit));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.tokenNotConfiguredStatus), findsOneWidget);
        expect(find.text(AppStrings.addTokenAction), findsOneWidget);

        // Open bottom sheet and validate empty submission.
        await tester.tap(find.text(AppStrings.addTokenAction));
        await tester.pumpAndSettle();
        expect(find.byType(TokenInputBottomSheet), findsOneWidget);

        await tester.tap(find.text(AppStrings.saveAction));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.tokenTitleEmptyError), findsOneWidget);
        expect(find.text(AppStrings.tokenEmptyError), findsOneWidget);

        // Toggle password visibility and enter title + token.
        final tokenFieldBefore = tester.widget<TextField>(
          find.byKey(const ValueKey('token_value_field')),
        );
        expect(tokenFieldBefore.obscureText, isTrue);

        await tester.tap(find.byIcon(EvaIcons.eyeOutline));
        await tester.pumpAndSettle();
        final tokenFieldAfter = tester.widget<TextField>(
          find.byKey(const ValueKey('token_value_field')),
        );
        expect(tokenFieldAfter.obscureText, isFalse);

        await tester.enterText(
          find.byKey(const ValueKey('token_title_field')),
          dummyTitle,
        );
        await tester.enterText(
          find.byKey(const ValueKey('token_value_field')),
          dummyToken,
        );
        await tester.tap(find.text(AppStrings.saveAction));
        await tester.pumpAndSettle();

        verify(
          () => settingsRepository.saveNamedToken(
            title: dummyTitle,
            token: dummyToken,
            setActive: true,
          ),
        ).called(1);
        expect(find.text(dummyTitle), findsOneWidget);
        expect(find.text(AppStrings.tokenConfiguredStatus), findsOneWidget);
        expect(find.text(AppStrings.maskedTokenPreview), findsOneWidget);
        expect(find.text(dummyToken), findsNothing);
        expect(find.byKey(const ValueKey('app_top_message')), findsOneWidget);

        // Open View All Tokens screen and open Add Token bottom sheet from AppBar.
        await tester.tap(find.text(AppStrings.viewAllTokensAction));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.savedTokensTitle), findsOneWidget);
        expect(find.text(dummyTitle), findsOneWidget);

        await tester.tap(find.byTooltip(AppStrings.addTokenAction));
        await tester.pumpAndSettle();
        expect(find.byType(TokenInputBottomSheet), findsOneWidget);
        await tester.tap(find.text(AppStrings.cancelAction));
        await tester.pumpAndSettle();

        // Pop back to Settings and confirm removal requires confirmation.
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.removeTokenAction));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.deleteTokenTitle), findsOneWidget);
        await tester.tap(find.text(AppStrings.cancelAction));
        await tester.pumpAndSettle();
        verifyNever(() => settingsRepository.deleteToken());
        expect(find.text(AppStrings.tokenConfiguredStatus), findsOneWidget);

        // Confirm removal deletes token.
        await tester.tap(find.text(AppStrings.removeTokenAction));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.removeAction));
        await tester.pumpAndSettle();
        verify(() => settingsRepository.deleteToken()).called(1);
        expect(find.text(AppStrings.tokenNotConfiguredStatus), findsOneWidget);
      },
    );

    testWidgets(
      'confirms Clear Request History without deleting token and resets preferences',
      (tester) async {
        storedTokens = [
          ApiTokenModel(
            id: 'tok-1',
            title: 'Production',
            token: 'sample-token-1234',
            isActive: true,
            createdAt: DateTime(2026, 12, 4),
          ),
        ];
        storedSettings = const AppSettings(themeMode: 'dark');
        final themeCubit = ThemeCubit(hiveService)..loadTheme();
        addTearDown(themeCubit.close);

        await tester.pumpWidget(buildAppWithTheme(themeCubit: themeCubit));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text(AppStrings.resetPreferencesTitle),
          200,
        );

        await tester.tap(find.text(AppStrings.clearRequestHistoryTitle));
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings.clearHistorySettingsMessage),
          findsOneWidget,
        );
        await tester.tap(find.text(AppStrings.clearAction));
        await tester.pumpAndSettle();

        verify(() => historyRepository.clearAll()).called(1);
        verifyNever(() => settingsRepository.deleteToken());

        await tester.tap(find.text(AppStrings.resetPreferencesTitle));
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings.resetPreferencesDialogTitle),
          findsOneWidget,
        );
        await tester.tap(find.text(AppStrings.resetAction));
        await tester.pumpAndSettle();

        verify(() => settingsRepository.resetSettings()).called(1);
        expect(themeCubit.state.themeMode, ThemeMode.light);
      },
    );

    testWidgets(
      'opens Setup & Usage Guide from Settings and renders all 6 steps in light and dark themes at 320dp',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          final themeCubit = ThemeCubit(hiveService)..loadTheme();
          addTearDown(themeCubit.close);
          await themeCubit.setThemeMode(mode);

          await tester.pumpWidget(buildAppWithTheme(themeCubit: themeCubit));
          await tester.pumpAndSettle();

          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('settings_app_guide_tile')),
            200,
          );
          expect(find.text(AppStrings.appGuideTileTitle), findsOneWidget);

          await tester.tap(
            find.byKey(const ValueKey('settings_app_guide_tile')),
          );
          await tester.pumpAndSettle();

          expect(find.text(AppStrings.appGuidePageTitle), findsOneWidget);
          expect(find.text(AppStrings.guideStep1Title), findsOneWidget);

          await tester.scrollUntilVisible(
            find.text(AppStrings.guideStep6Title),
            200,
          );
          expect(find.text(AppStrings.guideStep6Title), findsOneWidget);
        }
      },
    );
  });
}
