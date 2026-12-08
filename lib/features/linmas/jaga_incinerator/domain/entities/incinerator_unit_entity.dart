import 'package:equatable/equatable.dart';

/// Master unit incinerator terdaftar pada wilayah.
class IncineratorUnitEntity extends Equatable {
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

  const IncineratorUnitEntity({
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

  String get fullRegionLabel {
    final parts = [
      if (villageName.trim().isNotEmpty) 'Kel. $villageName',
      if (districtName.trim().isNotEmpty) 'Kec. $districtName',
      if (regencyName.trim().isNotEmpty) regencyName,
    ];
    return parts.join(', ');
  }

  IncineratorUnitEntity copyWith({double? distanceMeters}) {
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
      distanceMeters: distanceMeters ?? this.distanceMeters,
      lastConditionStatus: lastConditionStatus,
    );
  }

  @override
  List<Object?> get props => [
    id,
    code,
    name,
    address,
    provinceId,
    provinceName,
    regencyId,
    regencyName,
    districtId,
    districtName,
    villageId,
    villageName,
    latitude,
    longitude,
    distanceMeters,
    lastConditionStatus,
  ];
}
