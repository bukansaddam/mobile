import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';

class GetBudidayaIkanReportDetailUseCase {
  final JagaBudidayaIkanRepository _repository;

  GetBudidayaIkanReportDetailUseCase(this._repository);

  Future<Either<Failure, BudidayaIkanReportEntity>> call(int id) {
    return _repository.getReportDetail(id);
  }
}
