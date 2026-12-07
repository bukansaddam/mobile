import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';

abstract class PipComplaintRepository {
  Future<Either<Failure, PipComplaintPage>> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  });

  Future<Either<Failure, PipComplaintTicket>> getComplaintDetail(String id);

  Future<Either<Failure, PipComplaintTicket>> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  });
}
