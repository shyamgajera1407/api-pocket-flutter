import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/home/home.dart';
import 'package:api_pocket/features/request_builder/request_builder.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';

class MockHistoryRepository extends Mock implements HistoryRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  late MockHistoryRepository historyRepository;
  late MockSettingsRepository settingsRepository;

  final sampleItem = HistoryItem(
    id: 'h-1',
    request: RequestModel(
      id: 'req-1',
      method: HttpMethodType.put,
      url: 'https://api.example.com/v1/profile',
      createdAt: DateTime(2026, 12, 4, 10, 0),
    ),
    response: ResponseModel(
      statusCode: 200,
      statusMessage: 'OK',
      body: '{"ok":true}',
      durationMs: 55,
      sizeBytes: 11,
      receivedAt: DateTime(2026, 12, 4, 10, 0),
    ),
    createdAt: DateTime(2026, 12, 4, 10, 0),
  );

  setUp(() async {
    await sl.reset();
    historyRepository = MockHistoryRepository();
    settingsRepository = MockSettingsRepository();

    when(() => settingsRepository.readToken())
        .thenAnswer((_) async => const Success<String?>(null));
    when(() => historyRepository.getHistory())
        .thenReturn(Success([sampleItem]));

    sl
      ..registerFactory<HomeCubit>(
        () => HomeCubit(historyRepository: historyRepository),
      )
      ..registerFactory<RequestBuilderCubit>(
        () => RequestBuilderCubit(settingsRepository: settingsRepository),
      );
  });

  tearDown(() async {
    await sl.reset();
  });

  GoRouter buildTestRouter() {
    return GoRouter(
      initialLocation: AppRoutes.home,
      routes: [
        GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
        GoRoute(
          path: AppRoutes.requestBuilder,
          builder: (_, state) {
            final extra = state.extra;
            return RequestBuilderPage(
              initialMethod: extra is HttpMethodType ? extra : null,
              initialRequest: extra is RequestModel ? extra : null,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.history,
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('History Destination'))),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('Settings Destination'))),
        ),
      ],
    );
  }

  group('HomePage', () {
    testWidgets(
      'renders dashboard in light and dark themes at 320dp without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await tester.pumpWidget(
            MaterialApp.router(
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: mode,
              routerConfig: buildTestRouter(),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text(AppStrings.appName), findsOneWidget);
          expect(find.text(AppStrings.appSubtitle), findsOneWidget);
          expect(find.text(AppStrings.welcomeBack), findsOneWidget);
          expect(find.text(AppStrings.readyToTestApis), findsOneWidget);
          expect(find.text(AppStrings.newRequestTitle), findsOneWidget);
          expect(find.text(AppStrings.requestHistoryTitle), findsOneWidget);
          expect(
            find.text('https://api.example.com/v1/profile'),
            findsOneWidget,
          );
          expect(find.text('200'), findsOneWidget);
        }
      },
    );

    testWidgets('renders empty state and error state with retry', (
      tester,
    ) async {
      when(() => historyRepository.getHistory())
          .thenReturn(const Success(<HistoryItem>[]));

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: buildTestRouter(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.noRequestsYet), findsOneWidget);
      expect(find.text(AppStrings.createFirstRequest), findsOneWidget);

      when(() => historyRepository.getHistory()).thenReturn(
        const Failure(
          message: 'Storage unavailable',
          type: ApiFailureType.unknown,
        ),
      );

      final cubit = sl<HomeCubit>();
      addTearDown(cubit.close);
      await cubit.loadRecentRequests();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: RecentRequestsSection(
              state: const HomeState(status: HomeStatus.loading),
              onSeeAllTap: () {},
              onCreateFirstRequest: () {},
              onRetry: () {},
              onSelectItem: (_) {},
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.byKey(const ValueKey('recent_requests_skeleton')),
        findsOneWidget,
      );

      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: RecentRequestsSection(
              state: const HomeState(
                status: HomeStatus.error,
                errorMessage: 'Storage unavailable',
              ),
              onSeeAllTap: () {},
              onCreateFirstRequest: () {},
              onRetry: () => retried = true,
              onSelectItem: (_) {},
            ),
          ),
        ),
      );
      expect(find.text('Storage unavailable'), findsOneWidget);
      await tester.tap(find.text(AppStrings.retryRequest));
      expect(retried, isTrue);
    });

    testWidgets(
      'navigates to RequestBuilder with POST method and saved request',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('POST'));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.newRequestTitle), findsOneWidget);
        expect(find.text(AppStrings.sendRequest), findsOneWidget);

        // Pop back to Home and tap the recent PUT request tile.
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.text('https://api.example.com/v1/profile'));
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(TextField, 'https://api.example.com/v1/profile'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'navigates to History and Settings via Quick Actions and Bottom Nav',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBottomNavigation), findsOneWidget);

        await tester.tap(find.text(AppStrings.navHistory));
        await tester.pumpAndSettle();
        expect(find.text('History Destination'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.navSettings));
        await tester.pumpAndSettle();
        expect(find.text('Settings Destination'), findsOneWidget);
      },
    );
  });
}
