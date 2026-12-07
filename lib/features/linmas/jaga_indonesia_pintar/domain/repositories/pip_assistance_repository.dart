import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';

abstract class PipAssistanceRepository {
  Future<Either<Failure, PipAssistanceRecord>> getAssistanceRecord();

  Future<Either<Failure, PipAssistanceRecord>> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  });
}
