import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:final_ucp/core/network/api_client.dart';
import 'package:final_ucp/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:final_ucp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:final_ucp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAuthLocalDataSource extends Mock implements AuthLocalDataSource {}

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late AuthRepositoryImpl repository;
  late MockAuthRemoteDataSource remoteDataSource;
  late MockAuthLocalDataSource localDataSource;
  late MockApiClient apiClient;

  setUp(() {
    remoteDataSource = MockAuthRemoteDataSource();
    localDataSource = MockAuthLocalDataSource();
    apiClient = MockApiClient();

    repository = AuthRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      apiClient: apiClient,
    );
  });

  group('getCurrentUser', () {
    test('returns null when token is not saved', () async {
      when(() => localDataSource.getToken()).thenAnswer((_) async => null);

      final result = await repository.getCurrentUser();

      expect(result, const Right(null));
      verifyNever(() => apiClient.setAuthToken(any()));
      verifyNever(() => remoteDataSource.getCurrentUser());
    });

    test('returns restored user when token is saved', () async {
      when(() => localDataSource.getToken()).thenAnswer((_) async => 'jwt');
      when(() => apiClient.setAuthToken('jwt')).thenReturn(null);

      final result = await repository.getCurrentUser();

      expect(
        result,
        const Right(UserEntity(id: '', name: 'Pengguna', email: '')),
      );
      verify(() => apiClient.setAuthToken('jwt')).called(1);
      verifyNever(() => remoteDataSource.getCurrentUser());
    });
  });
}
