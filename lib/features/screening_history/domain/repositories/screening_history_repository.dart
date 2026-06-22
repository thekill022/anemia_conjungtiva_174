import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';

abstract class ScreeningHistoryRepository {
  Future<Either<Failure, List<ScreeningHistoryEntity>>> getHistory({
    required int page,
    required int limit,
  });

  Future<Either<Failure, ScreeningResultEntity>> getHistoryDetail(String id);

  Future<Either<Failure, void>> deleteHistory(String id);
}
