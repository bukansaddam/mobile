import 'package:equatable/equatable.dart';

/// Status kondisi operasional unit incinerator.
enum IncineratorConditionStatus {
  normal('normal', 'Beroperasi Normal', 'Normal'),
  maintenance('maintenance', 'Perlu Perawatan', 'Perawatan'),
  broken('broken', 'Rusak / Tidak Beroperasi', 'Rusak'),
  inactive('inactive', 'Tidak Aktif / Mangkrak', 'Tidak Aktif');

  final String apiValue;
  final String label;
  final String shortLabel;

  const IncineratorConditionStatus(this.apiValue, this.label, this.shortLabel);

  static IncineratorConditionStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in IncineratorConditionStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return IncineratorConditionStatus.normal;
  }
}

/// Tingkat urgensi penanganan ketika unit mengalami kendala.
enum IncineratorUrgencyLevel {
  low('low', 'Rendah'),
  medium('medium', 'Sedang'),
  high('high', 'Darurat');

  final String apiValue;
  final String label;

  const IncineratorUrgencyLevel(this.apiValue, this.label);

  static IncineratorUrgencyLevel? fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final value in IncineratorUrgencyLevel.values) {
      if (value.apiValue == normalized) return value;
    }
    return null;
  }
}

/// Komponen atau kendala lapangan yang ditemukan pada unit incinerator.
enum IncineratorIssueTag {
  burnChamber('burn_chamber', 'Ruang Bakar'),
  chimneySmoke('chimney_smoke', 'Cerobong & Asap'),
  fuelPower('fuel_power', 'Bahan Bakar / Listrik'),
  wastePileup('waste_pileup', 'Penumpukan Sampah'),
  noOperator('no_operator', 'Tidak Ada Operator'),
  communityOdor('community_odor', 'Keluhan Warga / Bau'),
  other('other', 'Lainnya');

  final String apiValue;
  final String label;

  const IncineratorIssueTag(this.apiValue, this.label);

  static IncineratorIssueTag? fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in IncineratorIssueTag.values) {
      if (value.apiValue == normalized) return value;
    }
    return null;
  }
}

/// Siklus status verifikasi dan tindak lanjut laporan Jaga Incinerator.
enum IncineratorReportStatus {
  newReport('new', 'Laporan Masuk'),
  pending('pending', 'Menunggu Verifikasi'),
  verified('verified', 'Diverifikasi'),
  inProgress('in_progress', 'Diproses'),
  completed('completed', 'Selesai'),
  rejected('rejected', 'Ditolak'),
  cancelled('cancelled', 'Dibatalkan');

  final String apiValue;
  final String label;

  const IncineratorReportStatus(this.apiValue, this.label);

  bool get isEditable => this == newReport || this == pending;

  int get stepIndex => switch (this) {
    newReport || pending => 0,
    verified => 1,
    inProgress => 2,
    completed => 3,
    rejected || cancelled => -1,
  };

  static IncineratorReportStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'new' || 'created' || 'submitted' => IncineratorReportStatus.newReport,
      'pending' || 'verification' || 'in_review' =>
        IncineratorReportStatus.pending,
      'verified' => IncineratorReportStatus.verified,
      'in_progress' || 'processing' => IncineratorReportStatus.inProgress,
      'completed' || 'resolved' || 'done' => IncineratorReportStatus.completed,
      'rejected' => IncineratorReportStatus.rejected,
      'cancelled' || 'canceled' => IncineratorReportStatus.cancelled,
      _ => IncineratorReportStatus.pending,
    };
  }
}

class IncineratorAttachmentEntity extends Equatable {
  final String url;
  final bool isVideo;
  final String name;

  const IncineratorAttachmentEntity({
    required this.url,
    required this.isVideo,
    this.name = '',
  });

  @override
  List<Object?> get props => [url, isVideo, name];
}

class IncineratorStatusHistoryEntity extends Equatable {
  final String status;
  final String statusLabel;
  final String? note;
  final String? actorName;
  final DateTime createdAt;

