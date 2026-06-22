import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';
import 'package:final_ucp/features/screening_history/domain/repositories/screening_history_repository.dart';

class GetScreeningHistoryParams {
  final int page;
  final int limit;

  const GetScreeningHistoryParams({
    this.page = 1,
    this.limit = 10,
  });
}

class GetScreeningHistory
    implements UseCase<Either<Failure, List<ScreeningHistoryEntity>>, GetScreeningHistoryParams> {
  final ScreeningHistoryRepository repository;

  const GetScreeningHistory(this.repository);

  @override
  Future<Either<Failure, List<ScreeningHistoryEntity>>> call(
    GetScreeningHistoryParams params,
  ) async {
    return repository.getHistory(page: params.page, limit: params.limit);
  }
}
