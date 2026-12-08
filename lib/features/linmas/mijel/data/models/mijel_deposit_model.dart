import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';

double _toDouble(dynamic value, [double fallback = 0.0]) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? fallback;
  return fallback;
}

double? _toNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

int _toInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

String? _normalizePhotoUrl(dynamic rawValue) {
  final raw = rawValue?.toString().trim();
  if (raw == null || raw.isEmpty) return null;
  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    return raw;
  }

  String base = '';
  try {
    base = ApiConstants.baseUrl;
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
  } catch (_) {
    base = '';
  }

  var path = raw;
  if (path.startsWith('public/')) {
    path = path.substring(7);
  } else if (path.startsWith('/public/')) {
    path = path.substring(8);
  }

  if (path.startsWith('/storage/')) {
    return base.isNotEmpty ? '$base$path' : path;
  }
  if (path.startsWith('storage/')) {
    return base.isNotEmpty ? '$base/$path' : '/$path';
  }
  if (path.startsWith('/')) {
    return base.isNotEmpty ? '$base/storage$path' : '/storage$path';
  }
  return base.isNotEmpty ? '$base/storage/$path' : '/storage/$path';
}

class MijelSummaryModel {
  final int totalDeposits;
  final double totalVolumeLiter;
  final double totalValue;
  final double verifiedVolumeLiter;
  final double verifiedValue;
  final double pendingVolumeLiter;
  final double pendingValue;
  final double? pricePerLiter;

  const MijelSummaryModel({
    this.totalDeposits = 0,
    this.totalVolumeLiter = 0.0,
    this.totalValue = 0.0,
    this.verifiedVolumeLiter = 0.0,
    this.verifiedValue = 0.0,
    this.pendingVolumeLiter = 0.0,
    this.pendingValue = 0.0,
    this.pricePerLiter,
  });

  factory MijelSummaryModel.fromJson(Map<String, dynamic> json) {
    return MijelSummaryModel(
      totalDeposits: _toInt(json['total_deposits']),
      totalVolumeLiter: _toDouble(json['total_volume_liter']),
      totalValue: _toDouble(json['total_value']),
      verifiedVolumeLiter: _toDouble(json['verified_volume_liter']),
      verifiedValue: _toDouble(json['verified_value']),
      pendingVolumeLiter: _toDouble(json['pending_volume_liter']),
      pendingValue: _toDouble(json['pending_value']),
      pricePerLiter: _toNullableDouble(json['price_per_liter']),
    );
  }
}

extension MijelSummaryModelMapper on MijelSummaryModel {
  MijelSummaryEntity toEntity() => MijelSummaryEntity(
    totalDeposits: totalDeposits,
    totalVolumeLiter: totalVolumeLiter,
    totalValue: totalValue,
    verifiedVolumeLiter: verifiedVolumeLiter,
    verifiedValue: verifiedValue,
    pendingVolumeLiter: pendingVolumeLiter,
    pendingValue: pendingValue,
    pricePerLiter: pricePerLiter,
  );
}

class MijelMetaModel {
  final int total;
  final int currentPage;
  final int perPage;
  final int lastPage;

  const MijelMetaModel({
    this.total = 0,
    this.currentPage = 1,
    this.perPage = 10,
    this.lastPage = 1,
  });

  factory MijelMetaModel.fromJson(Map<String, dynamic> json) {
    return MijelMetaModel(
      total: _toInt(json['total']),
      currentPage: _toInt(json['current_page'], 1),
      perPage: _toInt(json['per_page'], 10),
      lastPage: _toInt(json['last_page'], 1),
    );
  }
}

