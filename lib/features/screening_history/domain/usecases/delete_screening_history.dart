import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/screening_history/domain/repositories/screening_history_repository.dart';

class DeleteScreeningHistoryParams {
  final String id;

  const DeleteScreeningHistoryParams({required this.id});
}

class DeleteScreeningHistory
    implements UseCase<Either<Failure, void>, DeleteScreeningHistoryParams> {
  final ScreeningHistoryRepository repository;

  const DeleteScreeningHistory(this.repository);

  @override
  Future<Either<Failure, void>> call(
    DeleteScreeningHistoryParams params,
  ) async {
    return repository.deleteHistory(params.id);
  }
}
