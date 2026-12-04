import 'package:api_pocket/data/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 4, 12, 0);

  group('HttpMethodType', () {
    test('provides uppercase labels and body support', () {
      expect(HttpMethodType.get.label, 'GET');
      expect(HttpMethodType.post.label, 'POST');
      expect(HttpMethodType.put.label, 'PUT');
      expect(HttpMethodType.delete.label, 'DELETE');

      expect(HttpMethodType.get.supportsBody, isFalse);
      expect(HttpMethodType.post.supportsBody, isTrue);
      expect(HttpMethodType.put.supportsBody, isTrue);
      expect(HttpMethodType.delete.supportsBody, isFalse);

      expect(HttpMethodType.fromString('post'), HttpMethodType.post);
      expect(HttpMethodType.fromString('unknown'), HttpMethodType.get);
    });
  });

  group('HeaderModel', () {
    test('supports equality and copyWith', () {
      const header = HeaderModel(
        id: 'h1',
        key: 'Content-Type',
        value: 'application/json',
      );
      const same = HeaderModel(
        id: 'h1',
        key: 'Content-Type',
        value: 'application/json',
      );
      final disabled = header.copyWith(isEnabled: false);

      expect(header, equals(same));
      expect(disabled.isEnabled, isFalse);
      expect(disabled, isNot(equals(header)));
    });
  });

  group('RequestModel', () {
    test('filters enabled headers and supports copyWith', () {
      final request = RequestModel(
        id: 'r1',
        name: 'List users',
        method: HttpMethodType.get,
        url: 'https://api.example.com/users',
        headers: const [
          HeaderModel(id: '1', key: 'Accept', value: 'application/json'),
          HeaderModel(
            id: '2',
            key: 'X-Disabled',
            value: 'secret',
            isEnabled: false,
          ),
          HeaderModel(id: '3', key: '   ', value: 'ignored'),
        ],
        createdAt: now,
      );

      expect(request.enabledHeadersMap, {'Accept': 'application/json'});

      final updated = request.copyWith(
        method: HttpMethodType.post,
        body: '{"name":"Ada"}',
        clearName: true,
      );
      expect(updated.method, HttpMethodType.post);
      expect(updated.name, isNull);
      expect(updated.body, '{"name":"Ada"}');
    });
  });

  group('ResponseModel', () {
    ResponseModel makeResponse({
      int statusCode = 200,
      int durationMs = 150,
      int sizeBytes = 512,
    }) {
      return ResponseModel(
        statusCode: statusCode,
        statusMessage: 'OK',
        headers: const {'content-type': 'application/json'},
        body: '{"ok":true}',
        durationMs: durationMs,
        sizeBytes: sizeBytes,
        receivedAt: now,
      );
    }

    test('computes isSuccess and statusCategory accurately', () {
      expect(makeResponse(statusCode: 200).isSuccess, isTrue);
      expect(makeResponse(statusCode: 204).isSuccess, isTrue);
      expect(makeResponse(statusCode: 404).isSuccess, isFalse);

      expect(makeResponse(statusCode: 101).statusCategory, 'Informational');
      expect(makeResponse(statusCode: 201).statusCategory, 'Success');
      expect(makeResponse(statusCode: 302).statusCategory, 'Redirection');
      expect(makeResponse(statusCode: 404).statusCategory, 'Client Error');
      expect(makeResponse(statusCode: 503).statusCategory, 'Server Error');
      expect(makeResponse(statusCode: 0).statusCategory, 'Unknown');
    });

    test('formats size in B, KB, and MB', () {
      expect(makeResponse(sizeBytes: 512).formattedSize, '512 B');
      expect(makeResponse(sizeBytes: 1536).formattedSize, '1.50 KB');
      expect(makeResponse(sizeBytes: 2 * 1024 * 1024).formattedSize, '2.00 MB');
    });

    test('formats duration in ms and s', () {
      expect(makeResponse(durationMs: 240).formattedDuration, '240ms');
      expect(makeResponse(durationMs: 1250).formattedDuration, '1.25s');
    });
  });

  group('HistoryItem & AppSettings', () {
    test('HistoryItem equality and copyWith work as expected', () {
      final req = RequestModel(
        id: 'r1',
        method: HttpMethodType.get,
        url: 'https://example.com',
        createdAt: now,
      );
      final item = HistoryItem(
        id: 'h1',
        request: req,
        errorMessage: 'Timeout',
        createdAt: now,
      );

      expect(item.hasError, isTrue);
      expect(item.isSuccess, isFalse);

      final fav = item.copyWith(isFavorite: true, clearErrorMessage: true);
      expect(fav.isFavorite, isTrue);
      expect(fav.hasError, isFalse);
    });

    test('AppSettings maps themeMode strings to ThemeMode', () {
      const defaults = AppSettings();
      expect(defaults.maxHistoryItems, 100);
      expect(defaults.maskTokenInHistory, isTrue);
      expect(defaults.themeModeValue, ThemeMode.light);

      final dark = defaults.copyWith(
        themeMode: AppSettings.themeModeToString(ThemeMode.dark),
      );
      expect(dark.themeModeValue, ThemeMode.dark);
    });
  });
}
