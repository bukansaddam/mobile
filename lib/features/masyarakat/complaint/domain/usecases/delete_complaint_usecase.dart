import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/complaint_repository.dart';

class DeleteComplaintUsecase {
  final ComplaintRepository repository;

  const DeleteComplaintUsecase(this.repository);

  Future<Either<Failure, void>> call({
    required String id,
    bool isInsidentil = false,
  }) {
    return repository.deleteComplaint(id: id, isInsidentil: isInsidentil);
  }
}
