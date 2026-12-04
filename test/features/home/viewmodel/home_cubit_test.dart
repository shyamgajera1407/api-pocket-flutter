import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/history/history_item.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/models/response/response_model.dart';
import 'package:api_pocket/data/repositories/history_repository.dart';
import 'package:api_pocket/features/home/viewmodel/home_cubit.dart';
import 'package:api_pocket/features/home/viewmodel/home_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHistoryRepository extends Mock implements HistoryRepository {}

void main() {
  late MockHistoryRepository historyRepository;

  HistoryItem buildItem(int index) {
    final now = DateTime(2026, 12, 4, 12, index);
    return HistoryItem(
      id: 'hist-$index',
      request: RequestModel(
        id: 'req-$index',
        method: HttpMethodType.get,
        url: 'https://api.example.com/items/$index',
        createdAt: now,
      ),
      response: ResponseModel(
        statusCode: 200,
        statusMessage: 'OK',
        body: '{}',
        durationMs: 40 + index,
        sizeBytes: 2,
        receivedAt: now,
      ),
      createdAt: now,
    );
  }

  setUp(() {
    historyRepository = MockHistoryRepository();
  });

  HomeCubit createCubit() => HomeCubit(historyRepository: historyRepository);

  group('HomeCubit', () {
    test('initial state has expected defaults', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      expect(cubit.state.status, HomeStatus.initial);
      expect(cubit.state.recentRequests, isEmpty);
      expect(cubit.state.errorMessage, isNull);
    });

    test(
      'loadRecentRequests emits loading then loaded capped at 5 items',
      () async {
        final items = List<HistoryItem>.generate(7, buildItem);
        when(() => historyRepository.getHistory()).thenReturn(Success(items));

        final cubit = createCubit();
        addTearDown(cubit.close);

        final emitted = <HomeState>[];
        final sub = cubit.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        await cubit.loadRecentRequests();

        expect(emitted.length, 2);
        expect(emitted.first.status, HomeStatus.loading);
        expect(emitted.last.status, HomeStatus.loaded);
        expect(emitted.last.recentRequests.length, HomeCubit.maxRecentRequests);
        expect(emitted.last.recentRequests.first.id, 'hist-0');
        expect(emitted.last.recentRequests.last.id, 'hist-4');
      },
    );

    test('loadRecentRequests emits empty when history is empty', () async {
      when(() => historyRepository.getHistory())
          .thenReturn(const Success(<HistoryItem>[]));

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadRecentRequests();

      expect(cubit.state.status, HomeStatus.empty);
      expect(cubit.state.recentRequests, isEmpty);
      expect(cubit.state.isEmpty, isTrue);
    });

    test(
      'loadRecentRequests emits error on Failure and refresh recovers',
      () async {
        when(() => historyRepository.getHistory()).thenReturn(
          const Failure(
            message: 'Failed to load request history.',
            type: ApiFailureType.unknown,
          ),
        );

        final cubit = createCubit();
        addTearDown(cubit.close);

        await cubit.loadRecentRequests();

        expect(cubit.state.status, HomeStatus.error);
        expect(cubit.state.errorMessage, 'Failed to load request history.');
        expect(cubit.state.hasError, isTrue);

        final recovered = [buildItem(1)];
        when(() => historyRepository.getHistory())
            .thenReturn(Success(recovered));

        await cubit.refresh();

        expect(cubit.state.status, HomeStatus.loaded);
        expect(cubit.state.recentRequests, recovered);
        expect(cubit.state.errorMessage, isNull);
      },
    );
  });
}
