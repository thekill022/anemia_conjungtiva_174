import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';

abstract class ScreeningRepository {
  Future<Either<Failure, double>> classifyImage(String imagePath);

  Future<Either<Failure, double>> predictFromQuestionnaire(
    List<QuestionnaireAnswer> answers,
  );

  Future<Either<Failure, ScreeningResultEntity>> combineScores({
    required double imageScore,
    required double questionnaireScore,
    required List<QuestionnaireAnswer> answers,
    String? imagePath,
  });

  Future<Either<Failure, void>> submitScreeningResult(
    ScreeningResultEntity result,
  );
}
