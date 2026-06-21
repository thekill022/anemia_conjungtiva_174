import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/profile/data/models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();

  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient apiClient;

  const ProfileRemoteDataSourceImpl(this.apiClient);

  @override
  Future<ProfileModel> getProfile() async {
    final response = await apiClient.get<Map<String, dynamic>>('/users/profile');
    return ProfileModel.fromJson(response);
  }

  @override
  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/users/profile',
      body: {
        'name': name,
        'email': email,
      },
    );
    return ProfileModel.fromJson(response);
  }
}
