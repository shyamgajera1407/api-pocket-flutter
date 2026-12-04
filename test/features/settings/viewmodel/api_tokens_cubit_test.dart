import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/network/api_result.dart';
import 'package:api_pocket/data/models/settings/api_token_model.dart';
import 'package:api_pocket/data/repositories/settings_repository.dart';
import 'package:api_pocket/features/settings/viewmodel/api_tokens_cubit.dart';
import 'package:api_pocket/features/settings/viewmodel/api_tokens_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository settingsRepository;

  final prodToken = ApiTokenModel(
    id: 'tok-1',
    title: 'Production',
    token: 'prod-secret-1234',
    isActive: true,
    createdAt: DateTime(2026, 12, 4),
  );
  final stagingToken = ApiTokenModel(
    id: 'tok-2',
    title: 'Staging',
    token: 'stage-secret-5678',
    isActive: false,
    createdAt: DateTime(2026, 12, 4),
  );

  setUp(() {
    settingsRepository = MockSettingsRepository();
  });

  ApiTokensCubit createCubit() =>
      ApiTokensCubit(settingsRepository: settingsRepository);

  group('ApiTokensCubit', () {
    test('loadTokens loads saved tokens cleanly', () async {
      when(() => settingsRepository.getTokens())
          .thenAnswer((_) async => Success([prodToken, stagingToken]));

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.loadTokens();

      expect(cubit.state.status, ApiTokensStatus.loaded);
      expect(cubit.state.tokens, [prodToken, stagingToken]);
    });

    test('saveToken, setActiveToken, and deleteToken update token list and feedback', () async {
      when(() => settingsRepository.getTokens())
          .thenAnswer((_) async => Success([prodToken]));
      when(
        () => settingsRepository.saveNamedToken(
          id: null,
          title: 'Staging',
          token: 'stage-secret-5678',
          setActive: true,
        ),
      ).thenAnswer(
        (_) async => Success([
          stagingToken.copyWith(isActive: true),
          prodToken.copyWith(isActive: false),
        ]),
      );
      when(() => settingsRepository.setActiveToken('tok-1'))
          .thenAnswer((_) async => Success([prodToken, stagingToken]));
      when(() => settingsRepository.deleteTokenById('tok-2'))
          .thenAnswer((_) async => Success([prodToken]));

      final cubit = createCubit();
      addTearDown(cubit.close);
      await cubit.loadTokens();

      expect(await cubit.saveToken(title: ' ', token: 'abc'), isFalse);
      expect(cubit.state.feedbackMessage, AppStrings.tokenTitleEmptyError);

      expect(
        await cubit.saveToken(title: 'Staging', token: 'stage-secret-5678'),
        isTrue,
      );
      expect(cubit.state.tokens.length, 2);
      expect(cubit.state.feedbackMessage, AppStrings.tokenSavedFeedback);

      expect(await cubit.setActiveToken('tok-1'), isTrue);
      expect(
        cubit.state.tokens.firstWhere((t) => t.id == 'tok-1').isActive,
        isTrue,
      );
      expect(cubit.state.feedbackMessage, AppStrings.tokenActivatedFeedback);

      expect(await cubit.deleteToken('tok-2'), isTrue);
      expect(cubit.state.tokens, [prodToken]);
      expect(cubit.state.feedbackMessage, AppStrings.tokenRemovedFeedback);
    });
  });
}
