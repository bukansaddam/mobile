import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_assistance_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';
import 'package:akar/utils/app_logger.dart';

class PipAssistanceRepositoryImpl implements PipAssistanceRepository {
  const PipAssistanceRepositoryImpl({required this.remoteDatasource});

  final PipRemoteDatasource remoteDatasource;

  @override
  Future<Either<Failure, PipAssistanceRecord>> getAssistanceRecord() async {
    try {
      final model = await remoteDatasource.getAssistanceRecord();
      return Right(model.toEntity());
    } catch (e, s) {
      AppLogger.e('[PIP_REPO] getAssistanceRecord gagal', e, s);
      return Left(
        ErrorUtils.toFailure(
          e,
          fallbackMessage: 'Gagal memuat data bantuan PIP.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, PipAssistanceRecord>> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
    bool declarationAccepted = true,
  }) async {
    try {
      final model = await remoteDatasource.submitStudentProfile(
        profile,
        isEdit: isEdit,
        declarationAccepted: declarationAccepted,
      );
      return Right(model.toEntity());
    } catch (e, s) {
      AppLogger.e('[PIP_REPO] submitStudentProfile gagal', e, s);
      return Left(
        ErrorUtils.toFailure(
          e,
          fallbackMessage: 'Gagal menyimpan data siswa PIP.',
        ),
      );
    }
  }
}
