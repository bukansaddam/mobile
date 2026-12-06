import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';

class SubmitPipStudentProfileUsecase {
  final PipAssistanceRepository _repository;

  const SubmitPipStudentProfileUsecase(this._repository);

  Future<Either<Failure, PipAssistanceRecord>> call(
    PipStudentProfile profile, {
    required bool isEdit,
  }) async {
    final currentResult = await _repository.getAssistanceRecord();
    if (currentResult.isLeft) {
      return Left(currentResult.left);
    }

    final currentRecord = currentResult.right;
    if (!currentRecord.canEditStudent) {
      return const Left(
        ValidationFailure(
          'Data siswa sudah terkunci karena Surat Keputusan (SK) telah terbit.',
        ),
      );
    }

    if (!profile.hasAllDocuments(currentRecord.requiredDocuments)) {
      return const Left(
        ValidationFailure('Lengkapi seluruh dokumen wajib terlebih dahulu.'),
      );
    }

    return _repository.submitStudentProfile(profile, isEdit: isEdit);
  }
}
