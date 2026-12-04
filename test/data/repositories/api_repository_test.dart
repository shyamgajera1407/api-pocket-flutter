import 'dart:async';
import 'dart:io';

import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/storage/secure_storage_service.dart';
import 'package:api_pocket/data/datasources/http_datasource.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/repositories/api_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';

class MockHttpDataSource extends Mock implements HttpDataSource {}

class MockSecureStorageService extends Mock implements SecureStorageService {}

void main() {
  late MockHttpDataSource httpDataSource;
  late MockSecureStorageService secureStorageService;
  late ApiRepository repository;

  final baseRequest = RequestModel(
    id: 'req-1',
    method: HttpMethodType.get,
    url: 'https://api.example.com/status',
    createdAt: DateTime(2026, 12, 4),
  );

  final sampleResponse = ResponseModel(
    statusCode: 200,
    statusMessage: 'OK',
    headers: const {'content-type': 'application/json'},
    body: '{"status":"ok"}',
    durationMs: 42,
    sizeBytes: 15,
    receivedAt: DateTime(2026, 12, 4),
  );

  setUpAll(() {
    registerFallbackValue(baseRequest);
  });

  setUp(() {
    httpDataSource = MockHttpDataSource();
    secureStorageService = MockSecureStorageService();
    repository = ApiRepository(
      httpDataSource: httpDataSource,
      secureStorageService: secureStorageService,
    );
  });

  group('ApiRepository', () {
    test('returns Success on valid HTTP response and injects token only when asked', () async {
      when(() => secureStorageService.readAccessToken())
          .thenAnswer((_) async => 'tok-123');
      when(
        () => httpDataSource.send(
          any(),
          abortTrigger: any(named: 'abortTrigger'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer((_) async => sampleResponse);

      final result = await repository.sendRequest(
        baseRequest,
        attachAuthToken: true,
      );

      expect(result, Success<ResponseModel>(sampleResponse));
      final captured =
          verify(
                () => httpDataSource.send(
                  captureAny(),
                  abortTrigger: any(named: 'abortTrigger'),
                  timeout: any(named: 'timeout'),
                ),
              ).captured.single
              as RequestModel;

      expect(captured.enabledHeadersMap['Authorization'], 'Bearer tok-123');
      expect(baseRequest.headers, isEmpty);
    });

    test('maps invalid URL to ApiFailureType.invalidUrl without calling datasource', () async {
      final invalidRequest = baseRequest.copyWith(url: 'not-a-valid-url');

      final result = await repository.sendRequest(invalidRequest);

      expect(result, isA<Failure<ResponseModel>>());
      final failure = result as Failure<ResponseModel>;
      expect(failure.type, ApiFailureType.invalidUrl);
      verifyNever(
        () => httpDataSource.send(
          any(),
          abortTrigger: any(named: 'abortTrigger'),
          timeout: any(named: 'timeout'),
        ),
      );
    });

    test('maps TimeoutException to ApiFailureType.timeout', () async {
      when(
        () => httpDataSource.send(
          any(),
          abortTrigger: any(named: 'abortTrigger'),
          timeout: any(named: 'timeout'),
        ),
      ).thenThrow(TimeoutException('timed out'));

      final result = await repository.sendRequest(baseRequest);

      expect(result, isA<Failure<ResponseModel>>());
      expect((result as Failure<ResponseModel>).type, ApiFailureType.timeout);
    });

    test(
      'maps SocketException, HandshakeException, and RequestAbortedException',
      () async {
        when(
          () => httpDataSource.send(
            any(),
            abortTrigger: any(named: 'abortTrigger'),
            timeout: any(named: 'timeout'),
          ),
        ).thenThrow(const SocketException('No internet'));
        var result = await repository.sendRequest(baseRequest);
        expect(
          (result as Failure<ResponseModel>).type,
          ApiFailureType.noInternet,
        );

        when(
          () => httpDataSource.send(
            any(),
            abortTrigger: any(named: 'abortTrigger'),
            timeout: any(named: 'timeout'),
          ),
        ).thenThrow(const HandshakeException('TLS failed'));
        result = await repository.sendRequest(baseRequest);
        expect(
          (result as Failure<ResponseModel>).type,
          ApiFailureType.sslError,
        );

        when(
          () => httpDataSource.send(
            any(),
            abortTrigger: any(named: 'abortTrigger'),
            timeout: any(named: 'timeout'),
          ),
        ).thenThrow(http.RequestAbortedException());
        result = await repository.sendRequest(baseRequest);
        expect(
          (result as Failure<ResponseModel>).type,
          ApiFailureType.cancelled,
        );
      },
    );

    test(
      'does not read or attach token when attachAuthToken is false',
      () async {
        when(
          () => httpDataSource.send(
            any(),
            abortTrigger: any(named: 'abortTrigger'),
            timeout: any(named: 'timeout'),
          ),
        ).thenAnswer((_) async => sampleResponse);

        final result = await repository.sendRequest(baseRequest);

        expect(result, Success<ResponseModel>(sampleResponse));
        verifyNever(() => secureStorageService.readAccessToken());
      },
    );

    test('cancelRequest triggers active abortTrigger Future', () async {
      Future<void>? capturedAbortTrigger;
      when(
        () => httpDataSource.send(
          any(),
          abortTrigger: any(named: 'abortTrigger'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer((invocation) async {
        capturedAbortTrigger =
            invocation.namedArguments[#abortTrigger] as Future<void>?;
        await capturedAbortTrigger;
        throw http.RequestAbortedException();
      });

      final future = repository.sendRequest(baseRequest);
      repository.cancelRequest();
      final result = await future;

      expect(result, isA<Failure<ResponseModel>>());
      expect((result as Failure<ResponseModel>).type, ApiFailureType.cancelled);
    });

    test(
      'maps DNS host lookup failure to friendly noInternet message',
      () async {
        when(
          () => httpDataSource.send(
            any(),
            abortTrigger: any(named: 'abortTrigger'),
            timeout: any(named: 'timeout'),
          ),
        ).thenThrow(const SocketException('Failed host lookup: api.invalid'));

        final result = await repository.sendRequest(baseRequest);
        final failure = result as Failure<ResponseModel>;
        expect(failure.type, ApiFailureType.noInternet);
        expect(failure.message.toLowerCase(), contains('resolve host'));
      },
    );
  });
}
