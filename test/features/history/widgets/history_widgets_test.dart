import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/history/history.dart';
import 'package:api_pocket/features/request_builder/request_builder.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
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
  final fixedNow = DateTime(2026, 12, 4, 15, 0);

  final todayGetItem = HistoryItem(
    id: 'h-1',
    request: RequestModel(
      id: 'req-1',
      name: 'List Users',
      method: HttpMethodType.get,
      url: 'https://api.example.com/v1/users',
      createdAt: DateTime(2026, 12, 4, 14, 15),
    ),
    response: ResponseModel(
      statusCode: 200,
      statusMessage: 'OK',
      body: '{"users":[]}',
      durationMs: 85,
      sizeBytes: 12,
      receivedAt: DateTime(2026, 12, 4, 14, 15),
    ),
    createdAt: DateTime(2026, 12, 4, 14, 15),
  );

  final yesterdayPostItem = HistoryItem(
    id: 'h-2',
    request: RequestModel(
      id: 'req-2',
      name: 'Create Item',
      method: HttpMethodType.post,
      url: 'https://api.example.com/v1/items',
      headers: const [
        HeaderModel(
          id: 'hdr-1',
          key: 'Content-Type',
          value: 'application/json',
        ),
      ],
      body: '{"title":"Pocket"}',
      createdAt: DateTime(2026, 12, 3, 10, 30),
    ),
    response: ResponseModel(
      statusCode: 201,
      statusMessage: 'Created',
      body: '{"id":1}',
      durationMs: 140,
      sizeBytes: 8,
      receivedAt: DateTime(2026, 12, 3, 10, 30),
    ),
    createdAt: DateTime(2026, 12, 3, 10, 30),
  );

  setUp(() async {
    await sl.reset();
    historyRepository = MockHistoryRepository();
    settingsRepository = MockSettingsRepository();

    when(() => settingsRepository.readToken())
        .thenAnswer((_) async => const Success<String?>(null));
    when(() => historyRepository.getHistory())
        .thenReturn(Success([todayGetItem, yesterdayPostItem]));
    when(() => historyRepository.delete(any()))
        .thenAnswer((_) async => const Success(null));
    when(() => historyRepository.clearAll())
        .thenAnswer((_) async => const Success(null));

    sl
      ..registerFactory<HistoryCubit>(
        () => HistoryCubit(
          historyRepository: historyRepository,
          clock: () => fixedNow,
        ),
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
      initialLocation: AppRoutes.history,
      routes: [
        GoRoute(
          path: AppRoutes.history,
          builder: (_, _) => const HistoryPage(),
        ),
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
          path: AppRoutes.settings,
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('Settings Destination'))),
        ),
      ],
    );
  }

  group('HistoryPage', () {
    testWidgets(
      'renders grouped history in light and dark themes at 320dp without overflow',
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

          expect(find.text(AppStrings.historyTitle), findsOneWidget);
          expect(find.text(AppStrings.historySubtitle), findsOneWidget);
          expect(find.text(AppStrings.todayLabel), findsOneWidget);
          expect(find.text(AppStrings.yesterdayLabel), findsOneWidget);
          expect(find.text('https://api.example.com/v1/users'), findsOneWidget);
          expect(find.text('https://api.example.com/v1/items'), findsOneWidget);
          expect(find.text('200'), findsOneWidget);
          expect(find.text('201'), findsOneWidget);
          expect(find.text('85ms'), findsOneWidget);
          expect(find.text('140ms'), findsOneWidget);
          expect(find.byType(AppBottomNavigation), findsOneWidget);
        }
      },
    );

    testWidgets(
      'renders skeleton loading view, error view retry, and empty state CTA',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: const Scaffold(body: HistoryLoadingView()),
          ),
        );
        expect(find.byType(CircularProgressIndicator), findsNothing);
        expect(
          find.byKey(const ValueKey('history_loading_skeleton')),
          findsOneWidget,
        );

        var retried = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(
              body: HistoryErrorView(
                message: 'Failed to load request history.',
                onRetry: () => retried = true,
              ),
            ),
          ),
        );
        expect(find.text('Failed to load request history.'), findsOneWidget);
        await tester.tap(find.text(AppStrings.retryRequest));
        expect(retried, isTrue);

        when(() => historyRepository.getHistory())
            .thenReturn(const Success(<HistoryItem>[]));

        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.noHistoryYetTitle), findsOneWidget);
        expect(find.text(AppStrings.createNewRequest), findsOneWidget);

        await tester.tap(find.text(AppStrings.createNewRequest));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.newRequestTitle), findsOneWidget);
      },
    );

    testWidgets(
      'supports combined search and HTTP method filtering with Clear Filters',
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
        expect(find.text('https://api.example.com/v1/items'), findsOneWidget);
        expect(find.text('https://api.example.com/v1/users'), findsNothing);

        await tester.enterText(find.byType(TextField), 'nonexistent');
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.noMatchingHistoryTitle), findsOneWidget);
        expect(find.text(AppStrings.clearFilters), findsOneWidget);

        await tester.tap(find.text(AppStrings.clearFilters));
        await tester.pumpAndSettle();
        expect(find.text('https://api.example.com/v1/users'), findsOneWidget);
        expect(find.text('https://api.example.com/v1/items'), findsOneWidget);
      },
    );

    testWidgets(
      'tapping history tile reopens RequestBuilder with saved method, URL, headers, and body',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('https://api.example.com/v1/items'));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.newRequestTitle), findsOneWidget);
        expect(
          find.widgetWithText(TextField, 'https://api.example.com/v1/items'),
          findsOneWidget,
        );
        expect(find.text('1 ${AppStrings.headersTab}'), findsOneWidget);

        await tester.tap(find.text(AppStrings.bodyTab));
        await tester.pumpAndSettle();
        expect(find.text('{"title":"Pocket"}'), findsOneWidget);
      },
    );

    testWidgets(
      'overflow Delete opens confirmation dialog and removes only confirmed item',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        final menuButtons = find.byIcon(EvaIcons.moreVerticalOutline);
        expect(menuButtons, findsNWidgets(2));

        // Open menu on first item and cancel deletion.
        await tester.tap(menuButtons.first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.deleteRequest));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.deleteItemTitle), findsOneWidget);
        await tester.tap(find.text(AppStrings.cancelAction));
        await tester.pumpAndSettle();

        verifyNever(() => historyRepository.delete(any()));
        expect(find.text('https://api.example.com/v1/users'), findsOneWidget);

        // Open menu again and confirm deletion.
        await tester.tap(menuButtons.first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.deleteRequest));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.deleteRequest));
        await tester.pumpAndSettle();

        verify(() => historyRepository.delete('h-1')).called(1);
        expect(find.text('https://api.example.com/v1/users'), findsNothing);
        expect(find.text('https://api.example.com/v1/items'), findsOneWidget);
      },
    );

    testWidgets(
      'AppBar Clear History opens confirmation dialog and clears all entries',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: buildTestRouter(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip(AppStrings.clearHistoryTooltip));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.clearAllHistoryTitle), findsOneWidget);
        await tester.tap(find.text(AppStrings.clearAction));
        await tester.pumpAndSettle();

        verify(() => historyRepository.clearAll()).called(1);
        expect(find.text(AppStrings.noHistoryYetTitle), findsOneWidget);
      },
    );
  });
}
