import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';

int _toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? fallback;
  return fallback;
}

int? _toNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim());
  return null;
}

double? _toNullableDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  return null;
}

String _toStr(dynamic v, [String fallback = '']) =>
    v is String ? v : (v?.toString() ?? fallback);

String? _toNullableStr(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

DateTime? _toDate(dynamic v) {
  if (v == null) return null;
  if (v is DateTime) return v;
  return DateTime.tryParse(v.toString().trim());
}

class BansosAttachmentModel {
  final int? id;
  final String fileName;
  final String mimeType;
  final int size;
  final String fileUrl;

  const BansosAttachmentModel({
    this.id,
    this.fileName = '',
    this.mimeType = 'image/webp',
    this.size = 0,
    this.fileUrl = '',
  });

  factory BansosAttachmentModel.fromJson(Map<String, dynamic> json) {
    return BansosAttachmentModel(
      id: _toNullableInt(json['id']),
      fileName: _toStr(json['file_name']),
      mimeType: _toStr(json['mime_type'], 'image/webp'),
      size: _toInt(json['size']),
      fileUrl: _toStr(json['file_url'] ?? json['file_path']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'file_name': fileName,
        'mime_type': mimeType,
        'size': size,
        'file_url': fileUrl,
      };
}

class BansosReceiptModel {
  final int id;
  final int programId;
  final String status;
  final String? rejectionReason;
  final String receivedDate;
  final String giverTier;
  final int? giverId;
  final String? giverCode;
  final String giverName;
  final String? notes;
  final double? latitude;
  final double? longitude;
  final String? createdAt;
  final String? updatedAt;
  final List<BansosAttachmentModel> attachments;

  const BansosReceiptModel({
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

  factory BansosReceiptModel.fromJson(Map<String, dynamic> json) {
    final rawAttachments = json['attachments'];
    final attachments = rawAttachments is List
        ? rawAttachments
            .whereType<Map>()
            .map(
              (e) => BansosAttachmentModel.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList()
        : const <BansosAttachmentModel>[];

    return BansosReceiptModel(
      id: _toInt(json['id']),
      programId: _toInt(json['program_id']),
      status: _toStr(json['status'], 'pending'),
      rejectionReason: _toNullableStr(json['rejection_reason']),
      receivedDate: _toStr(json['received_date']),
      giverTier: _toStr(json['giver_tier'], 'linmas'),
      giverId: _toNullableInt(json['giver_id']),
      giverCode: _toNullableStr(json['giver_code']),
      giverName: _toStr(json['giver_name']),
      notes: _toNullableStr(json['notes']),
      latitude: _toNullableDouble(json['latitude']),
      longitude: _toNullableDouble(json['longitude']),
      createdAt: _toNullableStr(json['created_at']),
      updatedAt: _toNullableStr(json['updated_at']),
      attachments: attachments,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'program_id': programId,
        'status': status,
        'rejection_reason': rejectionReason,
        'received_date': receivedDate,
        'giver_tier': giverTier,
        'giver_id': giverId,
        'giver_code': giverCode,
        'giver_name': giverName,
        'notes': notes,
        'latitude': latitude,
        'longitude': longitude,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'attachments': attachments.map((e) => e.toJson()).toList(),
      };
}

class BansosProgramModel {
  final int id;
  final String title;
  final String category;
  final String description;
  final String organizer;
  final String region;
  final String? startDate;
  final String? endDate;
  final String status;
  final String myReceiptStatus;
  final BansosReceiptModel? myReport;

  const BansosProgramModel({
    required this.id,
    required this.title,
    this.category = '',
    this.description = '',
    this.organizer = '',
    this.region = '',
    this.startDate,
    this.endDate,
    this.status = 'active',
    this.myReceiptStatus = 'not_reported',
    this.myReport,
  });

  factory BansosProgramModel.fromJson(Map<String, dynamic> json) {
    final rawReport = json['my_report'];
    return BansosProgramModel(
      id: _toInt(json['id']),
      title: _toStr(json['title']),
      category: _toStr(json['category']),
      description: _toStr(json['description']),
      organizer: _toStr(json['organizer']),
      region: _toStr(json['region']),
      startDate: _toNullableStr(json['start_date']),
      endDate: _toNullableStr(json['end_date']),
      status: _toStr(json['status'], 'active'),
      myReceiptStatus: _toStr(json['my_receipt_status'], 'not_reported'),
      myReport: rawReport is Map
          ? BansosReceiptModel.fromJson(Map<String, dynamic>.from(rawReport))
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'organizer': organizer,
        'region': region,
        'start_date': startDate,
        'end_date': endDate,
        'status': status,
        'my_receipt_status': myReceiptStatus,
        'my_report': myReport?.toJson(),
      };
}

class BansosGiverOptionModel {
  final int id;
  final String code;
  final String name;
  final String tier;
  final String region;
  final String? avatarUrl;

  const BansosGiverOptionModel({
    required this.id,
    this.code = '',
    required this.name,
    required this.tier,
    this.region = '',
    this.avatarUrl,
  });

  factory BansosGiverOptionModel.fromJson(Map<String, dynamic> json) {
    return BansosGiverOptionModel(
      id: _toInt(json['id']),
      code: _toStr(json['code']),
      name: _toStr(json['name']),
      tier: _toStr(json['tier'], 'linmas'),
      region: _toStr(json['region']),
      avatarUrl: _toNullableStr(json['avatar_url']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'tier': tier,
        'region': region,
        'avatar_url': avatarUrl,
      };
}

class BansosPaginatedProgramsModel {
  final List<BansosProgramModel> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const BansosPaginatedProgramsModel({
    required this.items,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  factory BansosPaginatedProgramsModel.fromJson(dynamic json) {
    if (json is List) {
      final list = json
          .whereType<Map>()
          .map((e) => BansosProgramModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return BansosPaginatedProgramsModel(
        items: list,
        currentPage: 1,
        lastPage: 1,
        total: list.length,
      );
    }
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final rawItems = map['items'] ?? map['data'];
      final items = rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (e) =>
                    BansosProgramModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList()
          : const <BansosProgramModel>[];
      final meta = map['meta'] is Map
          ? Map<String, dynamic>.from(map['meta'] as Map)
          : map;
      return BansosPaginatedProgramsModel(
        items: items,
        currentPage: _toInt(meta['current_page'], 1),
        lastPage: _toInt(meta['last_page'], 1),
        total: _toInt(meta['total'], items.length),
      );
    }
    return const BansosPaginatedProgramsModel(items: []);
  }

  Map<String, dynamic> toJson() => {
        'items': items.map((e) => e.toJson()).toList(),
        'meta': {
          'current_page': currentPage,
          'last_page': lastPage,
          'total': total,
        },
      };
}

extension BansosAttachmentModelMapper on BansosAttachmentModel {
  BansosAttachmentEntity toEntity() => BansosAttachmentEntity(
        id: id,
        fileName: fileName,
        mimeType: mimeType,
        size: size,
        fileUrl: fileUrl,
      );
}

extension BansosReceiptModelMapper on BansosReceiptModel {
  BansosReceiptEntity toEntity() => BansosReceiptEntity(
        id: id,
        programId: programId,
        status: BansosReceiptStatus.fromApi(status),
        rejectionReason: rejectionReason,
        receivedDate: _toDate(receivedDate) ?? DateTime.now(),
        giverTier: BansosGiverTier.fromApi(giverTier),
        giverId: giverId,
        giverCode: giverCode,
        giverName: giverName,
        notes: notes,
        latitude: latitude,
        longitude: longitude,
        createdAt: _toDate(createdAt),
        updatedAt: _toDate(updatedAt),
        attachments: attachments.map((e) => e.toEntity()).toList(),
      );
}

extension BansosProgramModelMapper on BansosProgramModel {
  BansosProgramEntity toEntity() => BansosProgramEntity(
        id: id,
        title: title,
        category: category,
        description: description,
        organizer: organizer,
        region: region,
        startDate: _toDate(startDate),
        endDate: _toDate(endDate),
        status: BansosProgramStatus.fromApi(status),
        myReceiptStatus: BansosReceiptStatus.fromApi(myReceiptStatus),
        myReport: myReport?.toEntity(),
      );
}

extension BansosGiverOptionModelMapper on BansosGiverOptionModel {
  BansosGiverOptionEntity toEntity() => BansosGiverOptionEntity(
        id: id,
        code: code,
        name: name,
        tier: BansosGiverTier.fromApi(tier),
        region: region,
        avatarUrl: avatarUrl,
      );
}

extension BansosPaginatedProgramsModelMapper on BansosPaginatedProgramsModel {
  BansosPaginatedProgramsEntity toEntity() => BansosPaginatedProgramsEntity(
        items: items.map((e) => e.toEntity()).toList(),
        currentPage: currentPage,
        lastPage: lastPage,
        total: total,
      );
}
