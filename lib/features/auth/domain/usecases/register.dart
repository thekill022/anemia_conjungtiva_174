import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';
import 'package:final_ucp/features/auth/domain/repositories/auth_repository.dart';

class RegisterParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final Gender gender;
  final DateTime dateOfBirth;

  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
    required this.gender,
    required this.dateOfBirth,
  });

  @override
  List<Object?> get props => [name, email, password, gender, dateOfBirth];
}

class Register implements UseCase<Either<Failure, UserEntity>, RegisterParams> {
  final AuthRepository repository;

  const Register(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    return repository.register(
      name: params.name,
      email: params.email,
      password: params.password,
      gender: params.gender,
      dateOfBirth: params.dateOfBirth,
    );
  }
}
