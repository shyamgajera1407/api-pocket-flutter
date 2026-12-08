import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/core/storage/hive_service.dart';
import 'package:api_pocket/data/datasources/local_history_datasource.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/models/settings/app_settings.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

class MockHiveService extends Mock implements HiveService {}

class MockBox extends Mock implements Box<HistoryItem> {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockUuid extends Mock implements Uuid {}

void main() {
  late MockHiveService hiveService;
  late MockBox box;
  late LocalHistoryDataSource dataSource;
  late MockSettingsRepository settingsRepository;
  late MockUuid uuid;
  late HistoryRepository repository;
  late Map<String, HistoryItem> store;
  late int idCounter;

  setUpAll(() {
    registerFallbackValue(
      HistoryItem(
        id: 'fallback',
        request: RequestModel(
          id: 'r',
          method: HttpMethodType.get,
          url: 'https://example.com',
          createdAt: DateTime(2026),
        ),
        createdAt: DateTime(2026),
      ),
    );
  });

  setUp(() {
    store = <String, HistoryItem>{};
    idCounter = 0;

    hiveService = MockHiveService();
    box = MockBox();
    settingsRepository = MockSettingsRepository();
    uuid = MockUuid();

    when(() => hiveService.historyBox).thenReturn(box);
    when(() => box.values).thenAnswer((_) => store.values);
    when(() => box.length).thenAnswer((_) => store.length);
    when(() => box.get(any())).thenAnswer(
      (invocation) => store[invocation.positionalArguments.first as String],
    );
    when(() => box.put(any(), any())).thenAnswer((invocation) async {
      final key = invocation.positionalArguments[0] as String;
      final value = invocation.positionalArguments[1] as HistoryItem;
      store[key] = value;
    });
    when(() => box.delete(any())).thenAnswer((invocation) async {
      final key = invocation.positionalArguments.first as String;
      store.remove(key);
    });
    when(() => box.clear()).thenAnswer((_) async {
      store.clear();
      return 0;
    });

    when(() => uuid.v4()).thenAnswer((_) => 'id-${++idCounter}');

    dataSource = LocalHistoryDataSource(hiveService);
    repository = HistoryRepository(
      localDataSource: dataSource,
      settingsRepository: settingsRepository,
      uuid: uuid,
    );
  });

  RequestModel makeRequest({
    String url = 'https://api.example.com/items',
    List<HeaderModel> headers = const [],
  }) {
    return RequestModel(
      id: 'req-1',
      method: HttpMethodType.get,
      url: url,
      headers: headers,
      createdAt: DateTime(2026, 12, 4),
    );
  }

  group('HistoryRepository', () {
    test(
      'masks Authorization header when maskTokenInHistory is true',
      () async {
        when(() => settingsRepository.getSettings())
            .thenReturn(const Success(AppSettings(maskTokenInHistory: true)));

        final result = await repository.saveToHistory(
          request: makeRequest(
            headers: const [
              HeaderModel(
                id: 'h1',
                key: 'Authorization',
                value: 'Bearer super-secret-token',
              ),
              HeaderModel(id: 'h2', key: 'Accept', value: 'application/json'),
            ],
          ),
        );

        expect(result, isA<Success<HistoryItem>>());
        final saved = (result as Success<HistoryItem>).data;
        expect(saved.request.headers[0].value, 'Bearer ••••••••');
        expect(saved.request.headers[1].value, 'application/json');
      },
    );

    test('enforces maxHistoryItems cap removing oldest non-favorites first', () async {
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings(maxHistoryItems: 2)));

      // Save item 1 (will be marked favorite)
      final r1 = await repository.saveToHistory(
        request: makeRequest(url: 'https://example.com/1'),
      );
      final id1 = (r1 as Success<HistoryItem>).data.id;
      store[id1] = store[id1]!.copyWith(
        isFavorite: true,
        createdAt: DateTime(2026, 1, 1),
      );

      // Save item 2 (oldest non-favorite)
      final r2 = await repository.saveToHistory(
        request: makeRequest(url: 'https://example.com/2'),
      );
      final id2 = (r2 as Success<HistoryItem>).data.id;
      store[id2] = store[id2]!.copyWith(createdAt: DateTime(2026, 1, 2));

      // Save item 3 (newest non-favorite) -> should evict id2, keeping fav id1
      final r3 = await repository.saveToHistory(
        request: makeRequest(url: 'https://example.com/3'),
      );
      final id3 = (r3 as Success<HistoryItem>).data.id;

      expect(store.length, 2);
      expect(store.containsKey(id1), isTrue);
      expect(store.containsKey(id2), isFalse);
      expect(store.containsKey(id3), isTrue);
    });

    test('toggles favorite and searches by URL or method', () async {
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));

      final saved = await repository.saveToHistory(
        request: makeRequest(url: 'https://api.example.com/orders'),
      );
      final id = (saved as Success<HistoryItem>).data.id;

      final toggled = await repository.toggleFavorite(id);
      expect((toggled as Success<HistoryItem>).data.isFavorite, isTrue);

      final found = repository.search('orders');
      expect((found as Success<List<HistoryItem>>).data.length, 1);

      final empty = repository.search('nonexistent');
      expect((empty as Success<List<HistoryItem>>).data, isEmpty);
    });

    test('searches by response status code', () async {
      when(() => settingsRepository.getSettings())
          .thenReturn(const Success(AppSettings()));

      await repository.saveToHistory(
        request: makeRequest(url: 'https://api.example.com/users'),
        response: ResponseModel(
          statusCode: 201,
          statusMessage: 'Created',
          body: '{"id":1}',
          durationMs: 42,
          sizeBytes: 8,
          receivedAt: DateTime(2026, 12, 4),
        ),
      );
      await repository.saveToHistory(
        request: makeRequest(url: 'https://api.example.com/missing'),
        response: ResponseModel(
          statusCode: 404,
          statusMessage: 'Not Found',
          body: '',
          durationMs: 20,
          sizeBytes: 0,
          receivedAt: DateTime(2026, 12, 4),
        ),
      );

      final found = repository.search('201');
      final items = (found as Success<List<HistoryItem>>).data;
      expect(items.length, 1);
      expect(items.first.response?.statusCode, 201);

      final none = repository.search('500');
      expect((none as Success<List<HistoryItem>>).data, isEmpty);
    });

    test(
      'masks X-API-Key and Cookie headers and caps oversized stored bodies',
      () async {
        when(() => settingsRepository.getSettings())
            .thenReturn(const Success(AppSettings(maskTokenInHistory: true)));

        final largeBody = 'a' * (300 * 1024);
        final result = await repository.saveToHistory(
          request: makeRequest(
            headers: const [
              HeaderModel(id: 'h1', key: 'X-API-Key', value: 'secret-key-123'),
              HeaderModel(id: 'h2', key: 'Cookie', value: 'sid=top-secret'),
            ],
          ),
          response: ResponseModel(
            statusCode: 200,
            statusMessage: 'OK',
            body: largeBody,
            durationMs: 50,
            sizeBytes: largeBody.length,
            receivedAt: DateTime(2026, 12, 4),
          ),
        );

        final saved = (result as Success<HistoryItem>).data;
        expect(saved.request.headers[0].value, '••••••••');
        expect(saved.request.headers[1].value, '••••••••');
        expect(saved.response!.body.length, lessThan(largeBody.length));
        expect(saved.response!.body, endsWith('[truncated in history]'));
      },
    );
  });
}
