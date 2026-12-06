import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_local_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/entities/pip_complaint_entity.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';

class PipComplaintRepositoryImpl implements PipComplaintRepository {
  const PipComplaintRepositoryImpl({
    required this.localDatasource,
  });

  final PipLocalDatasource localDatasource;

  @override
  Future<Either<Failure, List<PipComplaintTicket>>> getComplaints() async {
    try {
      final tickets = await localDatasource.getComplaints();
      return Right(tickets);
    } catch (e) {
      return Left(CacheFailure('Gagal memuat daftar pengaduan PIP: $e'));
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
      final created = await localDatasource.createComplaint(
        category: category,
        title: title,
        description: description,
        phoneNumber: phoneNumber,
        attachmentPath: attachmentPath,
        studentSummary: studentSummary,
      );
      return Right(created);
    } catch (e) {
      return Left(CacheFailure('Gagal mengirim pengaduan PIP: $e'));
    }
  }
}
