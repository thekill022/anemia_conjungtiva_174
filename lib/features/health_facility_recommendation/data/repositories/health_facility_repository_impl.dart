import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/exceptions.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/health_facility_recommendation/data/datasources/health_facility_remote_data_source.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/repositories/health_facility_repository.dart';

class HealthFacilityRepositoryImpl implements HealthFacilityRepository {
  final HealthFacilityRemoteDataSource remoteDataSource;

  HealthFacilityRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<HealthFacility>>> getNearbyFacilities({
    required double lat,
    required double lon,
    required int radius,
    List<String>? categories,
  }) async {
    try {
      final models = await remoteDataSource.getNearbyFacilities(
        lat: lat,
        lon: lon,
        radius: radius,
        categories: categories,
      );

      final entities = models.map((model) => model.toEntity()).toList();

      return Right(entities);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(const NetworkFailure('Gagal memuat data fasilitas kesehatan'));
    }
  }
}
