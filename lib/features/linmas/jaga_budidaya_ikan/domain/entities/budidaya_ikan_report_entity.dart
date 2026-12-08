import 'package:equatable/equatable.dart';

/// Jenis ikan / komoditas budidaya.
enum BudidayaIkanFishType {
  lele('lele', 'Ikan Lele'),
  nila('nila', 'Ikan Nila'),
  gurame('gurame', 'Ikan Gurame'),
  patin('patin', 'Ikan Patin'),
  mas('mas', 'Ikan Mas'),
  udang('udang', 'Udang'),
  other('other', 'Lainnya');

  final String apiValue;
  final String label;

  const BudidayaIkanFishType(this.apiValue, this.label);

  static BudidayaIkanFishType? fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final value in BudidayaIkanFishType.values) {
      if (value.apiValue == normalized) return value;
    }
    return BudidayaIkanFishType.other;
  }
}

/// Fase budidaya ikan pada kolam.
enum BudidayaIkanStage {
  preparation('preparation', 'Persiapan Kolam'),
  seeding('seeding', 'Tebar Benih'),
  growOut('grow_out', 'Pembesaran'),
  harvest('harvest', 'Siap Panen / Panen'),
  empty('empty', 'Kosong / Istirahat');

  final String apiValue;
  final String label;

  const BudidayaIkanStage(this.apiValue, this.label);

  static BudidayaIkanStage? fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final value in BudidayaIkanStage.values) {
      if (value.apiValue == normalized) return value;
    }
    return null;
  }
}

/// Status kondisi operasional lokasi/kolam budidaya ikan.
enum BudidayaIkanConditionStatus {
  normal('normal', 'Berjalan Normal', 'Normal'),
  maintenance('maintenance', 'Perlu Perawatan / Waspada', 'Perawatan'),
  critical('critical', 'Bermasalah / Gangguan Berat', 'Bermasalah'),
  inactive('inactive', 'Tidak Aktif / Terbengkalai', 'Tidak Aktif');

  final String apiValue;
  final String label;
  final String shortLabel;

  const BudidayaIkanConditionStatus(this.apiValue, this.label, this.shortLabel);

  static BudidayaIkanConditionStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in BudidayaIkanConditionStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return BudidayaIkanConditionStatus.normal;
  }
}

/// Kendala lapangan yang ditemukan pada kolam budidaya ikan.
enum BudidayaIkanIssueTag {
  waterQuality('water_quality', 'Kualitas Air / Keruh'),
  fishDisease('fish_disease', 'Penyakit / Kematian Ikan'),
  pondDamage('pond_damage', 'Kerusakan / Kebocoran Kolam'),
  aeratorPower('aerator_power', 'Aerator / Pompa / Listrik'),
  feedSeedShortage('feed_seed_shortage', 'Kekurangan Pakan / Benih'),
  weatherFlood('weather_flood', 'Cuaca Ekstrem / Banjir'),
  noManager('no_manager', 'Tidak Ada Pengelola'),
  other('other', 'Lainnya');

  final String apiValue;
  final String label;

  const BudidayaIkanIssueTag(this.apiValue, this.label);

  static BudidayaIkanIssueTag? fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in BudidayaIkanIssueTag.values) {
      if (value.apiValue == normalized) return value;
    }
    return null;
  }
}

/// Tingkat urgensi penanganan ketika lokasi budidaya mengalami kendala.
enum BudidayaIkanUrgencyLevel {
  low('low', 'Rendah'),
  medium('medium', 'Sedang'),
  high('high', 'Darurat');

  final String apiValue;
  final String label;

  const BudidayaIkanUrgencyLevel(this.apiValue, this.label);

  static BudidayaIkanUrgencyLevel? fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final value in BudidayaIkanUrgencyLevel.values) {
      if (value.apiValue == normalized) return value;
    }
    return null;
  }
}

/// Siklus status verifikasi dan tindak lanjut laporan Jaga Budidaya Ikan.
enum BudidayaIkanReportStatus {
  newReport('new', 'Laporan Masuk'),
  pending('pending', 'Menunggu Verifikasi'),
  verified('verified', 'Diverifikasi'),
  inProgress('in_progress', 'Diproses'),
  completed('completed', 'Selesai'),
  rejected('rejected', 'Ditolak'),
  cancelled('cancelled', 'Dibatalkan');

  final String apiValue;
  final String label;

  const BudidayaIkanReportStatus(this.apiValue, this.label);

  bool get isEditable => this == newReport || this == pending;

  int get stepIndex => switch (this) {
    newReport || pending => 0,
    verified => 1,
    inProgress => 2,
    completed => 3,
    rejected || cancelled => -1,
  };

