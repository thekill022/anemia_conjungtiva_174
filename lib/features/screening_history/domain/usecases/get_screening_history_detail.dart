import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/repositories/screening_history_repository.dart';

class GetScreeningHistoryDetailParams extends Equatable {
  final String id;

  const GetScreeningHistoryDetailParams({required this.id});

  @override
  List<Object?> get props => [id];
}

class GetScreeningHistoryDetail
    implements
        UseCase<Either<Failure, ScreeningResultEntity>,
            GetScreeningHistoryDetailParams> {
  final ScreeningHistoryRepository repository;

  const GetScreeningHistoryDetail(this.repository);

  @override
  Future<Either<Failure, ScreeningResultEntity>> call(
    GetScreeningHistoryDetailParams params,
  ) async {
    return repository.getHistoryDetail(params.id);
  }
}
