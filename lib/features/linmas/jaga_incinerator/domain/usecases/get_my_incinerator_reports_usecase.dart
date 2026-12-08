import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';

class GetMyIncineratorReportsUseCase {
  final JagaIncineratorRepository _repository;

  const GetMyIncineratorReportsUseCase(this._repository);

  Future<Either<Failure, IncineratorReportPageEntity>> call({
    int page = 1,
    int perPage = 10,
    IncineratorReportStatus? status,
    IncineratorConditionStatus? condition,
    String? districtId,
    String? search,
  }) {
    return _repository.getMyReports(
      page: page,
      perPage: perPage,
      status: status,
      condition: condition,
      districtId: districtId,
      search: search,
    );
  }
}
