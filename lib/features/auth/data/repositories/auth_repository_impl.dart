import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/exceptions.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:final_ucp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:final_ucp/features/auth/data/models/user_model.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';
import 'package:final_ucp/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const _restoredSessionUser = UserEntity(
    id: '',
    name: 'Pengguna',
    email: '',
  );

  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final ApiClient apiClient;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.apiClient,
  });

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    return _authenticate(
      () => remoteDataSource.login(email: email, password: password),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> register({
    required String name,
    required String email,
    required String password,
    required Gender gender,
    required DateTime dateOfBirth,
  }) async {
    return _authenticate(
      () => remoteDataSource.register(
        name: name,
        email: email,
        password: password,
        gender: _genderToApiValue(gender),
        dateOfBirth: dateOfBirth,
      ),
    );
  }

  String _genderToApiValue(Gender gender) {
    switch (gender) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
    }
  }

  Future<Either<Failure, UserEntity>> _authenticate(
    Future<(UserModel, String)> Function() authFn,
  ) async {
    try {
      final (userModel, token) = await authFn();
      await localDataSource.setToken(token);
      apiClient.setAuthToken(token);
      return Right(userModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } on FormatException catch (e) {
      return Left(ServerFailure(e.message, 0));
    } catch (e) {
      return Left(NetworkFailure('Terjadi kesalahan: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final token = await localDataSource.getToken();
      if (token == null || token.isEmpty) {
        return const Right(null);
      }

      apiClient.setAuthToken(token);
      return const Right(_restoredSessionUser);
    } on ServerException catch (e) {
      if (e.statusCode == 401) {
        await localDataSource.clearToken();
        apiClient.clearAuthToken();
        return const Right(null);
      }
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } on FormatException catch (e) {
      return Left(ServerFailure(e.message, 0));
    } catch (e) {
      return Left(NetworkFailure('Terjadi kesalahan: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDataSource.clearToken();
      apiClient.clearAuthToken();
      return const Right(null);
    } catch (e) {
      return Left(NetworkFailure('Gagal logout: ${e.toString()}'));
    }
  }
}
