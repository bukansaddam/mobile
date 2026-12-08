import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';

class UpdateBudidayaIkanReportUseCase {
  final JagaBudidayaIkanRepository _repository;

  UpdateBudidayaIkanReportUseCase(this._repository);

  Future<Either<Failure, BudidayaIkanReportEntity>> call({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
  }) {
    return _repository.updateReport(id: id, params: params);
  }
}
