import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:equatable/equatable.dart';

/// Master lokasi / kolam budidaya ikan terdaftar pada wilayah.
class BudidayaIkanSiteEntity extends Equatable {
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
  final BudidayaIkanFishType? defaultFishType;
  final BudidayaIkanStage? defaultStage;
  final String? lastConditionStatus;

  const BudidayaIkanSiteEntity({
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

  String get fullRegionLabel {
    final parts = [
      if (villageName.trim().isNotEmpty) 'Kel. $villageName',
      if (districtName.trim().isNotEmpty) 'Kec. $districtName',
      if (regencyName.trim().isNotEmpty) regencyName,
    ];
    return parts.join(', ');
  }

  BudidayaIkanSiteEntity copyWith({double? distanceMeters}) {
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
      distanceMeters: distanceMeters ?? this.distanceMeters,
      defaultFishType: defaultFishType,
      defaultStage: defaultStage,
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
    defaultFishType,
    defaultStage,
    lastConditionStatus,
  ];
}
