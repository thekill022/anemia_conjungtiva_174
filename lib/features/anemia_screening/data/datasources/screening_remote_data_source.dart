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
    await apiClient.post(
      '/screenings',
      body: result.toJson(),
      timeout: ApiConfig.uploadTimeout,
      retryable: false,
    );
  }
}
