import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';

class GetIncineratorReportDetailUseCase {
  final JagaIncineratorRepository _repository;

  const GetIncineratorReportDetailUseCase(this._repository);

  Future<Either<Failure, IncineratorReportEntity>> call(int id) {
    return _repository.getReportDetail(id);
  }
}
