import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/repositories/jaga_tanah_repository.dart';

/// Usecase untuk menghapus laporan Jaga Tanah yang masih berstatus awal.
class DeleteJagaTanahReportUsecase {
  final JagaTanahRepository _repository;

  const DeleteJagaTanahReportUsecase(this._repository);

  Future<Either<Failure, void>> call(String id) {
    return _repository.deleteReport(id);
  }
}
