import 'package:final_ucp/core/constants/api_config.dart';
import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/health_facility_recommendation/data/models/health_facility_model.dart';

abstract class HealthFacilityRemoteDataSource {
  Future<List<HealthFacilityModel>> getNearbyFacilities({
    required double lat,
    required double lon,
    required int radius,
    List<String>? categories,
  });
}

class HealthFacilityRemoteDataSourceImpl
    implements HealthFacilityRemoteDataSource {
  final ApiClient apiClient;

  HealthFacilityRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<HealthFacilityModel>> getNearbyFacilities({
    required double lat,
    required double lon,
    required int radius,
    List<String>? categories,
  }) async {
    final queryParams = {
      'lat': lat.toString(),
      'lon': lon.toString(),
      'radius': radius.toString(),
      if (categories != null && categories.isNotEmpty)
        'categories': categories.join(','),
    };

    final response = await apiClient.get(
      '/health-facilities/nearby',
      queryParameters: queryParams,
      timeout: ApiConfig.facilitySearchTimeout,
      retryable: false,
    );

    if (response is List) {
      return response
          .map(
            (item) =>
                HealthFacilityModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }

    throw const FormatException('Invalid response format');
  }
}
