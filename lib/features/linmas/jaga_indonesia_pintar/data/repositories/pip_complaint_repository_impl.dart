import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/models/pip_complaint_model.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';
import 'package:akar/utils/app_logger.dart';

class PipComplaintRepositoryImpl implements PipComplaintRepository {
  const PipComplaintRepositoryImpl({required this.remoteDatasource});

  final PipRemoteDatasource remoteDatasource;

  @override
  Future<Either<Failure, PipComplaintPage>> getComplaints({
    PipComplaintStatus? status,
    PipComplaintCategory? category,
    String? search,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final model = await remoteDatasource.getComplaints(
        status: status,
        category: category,
        search: search,
        page: page,
        perPage: perPage,
      );
      return Right(model.toEntity());
    } catch (e, s) {
      AppLogger.e('[PIP_REPO] getComplaints gagal', e, s);
      return Left(
        ErrorUtils.toFailure(
          e,
          fallbackMessage: 'Gagal memuat daftar pengaduan PIP.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, PipComplaintTicket>> getComplaintDetail(
    String id,
  ) async {
    try {
      final model = await remoteDatasource.getComplaintDetail(id);
      return Right(model.toEntity());
    } catch (e, s) {
      AppLogger.e('[PIP_REPO] getComplaintDetail gagal', e, s);
      return Left(
        ErrorUtils.toFailure(
          e,
          fallbackMessage: 'Gagal memuat detail pengaduan PIP.',
        ),
      );
    }
  }

  @override
  Future<Either<Failure, PipComplaintTicket>> createComplaint({
    required PipComplaintCategory category,
    required String title,
    required String description,
    required String phoneNumber,
    String? attachmentPath,
    String? studentSummary,
  }) async {
    try {
      final model = await remoteDatasource.createComplaint(
        category: category,
        title: title,
        description: description,
        phoneNumber: phoneNumber,
        attachmentPath: attachmentPath,
        studentSummary: studentSummary,
      );
      return Right(model.toEntity());
    } catch (e, s) {
      AppLogger.e('[PIP_REPO] createComplaint gagal', e, s);
      return Left(
        ErrorUtils.toFailure(
          e,
          fallbackMessage: 'Gagal mengirim pengaduan PIP.',
        ),
      );
    }
  }
}
