import 'package:akar/core/utils/report_point_policy.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';

class BudidayaIkanAttachmentModel {
  final String url;
  final bool isVideo;
  final String name;

  const BudidayaIkanAttachmentModel({
    required this.url,
    required this.isVideo,
    this.name = '',
  });

  factory BudidayaIkanAttachmentModel.fromDynamic(dynamic raw) {
    if (raw is String) {
      final clean = raw.trim();
      final lower = clean.toLowerCase();
      final isVid =
          lower.endsWith('.mp4') ||
          lower.endsWith('.mov') ||
          lower.endsWith('.webm');
      return BudidayaIkanAttachmentModel(
        url: clean,
        isVideo: isVid,
        name: clean.split('/').last,
      );
    }
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final url = (map['url'] ?? map['file_url'] ?? map['path'] ?? '')
          .toString()
          .trim();
      final mime = (map['mime_type'] ?? map['type'] ?? '')
          .toString()
          .toLowerCase();
      final lower = url.toLowerCase();
      final isVid =
          map['is_video'] == true ||
          mime.contains('video') ||
          lower.endsWith('.mp4') ||
          lower.endsWith('.mov') ||
          lower.endsWith('.webm');
      return BudidayaIkanAttachmentModel(
        url: url,
        isVideo: isVid,
        name: (map['name'] ?? map['file_name'] ?? '').toString(),
      );
    }
    return const BudidayaIkanAttachmentModel(url: '', isVideo: false);
  }

  BudidayaIkanAttachmentEntity toEntity() =>
      BudidayaIkanAttachmentEntity(url: url, isVideo: isVideo, name: name);
}

class BudidayaIkanStatusHistoryModel {
  final String status;
  final String statusLabel;
  final String? note;
  final String? actorName;
  final DateTime createdAt;

  const BudidayaIkanStatusHistoryModel({
    required this.status,
    required this.statusLabel,
    this.note,
    this.actorName,
    required this.createdAt,
  });

