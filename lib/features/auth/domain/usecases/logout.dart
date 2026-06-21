import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/auth/domain/repositories/auth_repository.dart';

class Logout implements UseCase<Either<Failure, void>, NoParams> {
  final AuthRepository repository;

  const Logout(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return repository.logout();
  }
}
