import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/screening_history/data/models/screening_history_detail_model.dart';
import 'package:final_ucp/features/screening_history/data/models/screening_history_model.dart';

abstract class ScreeningHistoryRemoteDataSource {
  Future<List<ScreeningHistoryModel>> getHistory({
    required int page,
    required int limit,
  });

  Future<ScreeningHistoryDetailModel> getHistoryDetail(String id);

  Future<void> deleteHistory(String id);
}

class ScreeningHistoryRemoteDataSourceImpl
    implements ScreeningHistoryRemoteDataSource {
  final ApiClient apiClient;

  const ScreeningHistoryRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<ScreeningHistoryModel>> getHistory({
    required int page,
    required int limit,
  }) async {
    final response = await apiClient.get<Map<String, dynamic>>(
      '/screenings',
      queryParameters: {
        'page': page.toString(),
        'limit': limit.toString(),
      },
    );

    final items = response['items'] as List<dynamic>? ?? [];
    return items
        .map((item) => ScreeningHistoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ScreeningHistoryDetailModel> getHistoryDetail(String id) async {
    final response = await apiClient.get<Map<String, dynamic>>('/screenings/$id');

    return ScreeningHistoryDetailModel.fromJson(response);
  }

  @override
  Future<void> deleteHistory(String id) async {
    await apiClient.delete<dynamic>('/screenings/$id');
  }
}
