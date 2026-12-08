import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';

class DeleteIncineratorReportUseCase {
  final JagaIncineratorRepository _repository;

  const DeleteIncineratorReportUseCase(this._repository);

  Future<Either<Failure, void>> call(int id) {
    return _repository.deleteReport(id);
  }
}
