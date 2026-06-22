import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/repositories/health_facility_repository.dart';

class GetNearbyHealthFacilitiesParams {
  final double? lat;
  final double? lon;
  final int radius;
  final List<String>? categories;

  GetNearbyHealthFacilitiesParams({
    this.lat,
    this.lon,
    required this.radius,
    this.categories,
  });
}

class GetNearbyHealthFacilities
    implements
        UseCase<
          Either<Failure, List<HealthFacility>>,
          GetNearbyHealthFacilitiesParams
        > {
  final HealthFacilityRepository repository;

  GetNearbyHealthFacilities(this.repository);

  @override
  Future<Either<Failure, List<HealthFacility>>> call(
    GetNearbyHealthFacilitiesParams params,
  ) async {
    if (params.lat == null || params.lon == null) {
      return const Left(LocationFailure('Lokasi pengguna belum tersedia'));
    }

    return repository.getNearbyFacilities(
      lat: params.lat!,
      lon: params.lon!,
      radius: params.radius,
      categories: params.categories,
    );
  }
}
