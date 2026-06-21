import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/anemia_screening/domain/repositories/screening_repository.dart';

class CombineScreeningScoresParams extends Equatable {
  final double imageScore;
  final double questionnaireScore;
  final List<QuestionnaireAnswer> answers;
  final String? imagePath;

  const CombineScreeningScoresParams({
    required this.imageScore,
    required this.questionnaireScore,
    required this.answers,
    this.imagePath,
  });

  @override
  List<Object?> get props => [
        imageScore,
        questionnaireScore,
        answers,
        imagePath,
      ];
}

class CombineScreeningScores
    implements UseCase<Either<Failure, ScreeningResultEntity>, CombineScreeningScoresParams> {
  final ScreeningRepository repository;

  const CombineScreeningScores(this.repository);

  @override
  Future<Either<Failure, ScreeningResultEntity>> call(
    CombineScreeningScoresParams params,
  ) async {
    return repository.combineScores(
      imageScore: params.imageScore,
      questionnaireScore: params.questionnaireScore,
      answers: params.answers,
      imagePath: params.imagePath,
    );
  }
}
