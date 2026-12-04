import 'package:api_pocket/core/utils/json_formatter.dart';
import 'package:api_pocket/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('isValidUrl validates http and https schemes', () {
      expect(Validators.isValidUrl('https://api.github.com/users'), isTrue);
      expect(Validators.isValidUrl('http://localhost:8080/health'), isTrue);
      expect(Validators.isValidUrl('ftp://example.com'), isFalse);
      expect(Validators.isValidUrl('api.example.com'), isFalse);
      expect(Validators.isValidUrl('https://'), isFalse);
      expect(Validators.isValidUrl(''), isFalse);
      expect(Validators.isValidUrl(null), isFalse);
    });

    test('isValidJson and validateJsonBody validate JSON payloads', () {
      expect(Validators.isValidJson('{"key": "value"}'), isTrue);
      expect(Validators.isValidJson('[1, 2, 3]'), isTrue);
      expect(Validators.isValidJson('{invalid}'), isFalse);
      expect(Validators.isValidJson(''), isFalse);

      expect(Validators.validateJsonBody(''), isNull);
      expect(Validators.validateJsonBody('{"ok": true}'), isNull);
      expect(Validators.validateJsonBody('{broken'), isNotNull);
    });

    test('isValidHeaderKey validates HTTP header names', () {
      expect(Validators.isValidHeaderKey('Authorization'), isTrue);
      expect(Validators.isValidHeaderKey('X-Custom-Header'), isTrue);
      expect(Validators.isValidHeaderKey('Bad Header'), isFalse);
      expect(Validators.isValidHeaderKey('Bad:Header'), isFalse);
      expect(Validators.isValidHeaderKey(''), isFalse);
    });
  });

  group('JsonFormatter', () {
    test('prettyPrint indents valid JSON and falls back on invalid text', () {
      const compact = '{"name":"API Pocket","active":true}';
      const expected = '{\n  "name": "API Pocket",\n  "active": true\n}';

      expect(JsonFormatter.prettyPrint(compact), expected);

      const plainText = 'Plain text response';
      expect(JsonFormatter.prettyPrint(plainText), plainText);
      expect(JsonFormatter.prettyPrint(''), '');
    });
  });
}
