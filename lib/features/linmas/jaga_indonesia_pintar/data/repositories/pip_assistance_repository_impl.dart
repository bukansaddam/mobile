import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_local_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_assistance_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';

class PipAssistanceRepositoryImpl implements PipAssistanceRepository {
  const PipAssistanceRepositoryImpl({
    required this.localDatasource,
  });

  final PipLocalDatasource localDatasource;

  @override
  Future<Either<Failure, PipAssistanceRecord>> getAssistanceRecord() async {
    try {
      final record = await localDatasource.getAssistanceRecord();
      return Right(record);
    } catch (e) {
      return Left(CacheFailure('Gagal memuat data PIP: $e'));
    }
  }

  @override
  Future<Either<Failure, PipAssistanceRecord>> submitStudentProfile(
    PipStudentProfile profile, {
    required bool isEdit,
  }) async {
    try {
      final updated = await localDatasource.submitStudentProfile(
        profile,
        isEdit: isEdit,
      );
      return Right(updated);
    } catch (e) {
      return Left(CacheFailure('Gagal menyimpan data siswa: $e'));
    }
  }
}
