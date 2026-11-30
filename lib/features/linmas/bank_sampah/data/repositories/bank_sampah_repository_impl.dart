import 'dart:io';

import 'package:intl/intl.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';

import 'package:akar/features/linmas/bank_sampah/data/mappers/bank_sampah_location_mapper.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/data/mappers/bank_sampah_report_mapper.dart';
import 'package:akar/features/linmas/bank_sampah/domain/repositories/bank_sampah_repository.dart';
import 'package:akar/features/linmas/bank_sampah/data/datasources/bank_sampah_remote_datasource.dart';

class BankSampahRepositoryImpl implements BankSampahRepository {
  final BankSampahRemoteDataSource remoteDataSource;

  BankSampahRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, BankSampahReportsDataEntity>> getReports({
    int? page,
    int? perPage,
    String? sortBy,
    String? sortDirection,
    int? bankId,
    String? wasteType,
  }) async {
    try {
      final res = await remoteDataSource.getMyDeposits(
        page: page,
        perPage: perPage,
        sortBy: sortBy,
        sortDirection: sortDirection,
        bankId: bankId,
        wasteType: wasteType,
      );
      return Right(res.toDomain());
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, BankSampahReportEntity>> addReport(
    BankSampahReportEntity report, {
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    final bankIdInt = int.tryParse(report.bankSampahId);
    if (bankIdInt != null && bankIdInt > 0) {
      try {
        final reportDateStr = DateFormat('yyyy-MM-dd').format(report.createdAt);
        final file = (report.fotoPath != null && report.fotoPath!.isNotEmpty)
            ? File(report.fotoPath!)
            : null;
        final remoteModel = await remoteDataSource.addDeposit(
          bankId: bankIdInt,
          wasteType: report.jenisSampah,
          weightKg: report.beratKg,
          reportDate: reportDateStr,
          notes: report.catatan.isNotEmpty ? report.catatan : null,
          photo: file,
          idempotencyKey: idempotencyKey,
          skipMediaPreparation: skipMediaPreparation,
        );
        return Right(remoteModel.toDomain());
      } catch (e) {
        return Left(ErrorUtils.toFailure(e));
      }
    }

    return const Left(
      ServerFailure(
        'Lokasi Bank Sampah tidak valid atau belum dipilih dari server. Silakan pilih kembali unit Bank Sampah.',
      ),
    );
  }

  @override
  Future<Either<Failure, BankSampahReportEntity>> updateReport(
    BankSampahReportEntity report, {
    bool skipMediaPreparation = false,
  }) async {
    final reportIdInt = int.tryParse(report.id);
    if (reportIdInt == null || reportIdInt <= 0) {
      return const Left(ServerFailure('ID laporan tidak valid.'));
    }

    final bankIdInt = int.tryParse(report.bankSampahId);
    if (bankIdInt == null || bankIdInt <= 0) {
      return const Left(
        ServerFailure(
          'Lokasi Bank Sampah tidak valid atau belum dipilih dari server. Silakan pilih kembali unit Bank Sampah.',
        ),
      );
    }

    try {
      final reportDateStr = DateFormat('yyyy-MM-dd').format(report.createdAt);
      final file = (report.fotoPath != null && report.fotoPath!.isNotEmpty)
          ? File(report.fotoPath!)
          : null;
      final remoteModel = await remoteDataSource.updateDeposit(
        id: reportIdInt,
        bankId: bankIdInt,
        wasteType: report.jenisSampah,
        weightKg: report.beratKg,
        reportDate: reportDateStr,
        notes: report.catatan.trim(),
        photo: file,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(remoteModel.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteReport(String id) async {
    final reportIdInt = int.tryParse(id);
    if (reportIdInt == null || reportIdInt <= 0) {
      return const Left(ServerFailure('ID laporan tidak valid.'));
    }

    try {
      await remoteDataSource.deleteDeposit(reportIdInt);
      return const Right(true);
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<BankSampahLocationEntity>>> getLocations() async {
    try {
      final remoteList = await remoteDataSource.getBankSampahMap();
      return Right(remoteList.map((m) => m.toDomain()).toList());
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, BankSampahLocationEntity>> addLocation(
    BankSampahLocationEntity location,
  ) async {
    return const Left(
      ServerFailure('Penambahan bank sampah dilakukan oleh administrator.'),
    );
  }
}
