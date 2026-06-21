import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';
import 'package:final_ucp/features/screening_history/domain/repositories/screening_history_repository.dart';

class GetScreeningHistory
    implements UseCase<Either<Failure, List<ScreeningHistoryEntity>>, NoParams> {
  final ScreeningHistoryRepository repository;

  const GetScreeningHistory(this.repository);

  @override
  Future<Either<Failure, List<ScreeningHistoryEntity>>> call(
    NoParams params,
  ) async {
    return repository.getHistory();
  }
}
