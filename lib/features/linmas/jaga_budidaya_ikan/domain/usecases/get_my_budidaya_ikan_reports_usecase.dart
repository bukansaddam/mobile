import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';

class GetMyBudidayaIkanReportsUseCase {
  final JagaBudidayaIkanRepository _repository;

  GetMyBudidayaIkanReportsUseCase(this._repository);

  Future<Either<Failure, BudidayaIkanReportPageEntity>> call({
    int page = 1,
    int perPage = 10,
    BudidayaIkanReportStatus? status,
    BudidayaIkanConditionStatus? condition,
    BudidayaIkanFishType? fishType,
    String? districtId,
    String? search,
  }) {
    return _repository.getMyReports(
      page: page,
      perPage: perPage,
      status: status,
      condition: condition,
      fishType: fishType,
      districtId: districtId,
      search: search,
    );
  }
}
