import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/linmas/jaga_tanah/data/datasources/jaga_tanah_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_category_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_detail_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/repositories/jaga_tanah_repository.dart';
import 'package:akar/features/masyarakat/complaint/data/mappers/complaint_report_mapper.dart';
import 'package:akar/utils/app_logger.dart';

class JagaTanahRepositoryImpl implements JagaTanahRepository {
  final JagaTanahRemoteDatasource remoteDatasource;

  JagaTanahRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, ComplaintPaginatedEntity>> getMyReports({
    int page = 1,
    int perPage = 20,
    String? status,
    String? category,
  }) async {
    try {
      final model = await remoteDatasource.getMyReports(
        page: page,
        perPage: perPage,
        status: status,
        category: category,
      );
      return Right(model.toDomain());
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getMyReports', e, s);
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, JagaTanahDetailEntity>> getReportDetail(
    String id,
  ) async {
    try {
      final model = await remoteDatasource.getReportDetail(id);
      return Right(model.entity);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getReportDetail', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<JagaTanahCategoryEntity>>> getCategories() async {
    try {
      final items = await remoteDatasource.getCategories();
      return Right(items);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getCategories', e, s);
      return Left(ServerFailure(ErrorUtils.parseErrorMessage(e)));
    }
  }

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getProvinces({
    bool forceRefresh = false,
  }) async {
    try {
      final items = await remoteDatasource.getProvinces(
        forceRefresh: forceRefresh,
      );
      return Right(items);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getProvinces', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getRegencies(
    String provinceId, {
    bool forceRefresh = false,
  }) async {
    try {
      final items = await remoteDatasource.getRegencies(
        provinceId,
        forceRefresh: forceRefresh,
      );
      return Right(items);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getRegencies', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getDistricts(
    String regencyId, {
    bool forceRefresh = false,
  }) async {
    try {
      final items = await remoteDatasource.getDistricts(
        regencyId,
        forceRefresh: forceRefresh,
      );
      return Right(items);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getDistricts', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getVillages(
    String districtId, {
    bool forceRefresh = false,
  }) async {
    try {
      final items = await remoteDatasource.getVillages(
        districtId,
        forceRefresh: forceRefresh,
      );
      return Right(items);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error getVillages', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> createReport({
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> attachments,
    required int categoryId,
    int? subCategoryId,
    String type = 'point',
    String? locationAccess,
    String? fieldCondition,
    String? dominantLandCover,
    String? visibleUsage,
    String? usageLevel,
    String? maintenanceStatus,
    String? conditionInfoSource,
    String? tenureInfoSource,
    String? possessionMarkers,
    String? conflictInfo,
    Map<String, dynamic>? boundaryGeojson,
    String? estimatedArea,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final model = await remoteDatasource.createReport(
        title: title,
        description: description,
        address: address,
        latitude: latitude,
        longitude: longitude,
        attachments: attachments,
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        type: type,
        locationAccess: locationAccess,
        fieldCondition: fieldCondition,
        dominantLandCover: dominantLandCover,
        visibleUsage: visibleUsage,
        usageLevel: usageLevel,
        maintenanceStatus: maintenanceStatus,
        conditionInfoSource: conditionInfoSource,
        tenureInfoSource: tenureInfoSource,
        possessionMarkers: possessionMarkers,
        conflictInfo: conflictInfo,
        boundaryGeojson: boundaryGeojson,
        estimatedArea: estimatedArea,
        idempotencyKey: idempotencyKey,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(model.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error createReport', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, ComplaintReportEntity>> updateReport({
    required String id,
    required String title,
    required String description,
    required String address,
    required double latitude,
    required double longitude,
    List<File> attachments = const [],
    required int categoryId,
    int? subCategoryId,
    String type = 'point',
    String? locationAccess,
    String? fieldCondition,
    String? dominantLandCover,
    String? visibleUsage,
    String? usageLevel,
    String? maintenanceStatus,
    String? conditionInfoSource,
    String? tenureInfoSource,
    String? possessionMarkers,
    String? conflictInfo,
    Map<String, dynamic>? boundaryGeojson,
    String? estimatedArea,
    bool skipMediaPreparation = false,
  }) async {
    try {
      final model = await remoteDatasource.updateReport(
        id: id,
        title: title,
        description: description,
        address: address,
        latitude: latitude,
        longitude: longitude,
        attachments: attachments,
        categoryId: categoryId,
        subCategoryId: subCategoryId,
        type: type,
        locationAccess: locationAccess,
        fieldCondition: fieldCondition,
        dominantLandCover: dominantLandCover,
        visibleUsage: visibleUsage,
        usageLevel: usageLevel,
        maintenanceStatus: maintenanceStatus,
        conditionInfoSource: conditionInfoSource,
        tenureInfoSource: tenureInfoSource,
        possessionMarkers: possessionMarkers,
        conflictInfo: conflictInfo,
        boundaryGeojson: boundaryGeojson,
        estimatedArea: estimatedArea,
        skipMediaPreparation: skipMediaPreparation,
      );
      return Right(model.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error updateReport', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteReport(String id) async {
    try {
      await remoteDatasource.deleteReport(id);
      return const Right(null);
    } catch (e, s) {
      AppLogger.e('[JAGA_TANAH_REPO] Error deleteReport', e, s);
      return Left(ErrorUtils.toFailure(e));
    }
  }
}
