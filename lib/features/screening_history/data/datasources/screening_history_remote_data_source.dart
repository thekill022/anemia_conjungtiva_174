import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/screening_history/data/models/screening_history_detail_model.dart';
import 'package:final_ucp/features/screening_history/data/models/screening_history_model.dart';

abstract class ScreeningHistoryRemoteDataSource {
  Future<List<ScreeningHistoryModel>> getHistory();

  Future<ScreeningHistoryDetailModel> getHistoryDetail(String id);
}

class ScreeningHistoryRemoteDataSourceImpl
    implements ScreeningHistoryRemoteDataSource {
  final ApiClient apiClient;

  const ScreeningHistoryRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<ScreeningHistoryModel>> getHistory() async {
    final response = await apiClient.get<List<dynamic>>('/screenings');

    return response
        .map((item) => ScreeningHistoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ScreeningHistoryDetailModel> getHistoryDetail(String id) async {
    final response = await apiClient.get<Map<String, dynamic>>('/screenings/$id');

    return ScreeningHistoryDetailModel.fromJson(response);
  }
}
