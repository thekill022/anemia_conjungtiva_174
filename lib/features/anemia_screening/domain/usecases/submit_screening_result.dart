import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/anemia_screening/domain/repositories/screening_repository.dart';

class SubmitScreeningResult
    implements UseCase<Either<Failure, void>, ScreeningResultEntity> {
  final ScreeningRepository repository;

  const SubmitScreeningResult(this.repository);

  @override
  Future<Either<Failure, void>> call(ScreeningResultEntity params) async {
    return repository.submitScreeningResult(params);
  }
}
