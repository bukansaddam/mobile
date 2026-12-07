import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';

class GetPipComplaintDetailUsecase {
  final PipComplaintRepository _repository;

  const GetPipComplaintDetailUsecase(this._repository);

  Future<Either<Failure, PipComplaintTicket>> call(String id) {
    final cleanId = id.trim();
    if (cleanId.isEmpty) {
      return Future.value(
        const Left(ValidationFailure('ID tiket pengaduan tidak valid.')),
      );
    }
    return _repository.getComplaintDetail(cleanId);
  }
}
