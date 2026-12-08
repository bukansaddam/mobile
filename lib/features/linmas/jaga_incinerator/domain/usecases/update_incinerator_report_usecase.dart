import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';

class UpdateIncineratorReportUseCase {
  final JagaIncineratorRepository _repository;

  const UpdateIncineratorReportUseCase(this._repository);

  Future<Either<Failure, IncineratorReportEntity>> call({
    required int id,
    required IncineratorReportSubmissionParams params,
  }) {
    return _repository.updateReport(id: id, params: params);
  }
}
