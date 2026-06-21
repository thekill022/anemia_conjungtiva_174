import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';
import 'package:final_ucp/features/auth/domain/repositories/auth_repository.dart';

class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class Login implements UseCase<Either<Failure, UserEntity>, LoginParams> {
  final AuthRepository repository;

  const Login(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    return repository.login(
      email: params.email,
      password: params.password,
    );
  }
}
