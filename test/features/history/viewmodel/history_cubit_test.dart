import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/features/history/model/history_filter.dart';
import 'package:api_pocket/features/history/viewmodel/history_cubit.dart';
import 'package:api_pocket/features/history/viewmodel/history_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:mocktail/mocktail.dart';

class MockHistoryRepository extends Mock implements HistoryRepository {}

void main() {
  late MockHistoryRepository historyRepository;
  final fixedNow = DateTime(2026, 12, 4, 15, 0);

  HistoryItem makeItem({
    required String id,
    required HttpMethodType method,
    required String url,
    String? name,
    int? statusCode,
    required DateTime createdAt,
  }) {
    return HistoryItem(
      id: id,
      request: RequestModel(
        id: 'req-$id',
        name: name,
        method: method,
        url: url,
        createdAt: createdAt,
      ),
      response: statusCode == null
          ? null
          : ResponseModel(
              statusCode: statusCode,
              statusMessage: statusCode < 400 ? 'OK' : 'Error',
              body: '{}',
              durationMs: 42,
              sizeBytes: 2,
              receivedAt: createdAt,
            ),
      createdAt: createdAt,
    );
  }

  final todayGet = makeItem(
    id: 'h-1',
    method: HttpMethodType.get,
    url: 'https://api.example.com/users',
    name: 'Fetch Users',
    statusCode: 200,
    createdAt: DateTime(2026, 12, 4, 14, 30),
  );
  final yesterdayPost = makeItem(
    id: 'h-2',
    method: HttpMethodType.post,
    url: 'https://api.example.com/orders',
    name: 'Create Order',
    statusCode: 201,
    createdAt: DateTime(2026, 12, 3, 11, 15),
  );
  final earlierDelete = makeItem(
    id: 'h-3',
    method: HttpMethodType.delete,
    url: 'https://api.example.com/sessions/42',
    statusCode: 404,
    createdAt: DateTime(2026, 11, 20, 9, 0),
  );
  final todayPut = makeItem(
    id: 'h-4',
    method: HttpMethodType.put,
    url: 'https://api.example.com/profile',
    statusCode: 200,
    createdAt: DateTime(2026, 12, 4, 10, 0),
  );

  setUp(() {
    historyRepository = MockHistoryRepository();
  });

  HistoryCubit createCubit() =>
      HistoryCubit(historyRepository: historyRepository, clock: () => fixedNow);

  group('HistoryCubit', () {
    test('initial state has expected defaults', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      expect(cubit.state.status, HistoryStatus.initial);
      expect(cubit.state.allItems, isEmpty);
      expect(cubit.state.filteredItems, isEmpty);
      expect(cubit.state.groupedItems, isEmpty);
      expect(cubit.state.searchQuery, isEmpty);
      expect(cubit.state.selectedFilter, HistoryMethodFilter.all);
      expect(cubit.state.hasActiveFilters, isFalse);
      expect(cubit.state.canClearAll, isFalse);
    });

    test(
      'loadHistory emits loading then loaded and groups items by date',
      () async {
        final items = [todayGet, todayPut, yesterdayPost, earlierDelete];
        when(() => historyRepository.getHistory()).thenReturn(Success(items));

        final cubit = createCubit();
        addTearDown(cubit.close);

        final emitted = <HistoryState>[];
        final sub = cubit.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        await cubit.loadHistory();

        expect(emitted.length, 2);
        expect(emitted.first.status, HistoryStatus.loading);
        expect(emitted.last.status, HistoryStatus.loaded);
        expect(emitted.last.allItems, items);
        expect(emitted.last.filteredItems, items);
        expect(emitted.last.canClearAll, isTrue);

        final groups = emitted.last.groupedItems;
        expect(groups.length, 3);
        expect(groups[0].label, AppStrings.todayLabel);
        expect(groups[0].items, [todayGet, todayPut]);
        expect(groups[1].label, AppStrings.yesterdayLabel);
        expect(groups[1].items, [yesterdayPost]);
        expect(
          groups[2].label,
          DateFormat.yMMMd().format(DateTime(2026, 11, 20)),
        );
        expect(groups[2].items, [earlierDelete]);
      },
    );

    test('loadHistory emits empty when repository has no items', () async {
      when(() => historyRepository.getHistory())
          .thenReturn(const Success(<HistoryItem>[]));

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadHistory();

      expect(cubit.state.status, HistoryStatus.empty);
      expect(cubit.state.isEmpty, isTrue);
      expect(cubit.state.canClearAll, isFalse);
    });

    test('loadHistory emits error on Failure and refresh recovers', () async {
      when(() => historyRepository.getHistory()).thenReturn(
        const Failure(
          message: 'Storage read failed',
          type: ApiFailureType.unknown,
        ),
      );

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadHistory();

      expect(cubit.state.status, HistoryStatus.error);
      expect(cubit.state.errorMessage, 'Storage read failed');

      when(() => historyRepository.getHistory())
          .thenReturn(Success([todayGet]));

      await cubit.refresh();

      expect(cubit.state.status, HistoryStatus.loaded);
      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.allItems, [todayGet]);
    });

    test('search filters by URL, method, name, and status code', () async {
      final items = [todayGet, todayPut, yesterdayPost, earlierDelete];
      when(() => historyRepository.getHistory()).thenReturn(Success(items));

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadHistory();

      cubit.search('profile');
      expect(cubit.state.filteredItems, [todayPut]);
      expect(cubit.state.allItems.length, 4);

      cubit.search('Create Order');
      expect(cubit.state.filteredItems, [yesterdayPost]);

      cubit.search('delete');
      expect(cubit.state.filteredItems, [earlierDelete]);

      cubit.search('201');
      expect(cubit.state.filteredItems, [yesterdayPost]);

      cubit.search('999');
      expect(cubit.state.filteredItems, isEmpty);
      expect(cubit.state.isFilteredEmpty, isTrue);
      expect(cubit.state.isEmpty, isFalse);
    });

    test(
      'setFilter combines with search and clearFilters restores full list',
      () async {
        final items = [todayGet, todayPut, yesterdayPost, earlierDelete];
        when(() => historyRepository.getHistory()).thenReturn(Success(items));

        final cubit = createCubit();
        addTearDown(cubit.close);

        await cubit.loadHistory();

        cubit.setFilter(HistoryMethodFilter.post);
        expect(cubit.state.filteredItems, [yesterdayPost]);
        expect(cubit.state.hasActiveFilters, isTrue);

        cubit.search('users');
        expect(cubit.state.filteredItems, isEmpty);
        expect(cubit.state.isFilteredEmpty, isTrue);

        cubit.setFilter(HistoryMethodFilter.get);
        expect(cubit.state.filteredItems, [todayGet]);
        expect(cubit.state.isFilteredEmpty, isFalse);

        cubit.clearFilters();
        expect(cubit.state.searchQuery, isEmpty);
        expect(cubit.state.selectedFilter, HistoryMethodFilter.all);
        expect(cubit.state.hasActiveFilters, isFalse);
        expect(cubit.state.filteredItems, items);
      },
    );

    test('deleteItem removes only target item and transitions to empty when last item deleted', () async {
      when(() => historyRepository.getHistory())
          .thenReturn(Success([todayGet, yesterdayPost]));
      when(() => historyRepository.delete(any()))
          .thenAnswer((_) async => const Success(null));

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadHistory();

      final deletedFirst = await cubit.deleteItem(todayGet.id);
      expect(deletedFirst, isTrue);
      expect(cubit.state.status, HistoryStatus.loaded);
      expect(cubit.state.allItems, [yesterdayPost]);
      expect(cubit.state.filteredItems, [yesterdayPost]);

      final deletedLast = await cubit.deleteItem(yesterdayPost.id);
      expect(deletedLast, isTrue);
      expect(cubit.state.status, HistoryStatus.empty);
      expect(cubit.state.allItems, isEmpty);
    });

    test('deleteItem emits error when repository delete fails', () async {
      when(() => historyRepository.getHistory())
          .thenReturn(Success([todayGet]));
      when(() => historyRepository.delete(todayGet.id)).thenAnswer(
        (_) async => const Failure(
          message: 'Failed to delete history item.',
          type: ApiFailureType.unknown,
        ),
      );

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadHistory();
      final result = await cubit.deleteItem(todayGet.id);

      expect(result, isFalse);
      expect(cubit.state.status, HistoryStatus.error);
      expect(cubit.state.errorMessage, 'Failed to delete history item.');
    });

    test('clearAll empties history and handles repository failure', () async {
      when(() => historyRepository.getHistory())
          .thenReturn(Success([todayGet, yesterdayPost]));
      when(() => historyRepository.clearAll()).thenAnswer(
        (_) async => const Failure(
          message: 'Failed to clear history.',
          type: ApiFailureType.unknown,
        ),
      );

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadHistory();
      cubit.search('users');

      final failedClear = await cubit.clearAll();
      expect(failedClear, isFalse);
      expect(cubit.state.status, HistoryStatus.error);

      when(() => historyRepository.clearAll())
          .thenAnswer((_) async => const Success(null));

      final succeededClear = await cubit.clearAll();
      expect(succeededClear, isTrue);
      expect(cubit.state.status, HistoryStatus.empty);
      expect(cubit.state.allItems, isEmpty);
      expect(cubit.state.searchQuery, isEmpty);
      expect(cubit.state.selectedFilter, HistoryMethodFilter.all);
    });
  });
}
