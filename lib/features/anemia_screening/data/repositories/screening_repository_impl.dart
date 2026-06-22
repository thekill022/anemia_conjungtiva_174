import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/exceptions.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/mobilenet_inference_service.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/screening_config_data_source.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/screening_remote_data_source.dart';
import 'package:final_ucp/features/anemia_screening/data/datasources/xgboost_inference_service.dart';
import 'package:final_ucp/features/anemia_screening/data/models/screening_result_model.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/anemia_screening/domain/repositories/screening_repository.dart';

class ScreeningRepositoryImpl implements ScreeningRepository {
  final MobilenetInferenceService mobilenetService;
  final XgboostInferenceService xgboostService;
  final ScreeningRemoteDataSource remoteDataSource;
  final ScreeningConfigDataSource configDataSource;

  ScreeningRepositoryImpl({
    required this.mobilenetService,
    required this.xgboostService,
    required this.remoteDataSource,
    required this.configDataSource,
  });

  @override
  Future<Either<Failure, double>> classifyImage(String imagePath) async {
    try {
      final score = await mobilenetService.classify(imagePath);
      return Right(score);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(NetworkFailure('Gagal klasifikasi citra: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, double>> predictFromQuestionnaire(
    List<QuestionnaireAnswer> answers,
  ) async {
    try {
      final score = await xgboostService.predict(answers);
      return Right(score);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(
        NetworkFailure('Gagal prediksi kuesioner: ${e.toString()}'),
      );
    }
  }

  @override
  Future<Either<Failure, ScreeningResultEntity>> combineScores({
    required double imageScore,
    required double questionnaireScore,
    required List<QuestionnaireAnswer> answers,
    String? imagePath,
  }) async {
    try {
      final config = await configDataSource.getConfig();
      final totalWeight = config.imageWeight + config.questionnaireWeight;

      final finalScore = totalWeight == 0
          ? 0.0
          : ((imageScore * config.imageWeight) +
                  (questionnaireScore * config.questionnaireWeight)) /
              totalWeight;

      final riskLevel = _determineRiskLevel(
        finalScore,
        config.lowRiskThreshold,
        config.mediumRiskThreshold,
      );

      return Right(
        ScreeningResultEntity(
          finalScore: finalScore,
          riskLevel: riskLevel,
          recommendation: _getRecommendation(riskLevel),
          screeningResult: _getScreeningResult(riskLevel),
          questionnaireScore: questionnaireScore,
          eyeScore: imageScore,
          answers: answers,
          createdAt: DateTime.now(),
        ),
      );
    } catch (e) {
      return Left(
        NetworkFailure('Gagal menggabungkan skor: ${e.toString()}'),
      );
    }
  }

  RiskLevel _determineRiskLevel(
    double score,
    double lowThreshold,
    double mediumThreshold,
  ) {
    if (score < lowThreshold) {
      return RiskLevel.low;
    } else if (score < mediumThreshold) {
      return RiskLevel.medium;
    } else {
      return RiskLevel.high;
    }
  }

  String _getRecommendation(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'Tetap jaga pola makan bergizi seimbang dengan konsumsi makanan kaya zat besi';
      case RiskLevel.medium:
        return 'Disarankan untuk memeriksakan diri ke fasilitas kesehatan terdekat';
      case RiskLevel.high:
        return 'Segera kunjungi fasilitas kesehatan untuk pemeriksaan hemoglobin lengkap';
    }
  }

  String _getScreeningResult(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return 'NORMAL';
      case RiskLevel.medium:
        return 'MODERATE';
      case RiskLevel.high:
        return 'HIGH_RISK';
    }
  }

  @override
  Future<Either<Failure, void>> submitScreeningResult(
    ScreeningResultEntity result,
  ) async {
    try {
      final model = ScreeningResultModel.fromEntity(result);
      await remoteDataSource.submitScreeningResult(model);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(
        NetworkFailure('Gagal menyimpan hasil skrining: ${e.toString()}'),
      );
    }
  }
}
