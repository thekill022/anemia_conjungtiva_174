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
    required String gender,
    required DateTime dateOfBirth,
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
      body: {'email': email, 'password': password},
    );

    return _parseAuthResponse(response);
  }

  @override
  Future<(UserModel, String)> register({
    required String name,
    required String email,
    required String password,
    required String gender,
    required DateTime dateOfBirth,
  }) async {
    final response = await apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'gender': gender,
        'date_of_birth': _formatDateOnly(dateOfBirth),
      },
    );

    return _parseAuthResponse(response);
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final response = await apiClient.get<Map<String, dynamic>>('/auth/me');

    return UserModel.fromJson(_extractUserData(response));
  }

  String _formatDateOnly(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  (UserModel, String) _parseAuthResponse(Map<String, dynamic> response) {
    final payload = _unwrapData(response);
    final token = _extractToken(payload) ?? _extractToken(response);
    final userData = _extractUserData(payload);

    if (token == null || token.isEmpty) {
      throw const FormatException('Token tidak ditemukan dalam response');
    }

    return (UserModel.fromJson(userData), token);
  }

  Map<String, dynamic> _unwrapData(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) {
      return data;
    }
    return response;
  }

  String? _extractToken(Map<String, dynamic> response) {
    for (final key in ['token', 'access_token', 'accessToken']) {
      final value = response[key]?.toString();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }

    for (final key in ['authorization', 'authorisation']) {
      final value = response[key];
      if (value is Map<String, dynamic>) {
        final token = value['token']?.toString();
        if (token != null && token.isNotEmpty) {
          return token;
        }
      }
    }

    return null;
  }

  Map<String, dynamic> _extractUserData(Map<String, dynamic> response) {
    final userData = response['user'];
    if (userData is Map<String, dynamic>) {
      return userData;
    }

    final data = response['data'];
    if (data is Map<String, dynamic>) {
      final nestedUserData = data['user'];
      if (nestedUserData is Map<String, dynamic>) {
        return nestedUserData;
      }
    }

    if (response.containsKey('email') || response.containsKey('name')) {
      return response;
    }

    throw const FormatException('Data user tidak valid');
  }
}
