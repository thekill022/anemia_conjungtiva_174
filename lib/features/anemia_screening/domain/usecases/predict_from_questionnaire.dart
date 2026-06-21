import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/anemia_screening/domain/repositories/screening_repository.dart';

class PredictFromQuestionnaireParams extends Equatable {
  final List<QuestionnaireAnswer> answers;

  const PredictFromQuestionnaireParams({required this.answers});

  @override
  List<Object?> get props => [answers];
}

class PredictFromQuestionnaire
    implements UseCase<Either<Failure, double>, PredictFromQuestionnaireParams> {
  final ScreeningRepository repository;

  const PredictFromQuestionnaire(this.repository);

  @override
  Future<Either<Failure, double>> call(PredictFromQuestionnaireParams params) async {
    return repository.predictFromQuestionnaire(params.answers);
  }
}
