import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';

abstract class HealthFacilityRepository {
  Future<Either<Failure, List<HealthFacility>>> getNearbyFacilities({
    required double lat,
    required double lon,
    required int radius,
    List<String>? categories,
  });
}
