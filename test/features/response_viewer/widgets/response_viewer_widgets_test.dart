import 'dart:async';

import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/api_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/response_viewer/response_viewer.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';

class MockApiRepository extends Mock implements ApiRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  final sampleRequest = RequestModel(
    id: 'req-1',
    method: HttpMethodType.get,
    url: 'https://api.example.com/v1/users',
    createdAt: DateTime(2026, 12, 4, 10, 30),
  );

  final sampleResponse = ResponseModel(
    statusCode: 200,
    statusMessage: 'OK',
    headers: const {
      'content-type': 'application/json',
      'x-request-id': 'req-123',
      'set-cookie': 'session=secret-cookie; Path=/; Secure; HttpOnly',
    },
    body: '{"user":"alice","active":true}',
    durationMs: 85,
    sizeBytes: 30,
    receivedAt: DateTime(2026, 12, 4, 10, 30, 5),
  );

  Widget wrapWidget(
    Widget child, {
    double width = 320,
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: Scaffold(
        body: SizedBox(width: width, child: child),
      ),
    );
  }

  group('ResponseViewer widgets', () {
    testWidgets(
      'ResponseStatusCard renders status, duration, and size at 320dp in light and dark mode',
      (tester) async {
        for (final mode in [ThemeMode.light, ThemeMode.dark]) {
          await tester.pumpWidget(
            wrapWidget(
              ResponseStatusCard(response: sampleResponse),
              width: 320,
              themeMode: mode,
            ),
          );

          expect(find.text('200'), findsOneWidget);
          expect(find.text('OK'), findsOneWidget);
          expect(find.text('85ms'), findsOneWidget);
          expect(find.text('30 B'), findsOneWidget);
        }
      },
    );

    testWidgets(
      'ResponseBodyView renders pretty/raw, binary notice, and empty state',
      (tester) async {
        var selectedMode = BodyViewMode.pretty;

        await tester.pumpWidget(
          wrapWidget(
            SizedBox(
              height: 400,
              child: ResponseBodyView(
                response: sampleResponse,
                displayBody: '{\n  "user": "alice"\n}',
                bodyViewMode: selectedMode,
                onBodyViewModeChanged: (m) => selectedMode = m,
              ),
            ),
          ),
        );

        expect(find.textContaining('"user": "alice"'), findsOneWidget);
        await tester.tap(find.text(AppStrings.rawMode));
        expect(selectedMode, BodyViewMode.raw);

        final binaryResponse = sampleResponse.copyWith(
          headers: const {'content-type': 'image/png'},
          body: '',
          sizeBytes: 2048,
        );
        await tester.pumpWidget(
          wrapWidget(
            SizedBox(
              height: 400,
              child: ResponseBodyView(
                response: binaryResponse,
                displayBody: '',
                bodyViewMode: BodyViewMode.pretty,
                onBodyViewModeChanged: (_) {},
              ),
            ),
          ),
        );
        expect(find.text(AppStrings.binaryBodyTitle), findsOneWidget);
        expect(find.textContaining('2.00 KB'), findsOneWidget);

        final emptyResponse = sampleResponse.copyWith(
          headers: const {'content-type': 'application/json'},
          body: '',
          sizeBytes: 0,
        );
        await tester.pumpWidget(
          wrapWidget(
            SizedBox(
              height: 400,
              child: ResponseBodyView(
                response: emptyResponse,
                displayBody: '',
                bodyViewMode: BodyViewMode.pretty,
                onBodyViewModeChanged: (_) {},
              ),
            ),
          ),
        );
        expect(find.text(AppStrings.emptyBodyTitle), findsOneWidget);
      },
    );

    testWidgets('ResponseHeadersView handles populated and empty headers', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          SizedBox(
            height: 400,
            child: ResponseHeadersView(headers: sampleResponse.headers),
          ),
        ),
      );
      expect(find.text('x-request-id'), findsOneWidget);
      expect(find.text('req-123'), findsOneWidget);
      expect(find.text(AppStrings.copyAllHeaders), findsOneWidget);

      await tester.pumpWidget(
        wrapWidget(
          const SizedBox(height: 400, child: ResponseHeadersView(headers: {})),
        ),
      );
      expect(find.text(AppStrings.emptyHeadersTitle), findsOneWidget);
    });

    testWidgets(
      'ResponseCookiesView masks cookie values by default and toggles visibility',
      (tester) async {
        await tester.pumpWidget(
          wrapWidget(
            const SizedBox(
              height: 400,
              child: ResponseCookiesView(cookies: []),
            ),
          ),
        );
        expect(find.text(AppStrings.emptyCookiesTitle), findsOneWidget);

        await tester.pumpWidget(
          wrapWidget(
            const SizedBox(
              height: 400,
              child: ResponseCookiesView(
                cookies: [
                  ResponseCookie(
                    name: 'session',
                    value: 'secret-cookie',
                    domain: 'example.com',
                    isSecure: true,
                    isHttpOnly: true,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('session'), findsOneWidget);
        expect(find.text('secret-cookie'), findsNothing);

        await tester.tap(find.byIcon(EvaIcons.eyeOutline));
        await tester.pump();
        expect(find.text('secret-cookie'), findsOneWidget);
      },
    );

    testWidgets('ResponseInfoView renders URL, status, duration, and size', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          SizedBox(
            height: 500,
            child: ResponseInfoView(
              response: sampleResponse,
              request: sampleRequest,
            ),
          ),
        ),
      );

      expect(find.text(sampleRequest.url), findsOneWidget);
      expect(find.textContaining('200 OK'), findsOneWidget);
      expect(find.textContaining('85ms (85 ms)'), findsOneWidget);
      expect(find.textContaining('30 B (30 B)'), findsOneWidget);
    });

    testWidgets(
      'ResponseLoadingView and ResponseErrorView trigger cancel and retry',
      (tester) async {
        var cancelled = false;
        await tester.pumpWidget(
          wrapWidget(ResponseLoadingView(onCancel: () => cancelled = true)),
        );
        await tester.tap(find.text(AppStrings.cancelRequest));
        expect(cancelled, isTrue);

        var retried = false;
        await tester.pumpWidget(
          wrapWidget(
            ResponseErrorView(
              message: 'No internet connection.',
              failureType: ApiFailureType.noInternet,
              onRetry: () => retried = true,
            ),
          ),
        );
        expect(find.text(AppStrings.errorTitle), findsOneWidget);
        await tester.tap(find.text(AppStrings.retryRequest));
        expect(retried, isTrue);
      },
    );
  });

  group('ResponseViewerPage', () {
    late MockApiRepository apiRepository;
    late MockSettingsRepository settingsRepository;

    setUpAll(() {
      registerFallbackValue(sampleRequest);
    });

    setUp(() async {
      await sl.reset();
      apiRepository = MockApiRepository();
      settingsRepository = MockSettingsRepository();

      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));

      sl.registerFactory<ResponseViewerCubit>(
        () => ResponseViewerCubit(
          apiRepository: apiRepository,
          settingsRepository: settingsRepository,
        ),
      );
    });

    tearDown(() async {
      await sl.reset();
    });

    testWidgets(
      'executes request on mount, shows loading then response tabs in dark mode',
      (tester) async {
        final completer = Completer<ApiResult<ResponseModel>>();
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) => completer.future);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: ThemeMode.dark,
            home: ResponseViewerPage(
              args: ResponseViewerArgs(request: sampleRequest),
            ),
          ),
        );

        expect(find.text(AppStrings.sendingRequestMessage), findsOneWidget);
        expect(find.text(AppStrings.cancelRequest), findsOneWidget);

        completer.complete(Success(sampleResponse));
        await tester.pumpAndSettle();

        expect(find.text('200'), findsOneWidget);
        expect(find.textContaining('"user": "alice"'), findsOneWidget);

        await tester.tap(find.text('${AppStrings.responseHeadersTab} (3)'));
        await tester.pumpAndSettle();
        expect(find.text('x-request-id'), findsOneWidget);

        await tester.tap(find.text('${AppStrings.responseCookiesTab} (1)'));
        await tester.pumpAndSettle();
        expect(find.text('session'), findsOneWidget);

        await tester.tap(find.text(AppStrings.responseInfoTab));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.infoReceivedAtLabel), findsOneWidget);
      },
    );
  });
}
