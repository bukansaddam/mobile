import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/activation/domain/repositories/activation_repository.dart';

class DeleteActivationReportUsecase {
  final ActivationRepository repository;

  DeleteActivationReportUsecase(this.repository);

  Future<Either<Failure, void>> call({
    required int participantId,
    required int submissionId,
  }) => repository.deleteActivationReport(
    participantId: participantId,
    submissionId: submissionId,
  );
}
