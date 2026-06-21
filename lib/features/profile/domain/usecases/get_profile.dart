import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';
import 'package:final_ucp/features/profile/domain/repositories/profile_repository.dart';

class GetProfile implements UseCase<Either<Failure, ProfileEntity>, NoParams> {
  final ProfileRepository repository;

  const GetProfile(this.repository);

  @override
  Future<Either<Failure, ProfileEntity>> call(NoParams params) async {
    return repository.getProfile();
  }
}