  factory BudidayaIkanStatusHistoryModel.fromJson(Map<String, dynamic> json) {
    final statusCode = (json['status'] ?? json['status_code'] ?? 'pending')
        .toString()
        .trim();
    final parsed = BudidayaIkanReportStatus.fromApi(statusCode);
    final label = (json['status_label'] ?? '').toString().trim();
    return BudidayaIkanStatusHistoryModel(
      status: statusCode,
      statusLabel: label.isNotEmpty ? label : parsed.label,
      note: (json['note'] ?? json['description'])?.toString(),
      actorName: (json['actor_name'] ?? json['admin_name'])?.toString(),
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  BudidayaIkanStatusHistoryEntity toEntity() {
    return BudidayaIkanStatusHistoryEntity(
      status: status,
      statusLabel: statusLabel,
      note: note,
      actorName: actorName,
      createdAt: createdAt,
    );
  }
}

class BudidayaIkanSummaryModel {
  final int totalReports;
  final int normalCount;
  final int maintenanceCount;
  final int criticalCount;
  final int inactiveCount;
  final int pendingCount;
  final int verifiedCount;

  const BudidayaIkanSummaryModel({
    this.totalReports = 0,
    this.normalCount = 0,
    this.maintenanceCount = 0,
    this.criticalCount = 0,
    this.inactiveCount = 0,
    this.pendingCount = 0,
    this.verifiedCount = 0,
  });

  factory BudidayaIkanSummaryModel.fromJson(Map<String, dynamic> json) {
    return BudidayaIkanSummaryModel(
      totalReports: (json['total_reports'] as num?)?.toInt() ?? 0,
      normalCount: (json['normal_count'] as num?)?.toInt() ?? 0,
      maintenanceCount: (json['maintenance_count'] as num?)?.toInt() ?? 0,
      criticalCount:
          (json['critical_count'] as num?)?.toInt() ??
          (json['broken_count'] as num?)?.toInt() ??
          0,
      inactiveCount: (json['inactive_count'] as num?)?.toInt() ?? 0,
      pendingCount: (json['pending_count'] as num?)?.toInt() ?? 0,
      verifiedCount: (json['verified_count'] as num?)?.toInt() ?? 0,
    );
  }

  BudidayaIkanSummaryEntity toEntity() {
    return BudidayaIkanSummaryEntity(
      totalReports: totalReports,
      normalCount: normalCount,
      maintenanceCount: maintenanceCount,
      criticalCount: criticalCount,
      inactiveCount: inactiveCount,
      pendingCount: pendingCount,
      verifiedCount: verifiedCount,
    );
  }
}

class BudidayaIkanReportModel {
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
  final String fishType;
  final String cultivationStage;
  final String conditionStatus;
  final String? urgencyLevel;
  final List<String> issueTags;
  final String title;
  final String description;
  final List<BudidayaIkanAttachmentModel> attachments;
  final String statusCode;
  final String statusLabel;
  final String? adminNotes;
  final String? rejectionReason;
  final int? pointsAwarded;
  final List<BudidayaIkanStatusHistoryModel> statusHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BudidayaIkanReportModel({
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
    required this.statusCode,
    required this.statusLabel,
    this.adminNotes,
    this.rejectionReason,
    this.pointsAwarded,
    this.statusHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory BudidayaIkanReportModel.fromJson(Map<String, dynamic> json) {
    final siteMap = json['site'] is Map
        ? Map<String, dynamic>.from(json['site'] as Map)
        : null;
    final rawStatus = (json['status_code'] ?? json['status'] ?? 'pending')
        .toString()
        .trim();
    final parsedStatus = BudidayaIkanReportStatus.fromApi(rawStatus);
    final rawLabel = (json['status_label'] ?? '').toString().trim();

    final rawSiteId = (json['site_id'] ?? siteMap?['id'] as num?)?.toInt();
    final siteName =
        _readStr(json['site_name']) ??
        _readStr(json['custom_site_name']) ??
        _readStr(siteMap?['name']) ??
        'Lokasi Budidaya Ikan';

    final rawAttachments =
        json['attachments'] ?? json['media'] ?? json['photos'] ?? const [];
    final attachments = rawAttachments is List
        ? rawAttachments
              .map(BudidayaIkanAttachmentModel.fromDynamic)
              .where((a) => a.url.isNotEmpty)
              .toList()
        : const <BudidayaIkanAttachmentModel>[];

    final rawTags = json['issue_tags'];
    final tags = rawTags is List
        ? rawTags
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[];

    final rawHistory = json['status_history'] ?? json['timelines'];
    final history = rawHistory is List
        ? rawHistory
              .whereType<Map>()
              .map(
                (e) => BudidayaIkanStatusHistoryModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : const <BudidayaIkanStatusHistoryModel>[];

    final id = (json['id'] as num?)?.toInt() ?? 0;

    return BudidayaIkanReportModel(
      id: id,
      ticketNumber: _readStr(json['ticket_number']) ?? 'BDI-$id',
      siteId: rawSiteId,
      siteCode: _readStr(json['site_code']) ?? _readStr(siteMap?['code']),
      siteName: siteName,
      isUnregisteredSite:
          json['is_unregistered_site'] as bool? ?? (rawSiteId == null),
      provinceId:
          _readStr(json['province_id']) ?? _readStr(siteMap?['province_id']),
      provinceName:
          _readStr(json['province_name']) ??
          _readStr(siteMap?['province_name']) ??
          '',
      regencyId:
          _readStr(json['regency_id']) ?? _readStr(siteMap?['regency_id']),
      regencyName:
          _readStr(json['regency_name']) ??
          _readStr(siteMap?['regency_name']) ??
          '',
      districtId:
          _readStr(json['district_id']) ?? _readStr(siteMap?['district_id']),
      districtName:
          _readStr(json['district_name']) ??
          _readStr(siteMap?['district_name']) ??
          '',
      villageId:
          _readStr(json['village_id']) ?? _readStr(siteMap?['village_id']),
      villageName:
          _readStr(json['village_name']) ??
          _readStr(siteMap?['village_name']) ??
          '',
      address:
          _readStr(json['address']) ?? _readStr(siteMap?['address']) ?? '',
      latitude: _readDouble(json['latitude'] ?? json['lat']) ?? 0.0,
      longitude: _readDouble(json['longitude'] ?? json['lng']) ?? 0.0,
      fishType: _readStr(json['fish_type']) ?? 'other',
      cultivationStage: _readStr(json['cultivation_stage']) ?? 'grow_out',
      conditionStatus: _readStr(json['condition_status']) ?? 'normal',
      urgencyLevel: _readStr(json['urgency_level']),
      issueTags: tags,
      title: _readStr(json['title']) ?? siteName,
      description: _readStr(json['description']) ?? '',
      attachments: attachments,
      statusCode: rawStatus,
      statusLabel: rawLabel.isNotEmpty ? rawLabel : parsedStatus.label,
      adminNotes: _readStr(json['admin_notes']),
      rejectionReason: _readStr(json['rejection_reason']),
      pointsAwarded: ReportPointPolicy.parsePointsFromMap(json),
      statusHistory: history,
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse((json['updated_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }

  BudidayaIkanReportEntity toEntity() {
    return BudidayaIkanReportEntity(
      id: id,
      ticketNumber: ticketNumber,
      siteId: siteId,
      siteCode: siteCode,
      siteName: siteName,
      isUnregisteredSite: isUnregisteredSite,
      provinceId: provinceId,
      provinceName: provinceName,
      regencyId: regencyId,
      regencyName: regencyName,
      districtId: districtId,
      districtName: districtName,
      villageId: villageId,
      villageName: villageName,
      address: address,
      latitude: latitude,
      longitude: longitude,
      fishType: BudidayaIkanFishType.fromApi(fishType) ??
          BudidayaIkanFishType.other,
      cultivationStage: BudidayaIkanStage.fromApi(cultivationStage) ??
          BudidayaIkanStage.growOut,
      conditionStatus: BudidayaIkanConditionStatus.fromApi(conditionStatus),
      urgencyLevel: BudidayaIkanUrgencyLevel.fromApi(urgencyLevel),
      issueTags: issueTags
          .map(BudidayaIkanIssueTag.fromApi)
          .whereType<BudidayaIkanIssueTag>()
          .toList(),
      title: title,
      description: description,
      attachments: attachments.map((e) => e.toEntity()).toList(),
      status: BudidayaIkanReportStatus.fromApi(statusCode),
      statusCode: statusCode,
      statusLabel: statusLabel,
      adminNotes: adminNotes,
      rejectionReason: rejectionReason,
      pointsAwarded: pointsAwarded,
      statusHistory: statusHistory.map((e) => e.toEntity()).toList(),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static String? _readStr(dynamic raw) {
    if (raw == null) return null;
    final text = raw.toString().trim();
    return text.isEmpty ? null : text;
  }

  static double? _readDouble(dynamic raw) {
    if (raw is num) return raw.isFinite ? raw.toDouble() : null;
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }
}

class BudidayaIkanMyReportsResponseModel {
  final BudidayaIkanSummaryModel summary;
  final List<BudidayaIkanReportModel> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const BudidayaIkanMyReportsResponseModel({
    required this.summary,
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory BudidayaIkanMyReportsResponseModel.fromEnvelope(dynamic root) {
    final map = root is Map
        ? Map<String, dynamic>.from(root)
        : <String, dynamic>{};
    final dataMap = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;

    final rawSummary = dataMap['summary'] ?? map['summary'];
    final summary = rawSummary is Map
        ? BudidayaIkanSummaryModel.fromJson(
            Map<String, dynamic>.from(rawSummary),
          )
        : const BudidayaIkanSummaryModel();

    final rawItems = dataMap['items'] ?? dataMap['data'] ?? map['data'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map(
                (e) => BudidayaIkanReportModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : const <BudidayaIkanReportModel>[];

    final meta = dataMap['meta'] is Map
        ? Map<String, dynamic>.from(dataMap['meta'] as Map)
        : (map['meta'] is Map
              ? Map<String, dynamic>.from(map['meta'] as Map)
              : <String, dynamic>{});

    return BudidayaIkanMyReportsResponseModel(
      summary: summary,
      items: items,
      currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
      perPage: (meta['per_page'] as num?)?.toInt() ?? 10,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }

  BudidayaIkanReportPageEntity toEntity() {
    return BudidayaIkanReportPageEntity(
      summary: summary.toEntity(),
      items: items.map((e) => e.toEntity()).toList(),
      currentPage: currentPage,
      lastPage: lastPage,
      perPage: perPage,
      total: total,
    );
  }
}
