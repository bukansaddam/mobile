import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';

class DeleteBudidayaIkanReportUseCase {
  final JagaBudidayaIkanRepository _repository;

  DeleteBudidayaIkanReportUseCase(this._repository);

  Future<Either<Failure, void>> call(int id) {
    return _repository.deleteReport(id);
  }
}
