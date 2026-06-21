import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/entities/health_facility_entity.dart';
import 'package:final_ucp/features/health_facility_recommendation/domain/repositories/health_facility_repository.dart';
import 'package:geolocator/geolocator.dart';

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
        UseCase<Either<Failure, List<HealthFacility>>,
            GetNearbyHealthFacilitiesParams> {
  final HealthFacilityRepository repository;

  GetNearbyHealthFacilities(this.repository);

  @override
  Future<Either<Failure, List<HealthFacility>>> call(
      GetNearbyHealthFacilitiesParams params) async {
    double lat;
    double lon;

    if (params.lat != null && params.lon != null) {
      lat = params.lat!;
      lon = params.lon!;
    } else {
      // Ambil lokasi saat ini jika tidak diberikan
      try {
        final position = await _getCurrentPosition();
        lat = position.latitude;
        lon = position.longitude;
      } catch (e) {
        return Left(LocationFailure(e.toString()));
      }
    }

    return repository.getNearbyFacilities(
      lat: lat,
      lon: lon,
      radius: params.radius,
      categories: params.categories,
    );
  }

  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Layanan lokasi tidak aktif');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi ditolak');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi ditolak permanen');
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );
  }
}
