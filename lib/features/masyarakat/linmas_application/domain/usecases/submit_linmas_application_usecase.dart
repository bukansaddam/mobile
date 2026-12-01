import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/repositories/linmas_application_repository.dart';

class SubmitLinmasApplicationUsecase {
  final LinmasApplicationRepository _repository;

  const SubmitLinmasApplicationUsecase(this._repository);

  Future<Either<Failure, LinmasApplicationEntity>> call(
    SubmitLinmasApplicationParams params,
  ) {
    return _repository.submitApplication(params);
  }
}