class MijelDepositModel {
  final int id;
  final String code;
  final int locationId;
  final String locationName;
  final String locationAddress;
  final String locationVillage;
  final double volumeLiter;
  final double pricePerLiter;
  final double totalValue;
  final String reportDate;
  final String status;
  final String statusLabel;
  final String? rejectionReason;
  final String? notes;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MijelDepositModel({
    required this.id,
    required this.code,
    required this.locationId,
    required this.locationName,
    required this.locationAddress,
    required this.locationVillage,
    required this.volumeLiter,
    required this.pricePerLiter,
    required this.totalValue,
    required this.reportDate,
    required this.status,
    required this.statusLabel,
    this.rejectionReason,
    this.notes,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MijelDepositModel.fromJson(Map<String, dynamic> json) {
    final locationMap = json['location'] is Map
        ? Map<String, dynamic>.from(json['location'] as Map)
        : const <String, dynamic>{};

    final statusStr = (json['status']?.toString() ?? 'pending').trim();
    final parsedStatus = MijelDepositStatus.fromApiValue(statusStr);
    final rawStatusLabel = json['status_label']?.toString().trim();
    final id = _toInt(json['id']);
    final codeStr = json['code']?.toString().trim();

    final createdAt =
        DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ??
        DateTime.now();
    final updatedAt =
        DateTime.tryParse(json['updated_at']?.toString() ?? '')?.toLocal() ??
        createdAt;

    final rawRejection = json['rejection_reason']?.toString().trim();
    final rawNotes = json['notes']?.toString().trim();

    return MijelDepositModel(
      id: id,
      code: (codeStr != null && codeStr.isNotEmpty)
          ? codeStr
          : 'MJL-${createdAt.year}-$id',
      locationId: _toInt(locationMap['id'] ?? json['location_id']),
      locationName:
          (locationMap['name'] ?? json['location_name'] ?? '-').toString(),
      locationAddress:
          (locationMap['address'] ?? json['location_address'] ?? '').toString(),
      locationVillage:
          (locationMap['village_name'] ?? json['village_name'] ?? '')
              .toString(),
      volumeLiter: _toDouble(json['volume_liter']),
      pricePerLiter: _toDouble(json['price_per_liter']),
      totalValue: _toDouble(json['total_value']),
      reportDate: (json['report_date'] ?? '').toString(),
      status: statusStr,
      statusLabel: (rawStatusLabel != null && rawStatusLabel.isNotEmpty)
          ? rawStatusLabel
          : parsedStatus.defaultLabel,
      rejectionReason:
          (rawRejection != null && rawRejection.isNotEmpty) ? rawRejection : null,
      notes: (rawNotes != null && rawNotes.isNotEmpty) ? rawNotes : null,
      photoUrl: _normalizePhotoUrl(json['photo_url'] ?? json['photoUrl']),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension MijelDepositModelMapper on MijelDepositModel {
  MijelDepositEntity toEntity() => MijelDepositEntity(
    id: id,
    code: code,
    locationId: locationId,
    locationName: locationName,
    locationAddress: locationAddress,
    locationVillage: locationVillage,
    volumeLiter: volumeLiter,
    pricePerLiter: pricePerLiter,
    totalValue: totalValue,
    reportDate: reportDate,
    status: MijelDepositStatus.fromApiValue(status),
    statusLabel: statusLabel,
    rejectionReason: rejectionReason,
    notes: notes,
    photoUrl: photoUrl,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );
}

class MijelMyDepositsResponseModel {
  final MijelSummaryModel summary;
  final List<MijelDepositModel> items;
  final MijelMetaModel meta;

  const MijelMyDepositsResponseModel({
    this.summary = const MijelSummaryModel(),
    this.items = const [],
    this.meta = const MijelMetaModel(),
  });

  factory MijelMyDepositsResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final summaryMap = data['summary'] is Map
        ? Map<String, dynamic>.from(data['summary'] as Map)
        : const <String, dynamic>{};

    final metaMap = data['meta'] is Map
        ? Map<String, dynamic>.from(data['meta'] as Map)
        : const <String, dynamic>{};

    final rawItems = data['items'] is List
        ? data['items'] as List<dynamic>
        : const <dynamic>[];

    return MijelMyDepositsResponseModel(
      summary: MijelSummaryModel.fromJson(summaryMap),
      items: rawItems
          .whereType<Map>()
          .map((e) => MijelDepositModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      meta: MijelMetaModel.fromJson(metaMap),
    );
  }
}

extension MijelMyDepositsResponseModelMapper on MijelMyDepositsResponseModel {
  MijelPaginatedDepositsEntity toEntity() => MijelPaginatedDepositsEntity(
    items: items.map((e) => e.toEntity()).toList(),
    summary: summary.toEntity(),
    total: meta.total,
    currentPage: meta.currentPage,
    perPage: meta.perPage,
    lastPage: meta.lastPage,
  );
}
