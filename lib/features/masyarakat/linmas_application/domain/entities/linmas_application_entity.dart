import 'package:equatable/equatable.dart';

enum LinmasApplicationStatus { none, pending, approved, rejected }

class LinmasApplicationEntity extends Equatable {
  final LinmasApplicationStatus status;
  final bool canApply;
  final bool offerEligible;
  final int verifiedReportsCount;
  final int? id;
  final String? provinceId;
  final String? provinceName;
  final String? regencyId;
  final String? regencyName;
  final String? districtId;
  final String? districtName;
  final String? villageId;
  final String? villageName;
  final String? notes;
  final String? rejectionReason;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;

  const LinmasApplicationEntity({
    required this.status,
    required this.canApply,
    required this.offerEligible,
    this.verifiedReportsCount = 0,
    this.id,
    this.provinceId,
    this.provinceName,
    this.regencyId,
    this.regencyName,
    this.districtId,
    this.districtName,
    this.villageId,
    this.villageName,
    this.notes,
    this.rejectionReason,
    this.submittedAt,
    this.reviewedAt,
  });

  const LinmasApplicationEntity.empty()
    : status = LinmasApplicationStatus.none,
      canApply = true,
      offerEligible = false,
      verifiedReportsCount = 0,
      id = null,
      provinceId = null,
      provinceName = null,
      regencyId = null,
      regencyName = null,
      districtId = null,
      districtName = null,
      villageId = null,
      villageName = null,
      notes = null,
      rejectionReason = null,
      submittedAt = null,
      reviewedAt = null;

  @override
  List<Object?> get props => [
    status,
    canApply,
    offerEligible,
    verifiedReportsCount,
    id,
    provinceId,
    provinceName,
    regencyId,
    regencyName,
    districtId,
    districtName,
    villageId,
    villageName,
    notes,
    rejectionReason,
    submittedAt,
    reviewedAt,
  ];
}

class SubmitLinmasApplicationParams extends Equatable {
  final String provinceId;
  final String regencyId;
  final String districtId;
  final String villageId;
  final String? notes;

  const SubmitLinmasApplicationParams({
    required this.provinceId,
    required this.regencyId,
    required this.districtId,
    required this.villageId,
    this.notes,
  });

  @override
  List<Object?> get props => [
    provinceId,
    regencyId,
    districtId,
    villageId,
    notes,
  ];
}