  const IncineratorStatusHistoryEntity({
    required this.status,
    required this.statusLabel,
    this.note,
    this.actorName,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [status, statusLabel, note, actorName, createdAt];
}

class IncineratorSummaryEntity extends Equatable {
  final int totalReports;
  final int normalCount;
  final int maintenanceCount;
  final int brokenCount;
  final int inactiveCount;
  final int pendingCount;
  final int verifiedCount;

  const IncineratorSummaryEntity({
    this.totalReports = 0,
    this.normalCount = 0,
    this.maintenanceCount = 0,
    this.brokenCount = 0,
    this.inactiveCount = 0,
    this.pendingCount = 0,
    this.verifiedCount = 0,
  });

  int get brokenOrInactiveCount => brokenCount + inactiveCount;

  @override
  List<Object?> get props => [
    totalReports,
    normalCount,
    maintenanceCount,
    brokenCount,
    inactiveCount,
    pendingCount,
    verifiedCount,
  ];
}

class IncineratorReportEntity extends Equatable {
  final int id;
  final String ticketNumber;
  final int? unitId;
  final String? unitCode;
  final String unitName;
  final bool isUnregisteredUnit;
  final String? provinceId;
  final String provinceName;
  final String? regencyId;
  final String regencyName;
  final String? districtId;
  final String districtName;
  final String? villageId;
  final String villageName;
  final String address;
  final double latitude;
  final double longitude;
  final IncineratorConditionStatus conditionStatus;
  final IncineratorUrgencyLevel? urgencyLevel;
  final List<IncineratorIssueTag> issueTags;
  final String title;
  final String description;
  final List<IncineratorAttachmentEntity> attachments;
  final IncineratorReportStatus status;
  final String statusCode;
  final String statusLabel;
  final String? adminNotes;
  final String? rejectionReason;
  final int? pointsAwarded;
  final List<IncineratorStatusHistoryEntity> statusHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  const IncineratorReportEntity({
    required this.id,
    required this.ticketNumber,
    this.unitId,
    this.unitCode,
    required this.unitName,
    required this.isUnregisteredUnit,
    this.provinceId,
    this.provinceName = '',
    this.regencyId,
    this.regencyName = '',
    this.districtId,
    this.districtName = '',
    this.villageId,
    this.villageName = '',
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.conditionStatus,
    this.urgencyLevel,
    this.issueTags = const [],
    required this.title,
    required this.description,
    this.attachments = const [],
    required this.status,
    required this.statusCode,
    required this.statusLabel,
    this.adminNotes,
    this.rejectionReason,
    this.pointsAwarded,
    this.statusHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  bool get canEditOrDelete => status.isEditable;

  String get locationSubtitle {
    final parts = [
      if (villageName.trim().isNotEmpty) 'Kel. $villageName',
      if (districtName.trim().isNotEmpty) 'Kec. $districtName',
      if (regencyName.trim().isNotEmpty) regencyName,
    ];
    if (parts.isNotEmpty) return parts.join(', ');
    return address;
  }

  @override
  List<Object?> get props => [
    id,
    ticketNumber,
    unitId,
    unitCode,
    unitName,
    isUnregisteredUnit,
    provinceId,
    provinceName,
    regencyId,
    regencyName,
    districtId,
    districtName,
    villageId,
    villageName,
    address,
    latitude,
    longitude,
    conditionStatus,
    urgencyLevel,
    issueTags,
    title,
    description,
    attachments,
    status,
    statusCode,
    statusLabel,
    adminNotes,
    rejectionReason,
    pointsAwarded,
    statusHistory,
    createdAt,
    updatedAt,
  ];
}

class IncineratorReportPageEntity extends Equatable {
  final IncineratorSummaryEntity summary;
  final List<IncineratorReportEntity> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const IncineratorReportPageEntity({
    required this.summary,
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasNextPage => currentPage < lastPage;

  @override
  List<Object?> get props => [
    summary,
    items,
    currentPage,
    lastPage,
    perPage,
    total,
  ];
}

class IncineratorReportSubmissionParams extends Equatable {
  final int? unitId;
  final String unitName;
  final String? customUnitName;
  final String? provinceId;
  final String? provinceName;
  final String? regencyId;
  final String? regencyName;
  final String? districtId;
  final String? districtName;
  final String? villageId;
  final String? villageName;
  final String address;
  final double latitude;
  final double longitude;
  final IncineratorConditionStatus conditionStatus;
  final IncineratorUrgencyLevel? urgencyLevel;
  final List<IncineratorIssueTag> issueTags;
  final String title;
  final String description;
  final List<String> attachmentPaths;
  final List<String> existingAttachmentUrls;
  final String? idempotencyKey;

  const IncineratorReportSubmissionParams({
    this.unitId,
    required this.unitName,
    this.customUnitName,
    this.provinceId,
    this.provinceName,
    this.regencyId,
    this.regencyName,
    this.districtId,
    this.districtName,
    this.villageId,
    this.villageName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.conditionStatus,
    this.urgencyLevel,
    this.issueTags = const [],
    required this.title,
    required this.description,
    this.attachmentPaths = const [],
    this.existingAttachmentUrls = const [],
    this.idempotencyKey,
  });

  bool get isUnregisteredUnit => unitId == null;

  @override
  List<Object?> get props => [
    unitId,
    unitName,
    customUnitName,
    provinceId,
    provinceName,
    regencyId,
    regencyName,
    districtId,
    districtName,
    villageId,
    villageName,
    address,
    latitude,
    longitude,
    conditionStatus,
    urgencyLevel,
    issueTags,
    title,
    description,
    attachmentPaths,
    existingAttachmentUrls,
    idempotencyKey,
  ];
}
