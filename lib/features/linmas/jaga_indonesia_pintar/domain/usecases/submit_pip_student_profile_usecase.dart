import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';

class SubmitPipStudentProfileUsecase {
  final PipAssistanceRepository _repository;

  const SubmitPipStudentProfileUsecase(this._repository);

  Future<Either<Failure, PipAssistanceRecord>> call(
    PipStudentProfile profile, {
    required bool isEdit,
    List<PipDocumentType> requiredDocuments = PipDocumentType.values,
    bool canEditStudent = true,
    bool declarationAccepted = true,
  }) async {
    if (!canEditStudent) {
      return const Left(
        ValidationFailure(
          'Data siswa sudah terkunci karena Surat Keputusan (SK) telah terbit.',
        ),
      );
    }

    if (!declarationAccepted) {
      return const Left(
        ValidationFailure(
          'Persetujuan pernyataan kebenaran data wajib disetujui.',
        ),
      );
    }

    if (!profile.hasAllDocuments(requiredDocuments)) {
      return const Left(
        ValidationFailure('Lengkapi seluruh dokumen wajib terlebih dahulu.'),
      );
    }

    return _repository.submitStudentProfile(
      profile,
      isEdit: isEdit,
      declarationAccepted: declarationAccepted,
    );
  }
}
