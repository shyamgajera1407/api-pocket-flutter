import 'dart:async';
import 'dart:convert';

import 'package:api_pocket/core/network/http_client.dart';
import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';

class MockAppLogger extends Mock implements AppLogger {}

void main() {
  late MockAppLogger logger;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  setUp(() {
    logger = MockAppLogger();
  });

  group('AppHttpClient', () {
    test(
      'sends body bytes without injecting implicit Content-Type header',
      () async {
        late http.BaseRequest capturedRequest;
        final mockClient = MockClient((request) async {
          capturedRequest = request;
          return http.Response('{"ok":true}', 200);
        });

        final client = AppHttpClient(mockClient, logger);
        final response = await client.send(
          method: 'post',
          uri: Uri.parse('https://api.example.com/items'),
          headers: const {'X-Custom': 'abc'},
          body: '{"name":"item"}',
        );

        expect(response.statusCode, 200);
        expect(capturedRequest.method, 'POST');
        expect(capturedRequest.headers['X-Custom'], 'abc');
        expect(capturedRequest.headers.containsKey('content-type'), isFalse);
        expect(capturedRequest.headers.containsKey('Content-Type'), isFalse);
        expect(
          (capturedRequest as http.Request).bodyBytes,
          utf8.encode('{"name":"item"}'),
        );

        verify(
          () => logger.logHttpResponse(
            method: 'post',
            uri: Uri.parse('https://api.example.com/items'),
            statusCode: 200,
            durationMs: any(named: 'durationMs'),
            bodyBytes: 11,
            headers: any(named: 'headers'),
          ),
        ).called(1);
      },
    );

    test('logs error and rethrows when request times out', () async {
      final mockClient = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return http.Response('ok', 200);
      });

      final client = AppHttpClient(mockClient, logger);

      await expectLater(
        () => client.send(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/slow'),
          timeout: const Duration(milliseconds: 5),
        ),
        throwsA(isA<TimeoutException>()),
      );

      verify(
        () => logger.error(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test('times out when response body stream stalls after headers', () async {
      final stalledStream = Stream<List<int>>.fromFuture(
        Future<List<int>>.delayed(
          const Duration(milliseconds: 60),
          () => utf8.encode('delayed'),
        ),
      );
      final mockClient = MockClient.streaming(
        (_, _) async => http.StreamedResponse(stalledStream, 200),
      );

      final client = AppHttpClient(mockClient, logger);

      await expectLater(
        () => client.send(
          method: 'GET',
          uri: Uri.parse('https://api.example.com/stream-stall'),
          timeout: const Duration(milliseconds: 10),
        ),
        throwsA(isA<TimeoutException>()),
      );
    });
  });
}
