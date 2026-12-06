import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';

abstract class PipComplaintRepository {
  Future<Either<Failure, List<PipComplaintTicket>>> getComplaints();

  Future<Either<Failure, PipComplaintTicket>> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  });
}
