import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';

class GetPipComplaintsUsecase {
  final PipComplaintRepository _repository;

  const GetPipComplaintsUsecase(this._repository);

  Future<Either<Failure, List<PipComplaintTicket>>> call() {
    return _repository.getComplaints();
  }
}
