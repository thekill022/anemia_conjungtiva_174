import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/auth/domain/entities/user_entity.dart';
import 'package:final_ucp/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUser implements UseCase<Either<Failure, UserEntity?>, NoParams> {
  final AuthRepository repository;

  const GetCurrentUser(this.repository);

  @override
  Future<Either<Failure, UserEntity?>> call(NoParams params) async {
    return repository.getCurrentUser();
  }
}
