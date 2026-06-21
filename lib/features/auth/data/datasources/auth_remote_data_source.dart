import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<(UserModel, String)> login({
    required String email,
    required String password,
  });

  Future<(UserModel, String)> register({
    required String name,
    required String email,
    required String password,
  });

  Future<UserModel> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final ApiClient apiClient;

  const AuthRemoteDataSourceImpl(this.apiClient);

  @override
  Future<(UserModel, String)> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    return _parseAuthResponse(response);
  }

  @override
  Future<(UserModel, String)> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
      },
    );

    return _parseAuthResponse(response);
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await apiClient.get<Map<String, dynamic>>('/auth/me');

    return UserModel.fromJson(response);
  }

  (UserModel, String) _parseAuthResponse(Map<String, dynamic> response) {
    final token = response['token']?.toString();
    final userData = response['user'];

    if (token == null || token.isEmpty) {
      throw const FormatException('Token tidak ditemukan dalam response');
    }

    if (userData is! Map<String, dynamic>) {
      throw const FormatException('Data user tidak valid');
    }

    return (UserModel.fromJson(userData), token);
  }
}
