import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/request/header_model.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/request_builder/viewmodel/request_builder_cubit.dart';
import 'package:api_pocket/features/request_builder/viewmodel/request_builder_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockUuid extends Mock implements Uuid {}

void main() {
  late MockSettingsRepository settingsRepository;
  late MockUuid uuid;
  late int idCounter;

  RequestBuilderCubit createCubit() {
    return RequestBuilderCubit(
      settingsRepository: settingsRepository,
      uuid: uuid,
      debounceDuration: Duration.zero,
    );
  }

  setUp(() {
    idCounter = 0;
    settingsRepository = MockSettingsRepository();
    uuid = MockUuid();

    when(() => settingsRepository.readToken())
        .thenAnswer((_) async => const Success('secret-token'));
    when(() => uuid.v4()).thenAnswer((_) => 'id-${++idCounter}');
  });

  group('RequestBuilderCubit', () {
    test('init checks token presence without storing token value', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.init();
      expect(cubit.state.hasToken, isTrue);

      when(() => settingsRepository.readToken())
          .thenAnswer((_) async => const Success(null));
      await cubit.init();
      expect(cubit.state.hasToken, isFalse);
    });

    test('setMethod clears bodyError when switching to GET or DELETE', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      cubit
        ..setMethod(HttpMethodType.post)
        ..setBody('{invalid json');
      expect(cubit.state.bodyError, isNotNull);

      cubit.setMethod(HttpMethodType.get);
      expect(cubit.state.bodyError, isNull);
      expect(cubit.state.isBodyEditable, isFalse);
    });

    test('invalid URL sets urlError and buildRequest returns null', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      cubit.setUrl('invalid-url');
      expect(cubit.state.urlError, isNotNull);

      final built = cubit.buildRequest();
      expect(built, isNull);
      expect(cubit.state.status, RequestBuilderStatus.invalid);
    });

    test(
      'invalid JSON body sets bodyError on POST and buildRequest returns null',
      () {
        final cubit = createCubit();
        addTearDown(cubit.close);

        cubit
          ..setMethod(HttpMethodType.post)
          ..setUrl('https://api.example.com/users')
          ..setBody('{broken');

        expect(cubit.state.bodyError, AppStrings.invalidJsonError);
        expect(cubit.buildRequest(), isNull);

        cubit.setBody('{"name":"Ada"}');
        cubit.formatBody();
        expect(cubit.state.bodyError, isNull);
        expect(cubit.state.body, '{\n  "name": "Ada"\n}');
      },
    );

    test('detects duplicate header keys and clears error on toggleHeader', () {
      final cubit = createCubit();
      addTearDown(cubit.close);

      cubit
        ..setUrl('https://api.example.com/users')
        ..addHeader(key: 'Accept', value: 'application/json')
        ..addHeader(key: 'accept', value: 'text/plain');

      expect(cubit.state.headerErrors.length, 1);
      expect(cubit.state.headerErrors['id-2'], AppStrings.duplicateHeaderError);
      expect(cubit.buildRequest(), isNull);

      cubit.toggleHeader('id-2');
      expect(cubit.state.headerErrors, isEmpty);
      expect(cubit.state.isValid, isTrue);
    });

    test(
      'buildRequest returns valid RequestModel and loadFromRequest hydrates',
      () {
        final cubit = createCubit();
        addTearDown(cubit.close);

        cubit
          ..setMethod(HttpMethodType.put)
          ..setUrl('  https://api.example.com/users/1  ')
          ..addHeader(key: 'Content-Type', value: 'application/json')
          ..setBody('{"active":true}');

        final built = cubit.buildRequest();
        expect(built, isNotNull);
        expect(built!.method, HttpMethodType.put);
        expect(built.url, 'https://api.example.com/users/1');
        expect(built.headers.length, 1);
        expect(built.body, '{"active":true}');

        final savedRequest = RequestModel(
          id: 'old-id',
          method: HttpMethodType.delete,
          url: 'https://api.example.com/users/99',
          headers: const [HeaderModel(id: 'h1', key: 'X-Trace', value: 'abc')],
          createdAt: DateTime(2026),
        );
        cubit.loadFromRequest(savedRequest);
        expect(cubit.state.method, HttpMethodType.delete);
        expect(cubit.state.url, 'https://api.example.com/users/99');
        expect(cubit.state.headers.length, 1);
        expect(cubit.state.isValid, isTrue);
      },
    );
  });
}
