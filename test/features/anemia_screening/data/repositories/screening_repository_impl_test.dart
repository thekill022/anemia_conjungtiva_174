import 'package:flutter_test/flutter_test.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/mobilenet_inference_service.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/screening_config_data_source.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/screening_remote_data_source.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/xgboost_inference_service.dart';
import 'package:final_ucp/features/anemia_screening/data/repositories/screening_repository_impl.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockMobilenetInferenceService extends Mock
    implements MobilenetInferenceService {}

class MockXgboostInferenceService extends Mock
    implements XgboostInferenceService {}

class MockScreeningRemoteDataSource extends Mock
    implements ScreeningRemoteDataSource {}

class MockScreeningConfigDataSource extends Mock
    implements ScreeningConfigDataSource {}

void main() {
  late ScreeningRepositoryImpl repository;
  late MockMobilenetInferenceService mockMobilenet;
  late MockXgboostInferenceService mockXgboost;
  late MockScreeningRemoteDataSource mockRemote;
  late MockScreeningConfigDataSource mockConfig;

  const tConfig = ScreeningConfig(
    imageWeight: 0.6,
    questionnaireWeight: 0.4,
    lowRiskThreshold: 0.33,
    mediumRiskThreshold: 0.66,
  );

  setUp(() {
    mockMobilenet = MockMobilenetInferenceService();
    mockXgboost = MockXgboostInferenceService();
    mockRemote = MockScreeningRemoteDataSource();
    mockConfig = MockScreeningConfigDataSource();

    repository = ScreeningRepositoryImpl(
      mobilenetService: mockMobilenet,
      xgboostService: mockXgboost,
      remoteDataSource: mockRemote,
      configDataSource: mockConfig,
    );

    when(() => mockConfig.getConfig()).thenAnswer((_) async => tConfig);
  });

  group('combineScores', () {
    const tAnswers = [
      QuestionnaireAnswer(questionId: 'q1', value: 2),
    ];

    test('should return low risk when final score below low threshold', () async {
      final result = await repository.combineScores(
        imageScore: 0.1,
        questionnaireScore: 0.1,
        answers: tAnswers,
      );

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected right'),
        (entity) {
          expect(entity.riskLevel, RiskLevel.low);
          expect(entity.finalScore, closeTo(0.1, 0.001));
        },
      );
    });

    test(
        'should return medium risk when final score between low and medium threshold',
        () async {
      final result = await repository.combineScores(
        imageScore: 0.5,
        questionnaireScore: 0.5,
        answers: tAnswers,
      );

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected right'),
        (entity) {
          expect(entity.riskLevel, RiskLevel.medium);
          expect(entity.finalScore, closeTo(0.5, 0.001));
        },
      );
    });

    test('should return high risk when final score above medium threshold',
        () async {
      final result = await repository.combineScores(
        imageScore: 0.8,
        questionnaireScore: 0.8,
        answers: tAnswers,
      );

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected right'),
        (entity) {
          expect(entity.riskLevel, RiskLevel.high);
          expect(entity.finalScore, closeTo(0.8, 0.001));
        },
      );
    });

    test('should apply weighted average correctly', () async {
      final result = await repository.combineScores(
        imageScore: 0.8,
        questionnaireScore: 0.3,
        answers: tAnswers,
      );

      final expected = (0.8 * 0.6 + 0.3 * 0.4); // 0.6

      result.fold(
        (_) => fail('Expected right'),
        (entity) {
          expect(entity.finalScore, closeTo(expected, 0.001));
          expect(entity.riskLevel, RiskLevel.medium);
        },
      );
    });

    test('should use imagePath when provided', () async {
      const imagePath = '/path/to/image.jpg';

      final result = await repository.combineScores(
        imageScore: 0.1,
        questionnaireScore: 0.1,
        answers: tAnswers,
        imagePath: imagePath,
      );

      result.fold(
        (_) => fail('Expected right'),
        (entity) => expect(entity.imagePath, imagePath),
      );
    });
  });
}
