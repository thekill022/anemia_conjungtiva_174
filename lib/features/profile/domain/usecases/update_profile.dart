import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';
import 'package:final_ucp/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfileParams extends Equatable {
  final String name;
  final String email;
  final Gender gender;
  final DateTime dateOfBirth;

  const UpdateProfileParams({
    required this.name,
    required this.email,
    required this.gender,
    required this.dateOfBirth,
  });

  @override
  List<Object?> get props => [name, email, gender, dateOfBirth];
}

class UpdateProfile
    implements UseCase<Either<Failure, ProfileEntity>, UpdateProfileParams> {
  final ProfileRepository repository;

  const UpdateProfile(this.repository);

  @override
  Future<Either<Failure, ProfileEntity>> call(
    UpdateProfileParams params,
  ) async {
    return repository.updateProfile(
      name: params.name,
      email: params.email,
      gender: params.gender,
      dateOfBirth: params.dateOfBirth,
    );
  }
}