  static BudidayaIkanReportStatus fromApi(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'new' || 'created' || 'submitted' => BudidayaIkanReportStatus.newReport,
      'pending' || 'verification' || 'in_review' =>
        BudidayaIkanReportStatus.pending,
      'verified' => BudidayaIkanReportStatus.verified,
      'in_progress' || 'processing' => BudidayaIkanReportStatus.inProgress,
      'completed' || 'resolved' || 'done' => BudidayaIkanReportStatus.completed,
      'rejected' => BudidayaIkanReportStatus.rejected,
      'cancelled' || 'canceled' => BudidayaIkanReportStatus.cancelled,
      _ => BudidayaIkanReportStatus.pending,
    };
  }
}

class BudidayaIkanAttachmentEntity extends Equatable {
  final String url;
  final bool isVideo;
  final String name;

  const BudidayaIkanAttachmentEntity({
    required this.url,
    required this.isVideo,
    this.name = '',
  });

  @override
  List<Object?> get props => [url, isVideo, name];
}

class BudidayaIkanStatusHistoryEntity extends Equatable {
  final String status;
  final String statusLabel;
  final String? note;
  final String? actorName;
  final DateTime createdAt;

  const BudidayaIkanStatusHistoryEntity({
    required this.status,
    required this.statusLabel,
    this.note,
    this.actorName,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [status, statusLabel, note, actorName, createdAt];
}

class BudidayaIkanSummaryEntity extends Equatable {
  final int totalReports;
  final int normalCount;
  final int maintenanceCount;
  final int criticalCount;
  final int inactiveCount;
  final int pendingCount;
  final int verifiedCount;

  const BudidayaIkanSummaryEntity({
    this.totalReports = 0,
    this.normalCount = 0,
    this.maintenanceCount = 0,
    this.criticalCount = 0,
    this.inactiveCount = 0,
    this.pendingCount = 0,
    this.verifiedCount = 0,
  });

  int get problemOrInactiveCount => criticalCount + inactiveCount;

  @override
  List<Object?> get props => [
    totalReports,
    normalCount,
    maintenanceCount,
    criticalCount,
    inactiveCount,
    pendingCount,
    verifiedCount,
  ];
}

class BudidayaIkanReportEntity extends Equatable {
  final int id;
  final String ticketNumber;
  final int? siteId;
  final String? siteCode;
  final String siteName;
  final bool isUnregisteredSite;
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
  final BudidayaIkanFishType fishType;
  final BudidayaIkanStage cultivationStage;
  final BudidayaIkanConditionStatus conditionStatus;
  final BudidayaIkanUrgencyLevel? urgencyLevel;
  final List<BudidayaIkanIssueTag> issueTags;
  final String title;
  final String description;
  final List<BudidayaIkanAttachmentEntity> attachments;
  final BudidayaIkanReportStatus status;
  final String statusCode;
  final String statusLabel;
  final String? adminNotes;
  final String? rejectionReason;
  final int? pointsAwarded;
  final List<BudidayaIkanStatusHistoryEntity> statusHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BudidayaIkanReportEntity({
    required this.id,
    required this.ticketNumber,
    this.siteId,
    this.siteCode,
    required this.siteName,
    required this.isUnregisteredSite,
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
    required this.fishType,
    required this.cultivationStage,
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

  String get budidayaSubtitle =>
      '${fishType.label} · ${cultivationStage.label}';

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
    siteId,
    siteCode,
    siteName,
    isUnregisteredSite,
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
    fishType,
    cultivationStage,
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

class BudidayaIkanReportPageEntity extends Equatable {
  final BudidayaIkanSummaryEntity summary;
  final List<BudidayaIkanReportEntity> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const BudidayaIkanReportPageEntity({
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

class BudidayaIkanReportSubmissionParams extends Equatable {
  final int? siteId;
  final String siteName;
  final String? customSiteName;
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
  final BudidayaIkanFishType fishType;
  final BudidayaIkanStage cultivationStage;
  final BudidayaIkanConditionStatus conditionStatus;
  final BudidayaIkanUrgencyLevel? urgencyLevel;
  final List<BudidayaIkanIssueTag> issueTags;
  final String title;
  final String description;
  final List<String> attachmentPaths;
  final List<String> existingAttachmentUrls;
  final String? idempotencyKey;

  const BudidayaIkanReportSubmissionParams({
    this.siteId,
    required this.siteName,
    this.customSiteName,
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
    required this.fishType,
    required this.cultivationStage,
    required this.conditionStatus,
    this.urgencyLevel,
    this.issueTags = const [],
    required this.title,
    required this.description,
    this.attachmentPaths = const [],
    this.existingAttachmentUrls = const [],
    this.idempotencyKey,
  });

  bool get isUnregisteredSite => siteId == null;

  @override
  List<Object?> get props => [
    siteId,
    siteName,
    customSiteName,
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
    fishType,
    cultivationStage,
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
