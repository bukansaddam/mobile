import 'package:akar/features/linmas/mijel/domain/entities/mijel_location_entity.dart';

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

class MijelLocationModel {
  final int id;
  final String name;
  final String address;
  final String villageName;
  final String districtName;
  final String regencyName;
  final String managerName;
  final String phone;
  final double? latitude;
  final double? longitude;
  final double? pricePerLiter;
  final bool isActive;

  const MijelLocationModel({
    required this.id,
    required this.name,
    required this.address,
    this.villageName = '',
    this.districtName = '',
    this.regencyName = '',
    this.managerName = '',
    this.phone = '',
    this.latitude,
    this.longitude,
    this.pricePerLiter,
    this.isActive = true,
  });

  factory MijelLocationModel.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['is_active'];
    final isActive = activeRaw == null
        ? true
        : (activeRaw == true || activeRaw == 1 || activeRaw == '1');

    return MijelLocationModel(
      id: _toInt(json['id']),
      name: (json['name'] ?? json['nama'] ?? '-').toString(),
      address: (json['address'] ?? json['alamat'] ?? '').toString(),
      villageName: (json['village_name'] ?? json['kelurahan'] ?? '').toString(),
      districtName: (json['district_name'] ?? '').toString(),
      regencyName: (json['regency_name'] ?? '').toString(),
      managerName: (json['manager_name'] ?? json['pengelola'] ?? '').toString(),
      phone: (json['phone'] ?? json['kontak'] ?? '').toString(),
      latitude: _toNullableDouble(json['latitude'] ?? json['lat']),
      longitude: _toNullableDouble(json['longitude'] ?? json['lng']),
      pricePerLiter: _toNullableDouble(json['price_per_liter']),
      isActive: isActive,
    );
  }
}

extension MijelLocationModelMapper on MijelLocationModel {
  MijelLocationEntity toEntity() => MijelLocationEntity(
    id: id,
    name: name,
    address: address,
    villageName: villageName,
    districtName: districtName,
    regencyName: regencyName,
    managerName: managerName,
    phone: phone,
    latitude: latitude,
    longitude: longitude,
    pricePerLiter: pricePerLiter,
    isActive: isActive,
  );
}

class MijelLocationsResponseModel {
  final double? defaultPricePerLiter;
  final List<MijelLocationModel> items;

  const MijelLocationsResponseModel({
    this.defaultPricePerLiter,
    this.items = const [],
  });

  factory MijelLocationsResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;

    final rawItems = data['items'] is List
        ? data['items'] as List<dynamic>
        : (json['data'] is List ? json['data'] as List<dynamic> : const []);

    return MijelLocationsResponseModel(
      defaultPricePerLiter: _toNullableDouble(data['default_price_per_liter']),
      items: rawItems
          .whereType<Map>()
          .map(
            (e) => MijelLocationModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .where((loc) => loc.isActive)
          .toList(),
    );
  }
}

extension MijelLocationsResponseModelMapper on MijelLocationsResponseModel {
  MijelLocationsResultEntity toEntity() => MijelLocationsResultEntity(
    defaultPricePerLiter: defaultPricePerLiter,
    locations: items.map((e) => e.toEntity()).toList(),
  );
}
