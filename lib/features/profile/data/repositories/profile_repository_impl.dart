import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/exceptions.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:final_ucp/features/profile/data/models/profile_model.dart';
import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';
import 'package:final_ucp/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  const ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, ProfileEntity>> getProfile() async {
    return _handleProfileRequest(() => remoteDataSource.getProfile());
  }

  @override
  Future<Either<Failure, ProfileEntity>> updateProfile({
    required String name,
    required String email,
    required Gender gender,
    required DateTime dateOfBirth,
  }) async {
    return _handleProfileRequest(
      () => remoteDataSource.updateProfile(
        name: name,
        email: email,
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

  Future<Either<Failure, ProfileEntity>> _handleProfileRequest(
    Future<ProfileModel> Function() requestFn,
  ) async {
    try {
      final model = await requestFn();
      return Right(model.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ApiTimeoutException catch (e) {
      return Left(TimeoutFailure(e.message));
    } catch (e) {
      return Left(NetworkFailure('Gagal memuat profil: ${e.toString()}'));
    }
  }
}
