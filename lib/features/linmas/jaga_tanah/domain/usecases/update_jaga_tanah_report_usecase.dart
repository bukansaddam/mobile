import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/repositories/jaga_tanah_repository.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';

/// Usecase untuk memperbarui laporan Jaga Tanah yang masih berstatus awal.
class UpdateJagaTanahReportUsecase {
  final JagaTanahRepository _repository;

  const UpdateJagaTanahReportUsecase(this._repository);

  Future<Either<Failure, ComplaintReportEntity>> call({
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
  }) {
    return _repository.updateReport(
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
  }
}
