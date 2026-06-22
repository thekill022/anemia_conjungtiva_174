import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/exceptions.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/anemia_screening/domain/entities/screening_result_entity.dart';
import 'package:final_ucp/features/screening_history/data/datasources/screening_history_remote_data_source.dart';
import 'package:final_ucp/features/screening_history/domain/entities/screening_history_entity.dart';
import 'package:final_ucp/features/screening_history/domain/repositories/screening_history_repository.dart';

class ScreeningHistoryRepositoryImpl implements ScreeningHistoryRepository {
  final ScreeningHistoryRemoteDataSource remoteDataSource;

  const ScreeningHistoryRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<ScreeningHistoryEntity>>> getHistory({
    required int page,
    required int limit,
  }) async {
    try {
      final models = await remoteDataSource.getHistory(page: page, limit: limit);
      return Right(models.map((model) => model.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(NetworkFailure('Gagal memuat riwayat: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, ScreeningResultEntity>> getHistoryDetail(
    String id,
  ) async {
    try {
      final model = await remoteDataSource.getHistoryDetail(id);
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(NetworkFailure('Gagal memuat detail: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteHistory(String id) async {
    try {
      await remoteDataSource.deleteHistory(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(NetworkFailure('Gagal menghapus riwayat: ${e.toString()}'));
    }
  }
}
