import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/complaint_remote_datasource.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_category_option.dart';
import 'package:akar/features/masyarakat/complaint/data/mappers/complaint_report_mapper.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/complaint_repository.dart';

class ComplaintRepositoryImpl implements ComplaintRepository {
  final ComplaintRemoteDatasource remoteDatasource;

  ComplaintRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, ComplaintReportEntity>> createComplaint({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final model = await remoteDatasource.createComplaint(
        title: title,
        description: description,
        address: address,
        latitude: latitude,
        longitude: longitude,
        attachments: attachments,
        category: category,
        categoryId: categoryId,
        isInsidentil: isInsidentil,
        idempotencyKey: idempotencyKey,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(model.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getMyComplaints({
    int page = 1,
    int perPage = 15,
    bool isInsidentil = false,
    String? status,
    String? category,
  }) async {
    try {
      final model = await remoteDatasource.getMyComplaints(
        page: page,
        perPage: perPage,
        isInsidentil: isInsidentil,
        status: status,
        category: category,
      );
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, List<ComplaintCategoryOption>>>
  getIncidentCategories() async {
    try {
      final items = await remoteDatasource.getIncidentCategories();
      return Right(items);
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getPublicComplaints({
    int page = 1,
    int perPage = 15,
    String? status,
    String? category,
    String? query,
  }) async {
    try {
      final model = await remoteDatasource.getPublicComplaints(
        page: page,
        perPage: perPage,
        status: status,
        category: category,
        query: query,
      );
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> getComplaintDetail(
    String id,
  ) async {
    try {
      final model = await remoteDatasource.getComplaintDetail(id);
      return Right(model.toDomain());
    } catch (e) {
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> updateComplaint({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    String? category,
    int? categoryId,
    bool isInsidentil = false,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final model = await remoteDatasource.updateComplaint(
        id: id,
        title: title,
        description: description,
        address: address,
        latitude: latitude,
        longitude: longitude,
        attachments: attachments,
        category: category,
        categoryId: categoryId,
        isInsidentil: isInsidentil,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(model.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteComplaint({
    required String id,
    bool isInsidentil = false,
  }) async {
    try {
      await remoteDatasource.deleteComplaint(
        id: id,
        isInsidentil: isInsidentil,
      );
      return const Right(null);
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }
}
