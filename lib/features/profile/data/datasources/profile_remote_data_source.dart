import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/profile/data/models/profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();

  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
    required String gender,
    required DateTime dateOfBirth,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient apiClient;

  const ProfileRemoteDataSourceImpl(this.apiClient);

  @override
  Future<ProfileModel> getProfile() async {
    final response = await apiClient.get<Map<String, dynamic>>('/auth/profile');
    return ProfileModel.fromJson(response);
  }

  @override
  Future<ProfileModel> updateProfile({
    required String name,
    required String email,
    required String gender,
    required DateTime dateOfBirth,
  }) async {
    final response = await apiClient.put<Map<String, dynamic>>(
      '/auth/profile',
      body: {
        'name': name,
        'email': email,
        'gender': gender,
        'date_of_birth': _formatDateOnly(dateOfBirth),
      },
    );
    return ProfileModel.fromJson(response);
  }

  String _formatDateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
