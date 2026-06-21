import 'package:dartz/dartz.dart';
import 'package:final_ucp/core/errors/failures.dart';
import 'package:final_ucp/core/usecases/usecase.dart';
import 'package:final_ucp/features/anemia_screening/domain/repositories/screening_repository.dart';

class ClassifyImageParams {
  final String imagePath;

  const ClassifyImageParams({required this.imagePath});
}

class ClassifyImage implements UseCase<Either<Failure, double>, ClassifyImageParams> {
  final ScreeningRepository repository;

  const ClassifyImage(this.repository);

  @override
  Future<Either<Failure, double>> call(ClassifyImageParams params) async {
    return repository.classifyImage(params.imagePath);
  }
}
