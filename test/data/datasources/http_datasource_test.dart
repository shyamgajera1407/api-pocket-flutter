import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:api_pocket/core/network/http_client.dart';
import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:api_pocket/data/datasources/http_datasource.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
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

  RequestModel buildRequest({
    HttpMethodType method = HttpMethodType.get,
    String url = 'https://api.example.com/v1/resource',
    List<HeaderModel> headers = const [],
    String? body,
  }) {
    return RequestModel(
      id: 'req-1',
      method: method,
      url: url,
      headers: headers,
      body: body,
      createdAt: DateTime(2026, 12, 4),
    );
  }

  group('HttpDataSource', () {
    test(
      'sends enabled headers only and decodes UTF-8 JSON without charset',
      () async {
        late http.BaseRequest captured;
        final utf8JsonBytes = utf8.encode('{"city":"São Paulo"}');

        final mockClient = MockClient((request) async {
          captured = request;
          return http.Response.bytes(
            utf8JsonBytes,
            200,
            headers: const {'content-type': 'application/json'},
            reasonPhrase: 'OK',
          );
        });

        final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));
        final response = await dataSource.send(
          buildRequest(
            method: HttpMethodType.post,
            headers: const [
              HeaderModel(id: '1', key: 'Accept', value: 'application/json'),
              HeaderModel(
                id: '2',
                key: 'X-Disabled',
                value: 'ignore-me',
                isEnabled: false,
              ),
            ],
            body: '{"hello":"world"}',
          ),
        );

        expect(captured.method, 'POST');
        expect(captured.headers['Accept'], 'application/json');
        expect(captured.headers.containsKey('X-Disabled'), isFalse);
        expect(response.statusCode, 200);
        expect(response.statusMessage, 'OK');
        expect(response.body, '{"city":"São Paulo"}');
        expect(response.sizeBytes, utf8JsonBytes.length);
        expect(response.isJson, isTrue);
        expect(response.isBinary, isFalse);
      },
    );

    test(
      'accepts 4xx and 5xx HTTP status codes as valid ResponseModels',
      () async {
        final mockClient = MockClient((request) async {
          if (request.method == 'DELETE') {
            return http.Response('{"error":"Not Found"}', 404);
          }
          return http.Response('Internal Server Error', 500);
        });

        final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));

        final notFound = await dataSource.send(
          buildRequest(method: HttpMethodType.delete),
        );
        expect(notFound.statusCode, 404);
        expect(notFound.statusMessage, 'Not Found');
        expect(notFound.isSuccess, isFalse);

        final serverError = await dataSource.send(
          buildRequest(method: HttpMethodType.put, body: '{"a":1}'),
        );
        expect(serverError.statusCode, 500);
        expect(serverError.statusMessage, 'Internal Server Error');
      },
    );

    test('handles empty body (204 No Content) and plain text', () async {
      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/empty')) {
          return http.Response('', 204);
        }
        return http.Response(
          'plain text payload',
          200,
          headers: const {'content-type': 'text/plain'},
        );
      });

      final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));

      final emptyResp = await dataSource.send(
        buildRequest(url: 'https://api.example.com/empty'),
      );
      expect(emptyResp.statusCode, 204);
      expect(emptyResp.isEmptyBody, isTrue);
      expect(emptyResp.isBinary, isFalse);
      expect(emptyResp.sizeBytes, 0);

      final textResp = await dataSource.send(
        buildRequest(url: 'https://api.example.com/text'),
      );
      expect(textResp.body, 'plain text payload');
      expect(textResp.isJson, isFalse);
      expect(textResp.isBinary, isFalse);
    });

    test('handles binary responses safely without garbled text', () async {
      final pngBytes = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0]);
      final mockClient = MockClient((_) async {
        return http.Response.bytes(
          pngBytes,
          200,
          headers: const {'content-type': 'image/png'},
        );
      });

      final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));
      final response = await dataSource.send(buildRequest());

      expect(response.isBinary, isTrue);
      expect(response.isEmptyBody, isFalse);
      expect(response.body, isEmpty);
      expect(response.sizeBytes, pngBytes.length);
    });

    test('marks unlabeled binary payloads with NUL bytes as binary', () async {
      final rawBinary = Uint8List.fromList([0x42, 0x00, 0x7f, 0x10]);
      final mockClient = MockClient((_) async {
        return http.Response.bytes(rawBinary, 200);
      });

      final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));
      final response = await dataSource.send(buildRequest());

      expect(response.isBinary, isTrue);
      expect(response.isEmptyBody, isFalse);
      expect(response.body, isEmpty);
      expect(response.sizeBytes, rawBinary.length);
    });

    test(
      'throws RequestAbortedException when abortTrigger completes',
      () async {
        final abortCompleter = Completer<void>();
        final mockClient = MockClient((request) async {
          if (request is http.Abortable) {
            await (request as http.Abortable).abortTrigger;
            throw http.RequestAbortedException(request.url);
          }
          return http.Response('ok', 200);
        });

        final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));
        final future = dataSource.send(
          buildRequest(),
          abortTrigger: abortCompleter.future,
        );
        abortCompleter.complete();

        await expectLater(future, throwsA(isA<http.RequestAbortedException>()));
      },
    );

    test('throws FormatException for invalid URL', () async {
      final mockClient = MockClient((_) async => http.Response('ok', 200));
      final dataSource = HttpDataSource(AppHttpClient(mockClient, logger));

      await expectLater(
        () => dataSource.send(buildRequest(url: 'invalid-url')),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
