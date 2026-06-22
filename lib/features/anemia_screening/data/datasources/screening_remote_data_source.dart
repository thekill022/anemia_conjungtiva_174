import 'package:final_ucp/core/constants/api_config.dart';
import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/anemia_screening/data/models/screening_result_model.dart';

abstract class ScreeningRemoteDataSource {
  Future<void> submitScreeningResult(ScreeningResultModel result);
}

class ScreeningRemoteDataSourceImpl implements ScreeningRemoteDataSource {
  final ApiClient apiClient;

  const ScreeningRemoteDataSourceImpl(this.apiClient);

  @override
  Future<void> submitScreeningResult(ScreeningResultModel result) async {
    // Use <dynamic> so the ApiClient doesn't try to cast the response body to
    // void, which would fail if the server returns the created object.
    await apiClient.post<dynamic>(
      '/screenings',
      body: result.toJson(),
      timeout: ApiConfig.uploadTimeout,
      retryable: false,
    );
  }
}
