import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';

class CreateBudidayaIkanReportUseCase {
  final JagaBudidayaIkanRepository _repository;

  CreateBudidayaIkanReportUseCase(this._repository);

  Future<Either<Failure, BudidayaIkanReportEntity>> call(
    BudidayaIkanReportSubmissionParams params,
  ) {
    return _repository.createReport(params);
  }
}
