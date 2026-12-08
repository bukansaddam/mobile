import 'package:equatable/equatable.dart';

enum BansosProgramStatus {
  active,
  closed;

  String get apiCode => name;

  String get label => this == active ? 'Aktif' : 'Ditutup';

  static BansosProgramStatus fromApi(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    if (normalized == 'closed' || normalized == 'ditutup') {
      return BansosProgramStatus.closed;
    }
    return BansosProgramStatus.active;
  }
}

enum BansosReceiptStatus {
  notReported,
  localQueued,
  pending,
  verified,
  rejected;

  String get apiCode {
    switch (this) {
      case BansosReceiptStatus.notReported:
        return 'not_reported';
      case BansosReceiptStatus.localQueued:
        return 'local_queued';
      case BansosReceiptStatus.pending:
        return 'pending';
      case BansosReceiptStatus.verified:
        return 'verified';
      case BansosReceiptStatus.rejected:
        return 'rejected';
    }
  }

  String get label {
    switch (this) {
      case BansosReceiptStatus.notReported:
        return 'Belum Lapor';
      case BansosReceiptStatus.localQueued:
        return 'Menunggu Sinkron';
      case BansosReceiptStatus.pending:
        return 'Menunggu Verifikasi';
      case BansosReceiptStatus.verified:
        return 'Terverifikasi';
      case BansosReceiptStatus.rejected:
        return 'Ditolak';
    }
  }

  static BansosReceiptStatus fromApi(String? value) {
    switch ((value ?? '').trim().toLowerCase()) {
      case 'pending':
      case 'menunggu':
        return BansosReceiptStatus.pending;
      case 'verified':
      case 'terverifikasi':
        return BansosReceiptStatus.verified;
      case 'rejected':
      case 'ditolak':
        return BansosReceiptStatus.rejected;
      case 'local_queued':
        return BansosReceiptStatus.localQueued;
      default:
        return BansosReceiptStatus.notReported;
    }
  }
}

enum BansosGiverTier {
  linmas,
  dpc,
  dpd,
  dpw,
  dpp,
  other;

  String get apiCode => name;

  String get shortLabel {
    switch (this) {
      case BansosGiverTier.linmas:
        return 'Linmas';
      case BansosGiverTier.dpc:
        return 'DPC';
      case BansosGiverTier.dpd:
        return 'DPD';
      case BansosGiverTier.dpw:
        return 'DPW';
      case BansosGiverTier.dpp:
        return 'DPP';
      case BansosGiverTier.other:
        return 'Lainnya';
    }
  }

  String get dropdownLabel {
    switch (this) {
      case BansosGiverTier.linmas:
        return 'Anggota Linmas';
      case BansosGiverTier.dpc:
        return 'DPC (Dewan Pimpinan Cabang)';
      case BansosGiverTier.dpd:
        return 'DPD (Dewan Pimpinan Daerah)';
      case BansosGiverTier.dpw:
        return 'DPW (Dewan Pimpinan Wilayah)';
      case BansosGiverTier.dpp:
        return 'DPP (Dewan Pimpinan Pusat)';
      case BansosGiverTier.other:
        return 'Lainnya (Input Manual)';
    }
  }

  static List<BansosGiverTier> get officerTiers => const [
        BansosGiverTier.dpc,
        BansosGiverTier.dpd,
        BansosGiverTier.dpw,
        BansosGiverTier.dpp,
        BansosGiverTier.other,
      ];

  static BansosGiverTier fromApi(String? value) {
    switch ((value ?? '').trim().toLowerCase()) {
      case 'dpc':
        return BansosGiverTier.dpc;
      case 'dpd':
        return BansosGiverTier.dpd;
      case 'dpw':
        return BansosGiverTier.dpw;
      case 'dpp':
        return BansosGiverTier.dpp;
      case 'other':
      case 'lainnya':
        return BansosGiverTier.other;
      default:
        return BansosGiverTier.linmas;
    }
  }
}

class BansosAttachmentEntity extends Equatable {
  final int? id;
  final String fileName;
  final String mimeType;
  final int size;
  final String fileUrl;

  const BansosAttachmentEntity({
    this.id,
    required this.fileName,
    required this.mimeType,
    required this.size,
    required this.fileUrl,
  });

  bool get isVideo => mimeType.toLowerCase().startsWith('video/');

  @override
  List<Object?> get props => [id, fileName, mimeType, size, fileUrl];
}

class BansosReceiptEntity extends Equatable {
  final int id;
  final int programId;
  final BansosReceiptStatus status;
  final String? rejectionReason;
  final DateTime receivedDate;
  final BansosGiverTier giverTier;
  final int? giverId;
  final String? giverCode;
  final String giverName;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<BansosAttachmentEntity> attachments;

  const BansosReceiptEntity({
    required this.id,
    required this.programId,
    required this.status,
    this.rejectionReason,
    required this.receivedDate,
    required this.giverTier,
    this.giverId,
    this.giverCode,
    required this.giverName,
    this.notes,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
    this.attachments = const [],
  });

  @override
  List<Object?> get props => [
        id,
        programId,
        status,
        rejectionReason,
        receivedDate,
        giverTier,
        giverId,
        giverCode,
        giverName,
        notes,
        latitude,
        longitude,
        createdAt,
        updatedAt,
        attachments,
      ];
}

class BansosProgramEntity extends Equatable {
  final int id;
  final String title;
  final String category;
  final String description;
  final String organizer;
  final String region;
  final DateTime? startDate;
  final DateTime? endDate;
  final BansosProgramStatus status;
  final BansosReceiptStatus myReceiptStatus;
  final BansosReceiptEntity? myReport;

  const BansosProgramEntity({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.organizer,
    required this.region,
    this.startDate,
    this.endDate,
    required this.status,
    required this.myReceiptStatus,
    this.myReport,
  });

  bool get isActive => status == BansosProgramStatus.active;

  BansosReceiptStatus get effectiveStatus =>
      myReport?.status ?? myReceiptStatus;

  BansosProgramEntity copyWith({
    BansosReceiptStatus? myReceiptStatus,
    BansosReceiptEntity? myReport,
    bool clearMyReport = false,
  }) {
    return BansosProgramEntity(
      id: id,
      title: title,
      category: category,
      description: description,
      organizer: organizer,
      region: region,
      startDate: startDate,
      endDate: endDate,
      status: status,
      myReceiptStatus: myReceiptStatus ?? this.myReceiptStatus,
      myReport: clearMyReport ? null : (myReport ?? this.myReport),
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        category,
        description,
        organizer,
        region,
        startDate,
        endDate,
        status,
        myReceiptStatus,
        myReport,
      ];
}

class BansosGiverOptionEntity extends Equatable {
  final int id;
  final String code;
  final String name;
  final BansosGiverTier tier;
  final String region;
  final String? avatarUrl;

  const BansosGiverOptionEntity({
    required this.id,
    required this.code,
    required this.name,
    required this.tier,
    required this.region,
    this.avatarUrl,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'P';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  List<Object?> get props => [id, code, name, tier, region, avatarUrl];
}

class BansosPaginatedProgramsEntity extends Equatable {
  final List<BansosProgramEntity> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const BansosPaginatedProgramsEntity({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [items, currentPage, lastPage, total];
}
