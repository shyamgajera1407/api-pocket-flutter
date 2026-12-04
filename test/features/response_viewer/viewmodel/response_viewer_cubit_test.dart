import 'dart:async';

import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/api_repository.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/response_viewer/viewmodel/response_cookie.dart';
import 'package:api_pocket/features/response_viewer/viewmodel/response_viewer_cubit.dart';
import 'package:api_pocket/features/response_viewer/viewmodel/response_viewer_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockApiRepository extends Mock implements ApiRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockHistoryRepository extends Mock implements HistoryRepository {}

void main() {
  late MockApiRepository apiRepository;
  late MockSettingsRepository settingsRepository;

  final request = RequestModel(
    id: 'req-1',
    method: HttpMethodType.get,
    url: 'https://api.example.com/users',
    createdAt: DateTime(2026, 12, 4),
  );

  final jsonResponse = ResponseModel(
    statusCode: 200,
    statusMessage: 'OK',
    headers: const {
      'content-type': 'application/json',
      'set-cookie':
          'sid=abc; Domain=example.com; Path=/; Expires=Wed, 21 Oct 2026 07:28:00 GMT; Secure; HttpOnly, '
          'prefs=dark; Path=/',
    },
    body: '{"name":"API Pocket","items":[1,2]}',
    durationMs: 120,
    sizeBytes: 34,
    receivedAt: DateTime(2026, 12, 4),
  );

  setUpAll(() {
    registerFallbackValue(request);
  });

  setUp(() {
    apiRepository = MockApiRepository();
    settingsRepository = MockSettingsRepository();

    when(() => settingsRepository.getSettings())
        .thenReturn(const Success(AppSettings(requestTimeoutSeconds: 15)));
  });

  ResponseViewerCubit createCubit() {
    return ResponseViewerCubit(
      apiRepository: apiRepository,
      settingsRepository: settingsRepository,
    );
  }

  group('ResponseViewerCubit', () {
    test('initial state has expected defaults', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      expect(cubit.state.status, ResponseStatus.initial);
      expect(cubit.state.activeTab, ResponseTab.body);
      expect(cubit.state.bodyViewMode, BodyViewMode.pretty);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.hasResponse, isFalse);
    });

    test(
      'sendRequest transitions loading -> success with pretty JSON and cookies',
      () async {
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => Success(jsonResponse));

        final cubit = createCubit();
        addTearDown(cubit.close);

        final emitted = <ResponseViewerState>[];
        final sub = cubit.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        await cubit.sendRequest(request, attachAuthToken: true);

        expect(emitted.length, 2);
        expect(emitted.first.status, ResponseStatus.loading);
        expect(emitted.last.status, ResponseStatus.success);
        expect(emitted.last.response, jsonResponse);
        expect(emitted.last.durationMs, 120);
        expect(emitted.last.sizeBytes, 34);
        expect(
          emitted.last.formattedBody,
          contains('\n  "name": "API Pocket"'),
        );
        expect(emitted.last.cookies.length, 2);
        expect(emitted.last.cookies.first.name, 'sid');
        expect(emitted.last.cookies.first.isSecure, isTrue);
        expect(emitted.last.cookies.first.isHttpOnly, isTrue);
        expect(
          emitted.last.cookies.first.expires,
          'Wed, 21 Oct 2026 07:28:00 GMT',
        );
        expect(emitted.last.cookies.last.name, 'prefs');

        verify(
          () => apiRepository.sendRequest(
            request,
            attachAuthToken: true,
            timeout: const Duration(seconds: 15),
          ),
        ).called(1);
      },
    );

    test(
      'treats HTTP 404/500 responses as success state for inspection',
      () async {
        final notFoundResponse = jsonResponse.copyWith(
          statusCode: 404,
          statusMessage: 'Not Found',
          body: '{"message":"Missing"}',
        );
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => Success(notFoundResponse));

        final cubit = createCubit();
        addTearDown(cubit.close);

        await cubit.sendRequest(request);

        expect(cubit.state.status, ResponseStatus.success);
        expect(cubit.state.response?.statusCode, 404);
      },
    );

    test(
      'sendRequest maps Failure to error state and retryRequest resends',
      () async {
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer(
          (_) async => const Failure(
            message: 'Request timed out.',
            type: ApiFailureType.timeout,
          ),
        );

        final cubit = createCubit();
        addTearDown(cubit.close);

        await cubit.sendRequest(request, attachAuthToken: true);

        expect(cubit.state.status, ResponseStatus.error);
        expect(cubit.state.errorMessage, 'Request timed out.');
        expect(cubit.state.failureType, ApiFailureType.timeout);

        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => Success(jsonResponse));

        await cubit.retryRequest();

        expect(cubit.state.status, ResponseStatus.success);
        verify(
          () => apiRepository.sendRequest(
            request,
            attachAuthToken: true,
            timeout: const Duration(seconds: 15),
          ),
        ).called(2);
      },
    );

    test('cancelRequest delegates to repository and ignores duplicate send while loading', () async {
      final pending = Completer<ApiResult<ResponseModel>>();
      when(
        () => apiRepository.sendRequest(
          any(),
          attachAuthToken: any(named: 'attachAuthToken'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer((_) => pending.future);
      when(() => apiRepository.cancelRequest()).thenAnswer((_) {
        if (!pending.isCompleted) {
          pending.complete(
            const Failure(
              message: 'Request was cancelled.',
              type: ApiFailureType.cancelled,
            ),
          );
        }
      });

      final cubit = createCubit();
      addTearDown(cubit.close);

      final sendFuture = cubit.sendRequest(request);
      expect(cubit.state.isLoading, isTrue);

      // Duplicate call should be ignored while loading.
      await cubit.sendRequest(request);
      verify(
        () => apiRepository.sendRequest(
          any(),
          attachAuthToken: any(named: 'attachAuthToken'),
          timeout: any(named: 'timeout'),
        ),
      ).called(1);

      cubit.cancelRequest();
      await sendFuture;

      expect(cubit.state.status, ResponseStatus.cancelled);
      expect(cubit.state.failureType, ApiFailureType.cancelled);
    });

    test(
      'tab switching, raw/pretty toggle, and clearResponse update state',
      () async {
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => Success(jsonResponse));

        final cubit = createCubit();
        addTearDown(cubit.close);

        await cubit.sendRequest(request);

        cubit.setActiveTab(ResponseTab.headers);
        expect(cubit.state.activeTab, ResponseTab.headers);

        expect(cubit.state.displayBody, contains('\n  "name"'));
        cubit.setBodyViewMode(BodyViewMode.raw);
        expect(cubit.state.bodyViewMode, BodyViewMode.raw);
        expect(cubit.state.displayBody, jsonResponse.body);

        cubit.clearResponse();
        expect(cubit.state.status, ResponseStatus.initial);
        expect(cubit.state.response, isNull);
        expect(cubit.state.request, request);
      },
    );

    test(
      'saves executed request and response to HistoryRepository on success',
      () async {
        final historyRepository = MockHistoryRepository();
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => Success(jsonResponse));
        when(
          () => historyRepository.saveToHistory(
            request: request,
            response: jsonResponse,
          ),
        ).thenAnswer(
          (_) async => Success(
            HistoryItem(
              id: 'h-1',
              request: request,
              response: jsonResponse,
              createdAt: DateTime(2026, 12, 4),
            ),
          ),
        );

        final cubit = ResponseViewerCubit(
          apiRepository: apiRepository,
          settingsRepository: settingsRepository,
          historyRepository: historyRepository,
        );
        addTearDown(cubit.close);

        await cubit.sendRequest(request);

        expect(cubit.state.status, ResponseStatus.success);
        verify(
          () => historyRepository.saveToHistory(
            request: request,
            response: jsonResponse,
          ),
        ).called(1);
      },
    );

    test('saves failed request errorMessage to HistoryRepository for non-cancelled errors', () async {
      final historyRepository = MockHistoryRepository();
      when(
        () => apiRepository.sendRequest(
          any(),
          attachAuthToken: any(named: 'attachAuthToken'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer(
        (_) async => const Failure(
          message: 'Request timed out.',
          type: ApiFailureType.timeout,
        ),
      );
      when(
        () => historyRepository.saveToHistory(
          request: request,
          errorMessage: 'Request timed out.',
        ),
      ).thenAnswer(
        (_) async => Success(
          HistoryItem(
            id: 'h-err',
            request: request,
            errorMessage: 'Request timed out.',
            createdAt: DateTime(2026, 12, 4),
          ),
        ),
      );

      final cubit = ResponseViewerCubit(
        apiRepository: apiRepository,
        settingsRepository: settingsRepository,
        historyRepository: historyRepository,
      );
      addTearDown(cubit.close);

      await cubit.sendRequest(request);

      expect(cubit.state.status, ResponseStatus.error);
      expect(cubit.state.errorMessage, 'Request timed out.');
      verify(
        () => historyRepository.saveToHistory(
          request: request,
          errorMessage: 'Request timed out.',
        ),
      ).called(1);
    });

    test('does not save cancelled request to HistoryRepository', () async {
      final historyRepository = MockHistoryRepository();
      when(
        () => apiRepository.sendRequest(
          any(),
          attachAuthToken: any(named: 'attachAuthToken'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer(
        (_) async => const Failure(
          message: 'Request was cancelled.',
          type: ApiFailureType.cancelled,
        ),
      );

      final cubit = ResponseViewerCubit(
        apiRepository: apiRepository,
        settingsRepository: settingsRepository,
        historyRepository: historyRepository,
      );
      addTearDown(cubit.close);

      await cubit.sendRequest(request);

      expect(cubit.state.status, ResponseStatus.cancelled);
      verifyNever(
        () => historyRepository.saveToHistory(
          request: any(named: 'request'),
          response: any(named: 'response'),
          errorMessage: any(named: 'errorMessage'),
        ),
      );
    });

    test(
      'skips JSON pretty printing when body exceeds maxPrettyPrintLength',
      () async {
        final paddingLength = ResponseViewerCubit.maxPrettyPrintLength + 64;
        final largeJson = '{"data":"${'a' * paddingLength}"}';
        final largeResponse = ResponseModel(
          statusCode: 200,
          statusMessage: 'OK',
          headers: const {'content-type': 'application/json'},
          body: largeJson,
          durationMs: 210,
          sizeBytes: largeJson.length,
          receivedAt: DateTime(2026, 12, 4),
        );
        when(
          () => apiRepository.sendRequest(
            any(),
            attachAuthToken: any(named: 'attachAuthToken'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => Success(largeResponse));

        final cubit = createCubit();
        addTearDown(cubit.close);

        await cubit.sendRequest(request);

        expect(cubit.state.status, ResponseStatus.success);
        expect(cubit.state.formattedBody, largeJson);
        expect(cubit.state.formattedBody, isNot(contains('\n  "data"')));
      },
    );
  });

  group('ResponseCookie.parseAll', () {
    test('handles empty input and comma inside Expires date', () {
      expect(ResponseCookie.parseAll(null), isEmpty);
      expect(ResponseCookie.parseAll('   '), isEmpty);

      final parsed = ResponseCookie.parseAll(
        'token=xyz; Expires=Thu, 01 Jan 2026 00:00:00 GMT; Path=/, theme=light',
      );
      expect(parsed.length, 2);
      expect(parsed.first.name, 'token');
      expect(parsed.first.value, 'xyz');
      expect(parsed.first.expires, 'Thu, 01 Jan 2026 00:00:00 GMT');
      expect(parsed.last.name, 'theme');
      expect(parsed.last.value, 'light');
    });
  });
}
