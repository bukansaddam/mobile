import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_site_entity.dart';

class BudidayaIkanSiteModel {
  final int id;
  final String code;
  final String name;
  final String address;
  final String? provinceId;
  final String provinceName;
  final String? regencyId;
  final String regencyName;
  final String? districtId;
  final String districtName;
  final String? villageId;
  final String villageName;
  final double? latitude;
  final double? longitude;
  final double? distanceMeters;
  final String? defaultFishType;
  final String? defaultStage;
  final String? lastConditionStatus;

  const BudidayaIkanSiteModel({
    required this.id,
    required this.code,
    required this.name,
    required this.address,
    this.provinceId,
    this.provinceName = '',
    this.regencyId,
    this.regencyName = '',
    this.districtId,
    this.districtName = '',
    this.villageId,
    this.villageName = '',
    this.latitude,
    this.longitude,
    this.distanceMeters,
    this.defaultFishType,
    this.defaultStage,
    this.lastConditionStatus,
  });

  factory BudidayaIkanSiteModel.fromJson(Map<String, dynamic> json) {
    final province = json['province'] is Map
        ? Map<String, dynamic>.from(json['province'] as Map)
        : null;
    final regency = json['regency'] is Map
        ? Map<String, dynamic>.from(json['regency'] as Map)
        : null;
    final district = json['district'] is Map
        ? Map<String, dynamic>.from(json['district'] as Map)
        : null;
    final village = json['village'] is Map
        ? Map<String, dynamic>.from(json['village'] as Map)
        : null;

    return BudidayaIkanSiteModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: _readString(json['code']) ?? '',
      name: _readString(json['name']) ?? 'Lokasi Budidaya Ikan',
      address: _readString(json['address']) ?? '',
      provinceId:
          _readString(json['province_id']) ?? _readString(province?['id']),
      provinceName:
          _readString(json['province_name']) ??
          _readString(province?['name']) ??
          '',
      regencyId:
          _readString(json['regency_id']) ?? _readString(regency?['id']),
      regencyName:
          _readString(json['regency_name']) ??
          _readString(regency?['name']) ??
          '',
      districtId:
          _readString(json['district_id']) ?? _readString(district?['id']),
      districtName:
          _readString(json['district_name']) ??
          _readString(district?['name']) ??
          '',
      villageId:
          _readString(json['village_id']) ?? _readString(village?['id']),
      villageName:
          _readString(json['village_name']) ??
          _readString(village?['name']) ??
          '',
      latitude: _readDouble(json['latitude'] ?? json['lat']),
      longitude: _readDouble(json['longitude'] ?? json['lng']),
      distanceMeters: _readDouble(json['distance_meters'] ?? json['distance']),
      defaultFishType: _readString(
        json['default_fish_type'] ?? json['fish_type'],
      ),
      defaultStage: _readString(
        json['default_stage'] ?? json['cultivation_stage'],
      ),
      lastConditionStatus: _readString(json['last_condition_status']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'address': address,
      'province_id': provinceId,
      'province_name': provinceName,
      'regency_id': regencyId,
      'regency_name': regencyName,
      'district_id': districtId,
      'district_name': districtName,
      'village_id': villageId,
      'village_name': villageName,
      'latitude': latitude,
      'longitude': longitude,
      'distance_meters': distanceMeters,
      'default_fish_type': defaultFishType,
      'default_stage': defaultStage,
      'last_condition_status': lastConditionStatus,
    };
  }

  BudidayaIkanSiteEntity toEntity() {
    return BudidayaIkanSiteEntity(
      id: id,
      code: code,
      name: name,
      address: address,
      provinceId: provinceId,
      provinceName: provinceName,
      regencyId: regencyId,
      regencyName: regencyName,
      districtId: districtId,
      districtName: districtName,
      villageId: villageId,
      villageName: villageName,
      latitude: latitude,
      longitude: longitude,
      distanceMeters: distanceMeters,
      defaultFishType: BudidayaIkanFishType.fromApi(defaultFishType),
      defaultStage: BudidayaIkanStage.fromApi(defaultStage),
      lastConditionStatus: lastConditionStatus,
    );
  }

  static String? _readString(dynamic raw) {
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
