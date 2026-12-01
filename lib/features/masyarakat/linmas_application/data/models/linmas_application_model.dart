import 'package:akar/features/masyarakat/linmas_application/domain/entities/linmas_application_entity.dart';

class LinmasApplicationModel {
  final String status;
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
  final String? submittedAt;
  final String? reviewedAt;

  const LinmasApplicationModel({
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

  factory LinmasApplicationModel.fromJson(Map<String, dynamic> json) {
    final appRaw = json['application'];
    final Map<String, dynamic> app = appRaw is Map
        ? Map<String, dynamic>.from(appRaw)
        : const <String, dynamic>{};

    final rawStatus = (json['status'] ?? app['status'] ?? 'none')
        .toString()
        .trim()
        .toLowerCase();

    return LinmasApplicationModel(
      status: rawStatus.isEmpty ? 'none' : rawStatus,
      canApply: _readBool(
        json['can_apply'],
        fallback: rawStatus == 'none' || rawStatus == 'rejected',
      ),
      offerEligible: _readBool(json['offer_eligible'], fallback: false),
      verifiedReportsCount: _readInt(json['verified_reports_count']),
      id: _readNullableInt(app['id']),
      provinceId: _readNullableString(app['province_id']),
      provinceName: _readNullableString(app['province_name']),
      regencyId: _readNullableString(app['regency_id']),
      regencyName: _readNullableString(app['regency_name']),
      districtId: _readNullableString(app['district_id']),
      districtName: _readNullableString(app['district_name']),
      villageId: _readNullableString(app['village_id']),
      villageName: _readNullableString(app['village_name']),
      notes: _readNullableString(app['notes']),
      rejectionReason: _readNullableString(app['rejection_reason']),
      submittedAt: _readNullableString(app['submitted_at']),
      reviewedAt: _readNullableString(app['reviewed_at']),
    );
  }

  static bool _readBool(dynamic value, {required bool fallback}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      if (lower == 'true' || lower == '1') return true;
      if (lower == 'false' || lower == '0') return false;
    }
    return fallback;
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim()) ?? 0;
    return 0;
  }

  static int? _readNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static String? _readNullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}

extension LinmasApplicationModelMapper on LinmasApplicationModel {
  LinmasApplicationEntity toDomain() {
    return LinmasApplicationEntity(
      status: _parseStatus(status),
      canApply: canApply,
      offerEligible: offerEligible,
      verifiedReportsCount: verifiedReportsCount,
      id: id,
      provinceId: provinceId,
      provinceName: provinceName,
      regencyId: regencyId,
      regencyName: regencyName,
      districtId: districtId,
      districtName: districtName,
      villageId: villageId,
      villageName: villageName,
      notes: notes,
      rejectionReason: rejectionReason,
      submittedAt: submittedAt != null ? DateTime.tryParse(submittedAt!) : null,
      reviewedAt: reviewedAt != null ? DateTime.tryParse(reviewedAt!) : null,
    );
  }

  static LinmasApplicationStatus _parseStatus(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'pending':
        return LinmasApplicationStatus.pending;
      case 'approved':
        return LinmasApplicationStatus.approved;
      case 'rejected':
        return LinmasApplicationStatus.rejected;
      default:
        return LinmasApplicationStatus.none;
    }
  }
}
