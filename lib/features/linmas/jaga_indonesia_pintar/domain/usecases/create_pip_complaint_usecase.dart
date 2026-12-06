import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';

class CreatePipComplaintUsecase {
  final PipComplaintRepository _repository;

  const CreatePipComplaintUsecase(this._repository);

  Future<Either<Failure, PipComplaintTicket>> call({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    final cleanTitle = title.trim();
    final cleanDescription = description.trim();
    final cleanPhone = phoneNumber.trim();

    if (cleanTitle.isEmpty) {
      return const Left(ValidationFailure('Judul singkat wajib diisi.'));
    }
    if (cleanDescription.isEmpty) {
      return const Left(ValidationFailure('Deskripsi kendala wajib diisi.'));
    }
    if (cleanPhone.length < 9) {
      return const Left(
        ValidationFailure('Nomor HP / WhatsApp minimal 9 digit.'),
      );
    }

    return _repository.createComplaint(
      category: category,
      title: cleanTitle,
      description: cleanDescription,
      phoneNumber: cleanPhone,
      attachmentPath: attachmentPath,
      studentSummary: studentSummary,
    );
  }
}
