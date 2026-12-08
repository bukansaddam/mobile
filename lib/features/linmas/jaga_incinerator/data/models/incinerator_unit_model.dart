import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_unit_entity.dart';

class IncineratorUnitModel {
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
  final String? lastConditionStatus;

  const IncineratorUnitModel({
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
    this.lastConditionStatus,
  });

  factory IncineratorUnitModel.fromJson(Map<String, dynamic> json) {
    final provinceMap = _asMap(json['province']);
    final regencyMap = _asMap(json['regency']);
    final districtMap = _asMap(json['district']);
    final villageMap = _asMap(json['village']);

    return IncineratorUnitModel(
      id: _asInt(json['id']) ?? 0,
      code: _asString(json['code'] ?? json['unit_code']),
      name: _asString(json['name'] ?? json['unit_name']),
      address: _asString(json['address']),
      provinceId: _asNullableString(
        json['province_id'] ?? provinceMap?['id'],
      ),
      provinceName: _asString(
        json['province_name'] ?? provinceMap?['name'],
      ),
      regencyId: _asNullableString(
        json['regency_id'] ?? regencyMap?['id'],
      ),
      regencyName: _asString(
        json['regency_name'] ?? regencyMap?['name'],
      ),
      districtId: _asNullableString(
        json['district_id'] ?? districtMap?['id'],
      ),
      districtName: _asString(
        json['district_name'] ?? districtMap?['name'],
      ),
      villageId: _asNullableString(
        json['village_id'] ?? villageMap?['id'],
      ),
      villageName: _asString(
        json['village_name'] ?? villageMap?['name'],
      ),
      latitude: _asDouble(json['latitude'] ?? json['lat']),
      longitude: _asDouble(json['longitude'] ?? json['lng']),
      distanceMeters: _asDouble(json['distance_meters'] ?? json['distance']),
      lastConditionStatus: _asNullableString(json['last_condition_status']),
    );
  }

  static List<IncineratorUnitModel> listFromResponse(dynamic raw) {
    final list = switch (raw) {
      List<dynamic> l => l,
      Map m when m['data'] is List => m['data'] as List,
      Map m when m['units'] is List => m['units'] as List,
      Map m when m['items'] is List => m['items'] as List,
      _ => const <dynamic>[],
    };
    return list
        .whereType<Map>()
        .map((e) => IncineratorUnitModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Map<String, dynamic>? _asMap(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value is double) return value.isFinite ? value : null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value.trim());
      return parsed != null && parsed.isFinite ? parsed : null;
    }
    return null;
  }

  static String _asString(dynamic value) => value?.toString().trim() ?? '';

  static String? _asNullableString(dynamic value) {
    final s = value?.toString().trim();
    return (s == null || s.isEmpty) ? null : s;
  }
}

extension IncineratorUnitModelMapper on IncineratorUnitModel {
  IncineratorUnitEntity toEntity() {
    return IncineratorUnitEntity(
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
      lastConditionStatus: lastConditionStatus,
    );
  }
}
