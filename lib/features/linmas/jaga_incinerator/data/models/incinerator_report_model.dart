import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/utils/report_point_policy.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';

class IncineratorAttachmentModel {
  final String url;
  final bool isVideo;
  final String name;

  const IncineratorAttachmentModel({
    required this.url,
    required this.isVideo,
    this.name = '',
  });

  factory IncineratorAttachmentModel.fromDynamic(dynamic raw) {
    if (raw is String) {
      final trimmed = raw.trim();
      return IncineratorAttachmentModel(
        url: trimmed,
        isVideo: FileSecurityUtils.isVideoPath(trimmed),
        name: trimmed.split('/').last,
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
      final isVideo =
          map['is_video'] == true ||
          mime.startsWith('video') ||
          FileSecurityUtils.isVideoPath(url);
      final name = (map['name'] ?? map['original_name'] ?? url.split('/').last)
          .toString()
          .trim();
      return IncineratorAttachmentModel(url: url, isVideo: isVideo, name: name);
    }
    return const IncineratorAttachmentModel(url: '', isVideo: false);
  }
}

class IncineratorStatusHistoryModel {
  final String status;
  final String statusLabel;
  final String? note;
  final String? actorName;
  final DateTime createdAt;

  const IncineratorStatusHistoryModel({
    required this.status,
    required this.statusLabel,
    this.note,
    this.actorName,
    required this.createdAt,
  });

  factory IncineratorStatusHistoryModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['status'] ?? json['status_code'] ?? 'pending')
        .toString()
        .trim();
    final resolved = IncineratorReportStatus.fromApi(rawStatus);
    final label = (json['status_label'] ?? json['label'] ?? resolved.label)
        .toString()
        .trim();
    return IncineratorStatusHistoryModel(
      status: rawStatus,
      statusLabel: label.isEmpty ? resolved.label : label,
      note: _nullableString(json['note'] ?? json['notes'] ?? json['message']),
      actorName: _nullableString(json['actor_name'] ?? json['admin_name']),
      createdAt:
          DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class IncineratorSummaryModel {
  final int totalReports;
  final int normalCount;
  final int maintenanceCount;
  final int brokenCount;
  final int inactiveCount;
  final int pendingCount;
  final int verifiedCount;

  const IncineratorSummaryModel({
    this.totalReports = 0,
    this.normalCount = 0,
    this.maintenanceCount = 0,
    this.brokenCount = 0,
    this.inactiveCount = 0,
    this.pendingCount = 0,
    this.verifiedCount = 0,
  });

  factory IncineratorSummaryModel.fromJson(Map<String, dynamic> json) {
    return IncineratorSummaryModel(
      totalReports: _asInt(json['total_reports'] ?? json['total']) ?? 0,
      normalCount: _asInt(json['normal_count']) ?? 0,
      maintenanceCount: _asInt(json['maintenance_count']) ?? 0,
      brokenCount: _asInt(json['broken_count']) ?? 0,
      inactiveCount: _asInt(json['inactive_count']) ?? 0,
      pendingCount: _asInt(json['pending_count']) ?? 0,
      verifiedCount: _asInt(json['verified_count']) ?? 0,
    );
  }
}

class IncineratorReportModel {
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
  final String conditionStatus;
  final String? urgencyLevel;
  final List<String> issueTags;
  final String title;
  final String description;
  final List<IncineratorAttachmentModel> attachments;
  final String statusCode;
  final String statusLabel;
  final String? adminNotes;
  final String? rejectionReason;
  final int? pointsAwarded;
  final List<IncineratorStatusHistoryModel> statusHistory;
  final DateTime createdAt;
  final DateTime updatedAt;

  const IncineratorReportModel({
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
    required this.statusCode,
    required this.statusLabel,
    this.adminNotes,
    this.rejectionReason,
    this.pointsAwarded,
    this.statusHistory = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory IncineratorReportModel.fromJson(Map<String, dynamic> json) {
    final unitMap = _asMap(json['unit']);
    final provinceMap = _asMap(json['province']);
    final regencyMap = _asMap(json['regency']);
    final districtMap = _asMap(json['district']);
    final villageMap = _asMap(json['village']);

    final id = _asInt(json['id']) ?? 0;
    final unitId = _asInt(json['unit_id'] ?? unitMap?['id']);
    final unitName =
        (json['unit_name'] ??
                json['custom_unit_name'] ??
                unitMap?['name'] ??
                'Unit Incinerator')
            .toString()
            .trim();
    final rawStatus = (json['status_code'] ?? json['status'] ?? 'pending')
        .toString()
        .trim();
    final parsedStatus = IncineratorReportStatus.fromApi(rawStatus);
    final rawStatusLabel = (json['status_label'] ?? parsedStatus.label)
        .toString()
        .trim();

    final rawTags = json['issue_tags'];
    final tags = rawTags is List
        ? rawTags
              .map((e) => e?.toString().trim() ?? '')
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[];

    final rawAttachments = json['attachments'];
    final attachments = rawAttachments is List
        ? rawAttachments
              .map(IncineratorAttachmentModel.fromDynamic)
              .where((a) => a.url.isNotEmpty)
              .toList()
        : const <IncineratorAttachmentModel>[];

    final rawHistory = json['status_history'];
    final history = rawHistory is List
        ? rawHistory
              .whereType<Map>()
              .map(
                (e) => IncineratorStatusHistoryModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : const <IncineratorStatusHistoryModel>[];

    final createdAt =
        DateTime.tryParse((json['created_at'] ?? '').toString()) ??
        DateTime.now();
    final updatedAt =
        DateTime.tryParse((json['updated_at'] ?? '').toString()) ?? createdAt;

    return IncineratorReportModel(
      id: id,
      ticketNumber:
          _nullableString(json['ticket_number'] ?? json['code']) ??
          'INC-${createdAt.year}-${id.toString().padLeft(3, '0')}',
      unitId: unitId,
      unitCode: _nullableString(json['unit_code'] ?? unitMap?['code']),
      unitName: unitName.isEmpty ? 'Unit Incinerator' : unitName,
      isUnregisteredUnit:
          json['is_unregistered_unit'] == true || unitId == null,
      provinceId: _nullableString(json['province_id'] ?? provinceMap?['id']),
      provinceName: (json['province_name'] ?? provinceMap?['name'] ?? '')
          .toString()
          .trim(),
      regencyId: _nullableString(json['regency_id'] ?? regencyMap?['id']),
      regencyName: (json['regency_name'] ?? regencyMap?['name'] ?? '')
          .toString()
          .trim(),
      districtId: _nullableString(json['district_id'] ?? districtMap?['id']),
      districtName: (json['district_name'] ?? districtMap?['name'] ?? '')
          .toString()
          .trim(),
      villageId: _nullableString(json['village_id'] ?? villageMap?['id']),
      villageName: (json['village_name'] ?? villageMap?['name'] ?? '')
          .toString()
          .trim(),
      address: (json['address'] ?? unitMap?['address'] ?? '').toString().trim(),
      latitude: _asDouble(json['latitude'] ?? json['lat']) ?? 0.0,
      longitude: _asDouble(json['longitude'] ?? json['lng']) ?? 0.0,
      conditionStatus: (json['condition_status'] ?? 'normal')
          .toString()
          .trim(),
      urgencyLevel: _nullableString(json['urgency_level']),
      issueTags: tags,
      title: (json['title'] ?? '').toString().trim(),
      description: (json['description'] ?? json['notes'] ?? '')
          .toString()
          .trim(),
      attachments: attachments,
      statusCode: rawStatus.isEmpty ? parsedStatus.apiValue : rawStatus,
      statusLabel: rawStatusLabel.isEmpty ? parsedStatus.label : rawStatusLabel,
      adminNotes: _nullableString(json['admin_notes']),
      rejectionReason: _nullableString(json['rejection_reason']),
      pointsAwarded: ReportPointPolicy.parsePointsFromMap(json),
      statusHistory: history,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class IncineratorMyReportsResponseModel {
  final IncineratorSummaryModel summary;
  final List<IncineratorReportModel> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const IncineratorMyReportsResponseModel({
    required this.summary,
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  factory IncineratorMyReportsResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final dataMap = _asMap(json['data']);
    final summaryRaw =
        _asMap(json['summary']) ?? _asMap(dataMap?['summary']) ?? const {};
    final metaRaw =
        _asMap(json['meta']) ?? _asMap(dataMap?['meta']) ?? const {};

    final rawList = switch (json['data']) {
      List<dynamic> l => l,
      Map m when m['items'] is List => m['items'] as List,
      Map m when m['data'] is List => m['data'] as List,
      _ => json['items'] is List ? json['items'] as List : const <dynamic>[],
    };

    final items = rawList
        .whereType<Map>()
        .map(
          (e) => IncineratorReportModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();

    return IncineratorMyReportsResponseModel(
      summary: IncineratorSummaryModel.fromJson(summaryRaw),
      items: items,
      currentPage: _asInt(metaRaw['current_page'] ?? json['current_page']) ?? 1,
      lastPage: _asInt(metaRaw['last_page'] ?? json['last_page']) ?? 1,
      perPage: _asInt(metaRaw['per_page'] ?? json['per_page']) ?? 10,
      total: _asInt(metaRaw['total'] ?? json['total']) ?? items.length,
    );
  }
}

extension IncineratorAttachmentModelMapper on IncineratorAttachmentModel {
  IncineratorAttachmentEntity toEntity() =>
      IncineratorAttachmentEntity(url: url, isVideo: isVideo, name: name);
}

extension IncineratorStatusHistoryModelMapper on IncineratorStatusHistoryModel {
  IncineratorStatusHistoryEntity toEntity() => IncineratorStatusHistoryEntity(
    status: status,
    statusLabel: statusLabel,
    note: note,
    actorName: actorName,
    createdAt: createdAt,
  );
}

extension IncineratorSummaryModelMapper on IncineratorSummaryModel {
  IncineratorSummaryEntity toEntity() => IncineratorSummaryEntity(
    totalReports: totalReports,
    normalCount: normalCount,
    maintenanceCount: maintenanceCount,
    brokenCount: brokenCount,
    inactiveCount: inactiveCount,
    pendingCount: pendingCount,
    verifiedCount: verifiedCount,
  );
}

extension IncineratorReportModelMapper on IncineratorReportModel {
  IncineratorReportEntity toEntity() {
    final parsedCondition = IncineratorConditionStatus.fromApi(conditionStatus);
    final parsedStatus = IncineratorReportStatus.fromApi(statusCode);
    final parsedUrgency = IncineratorUrgencyLevel.fromApi(urgencyLevel);
    final parsedTags = issueTags
        .map(IncineratorIssueTag.fromApi)
        .whereType<IncineratorIssueTag>()
        .toList();

    return IncineratorReportEntity(
      id: id,
      ticketNumber: ticketNumber,
      unitId: unitId,
      unitCode: unitCode,
      unitName: unitName,
      isUnregisteredUnit: isUnregisteredUnit,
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
      conditionStatus: parsedCondition,
      urgencyLevel: parsedUrgency,
      issueTags: parsedTags,
      title: title,
      description: description,
      attachments: attachments.map((e) => e.toEntity()).toList(),
      status: parsedStatus,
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
}

extension IncineratorMyReportsResponseModelMapper
    on IncineratorMyReportsResponseModel {
  IncineratorReportPageEntity toEntity() => IncineratorReportPageEntity(
    summary: summary.toEntity(),
    items: items.map((e) => e.toEntity()).toList(),
    currentPage: currentPage,
    lastPage: lastPage,
    perPage: perPage,
    total: total,
  );
}

Map<String, dynamic>? _asMap(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : null;

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? _asDouble(dynamic value) {
  if (value is double) return value.isFinite ? value : null;
  if (value is num) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value.trim());
    return parsed != null && parsed.isFinite ? parsed : null;
  }
  return null;
}

String? _nullableString(dynamic value) {
  final s = value?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}
