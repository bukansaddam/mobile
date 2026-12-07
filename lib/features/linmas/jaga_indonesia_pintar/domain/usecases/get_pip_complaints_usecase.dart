import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';

class GetPipComplaintsUsecase {
  final PipComplaintRepository _repository;

  const GetPipComplaintsUsecase(this._repository);

  Future<Either<Failure, PipComplaintPage>> call({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) {
    return _repository.getComplaints(
      status: status,
      category: category,
      search: search,
      page: page,
      perPage: perPage,
    );
  }
}
