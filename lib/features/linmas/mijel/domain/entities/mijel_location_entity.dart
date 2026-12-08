import 'package:equatable/equatable.dart';

/// Entitas domain untuk satu titik kumpul minyak jelantah.
class MijelLocationEntity extends Equatable {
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

  /// Tarif khusus titik kumpul (null berarti mengikuti tarif global server).
  final double? pricePerLiter;
  final bool isActive;
  final double? distanceMeters;

  const MijelLocationEntity({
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
    this.distanceMeters,
  });

  MijelLocationEntity copyWith({double? distanceMeters}) {
    return MijelLocationEntity(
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
      distanceMeters: distanceMeters ?? this.distanceMeters,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    address,
    villageName,
    districtName,
    regencyName,
    managerName,
    phone,
    latitude,
    longitude,
    pricePerLiter,
    isActive,
    distanceMeters,
  ];
}

/// Hasil daftar titik kumpul beserta tarif global default dari server.
class MijelLocationsResultEntity extends Equatable {
  final double? defaultPricePerLiter;
  final List<MijelLocationEntity> locations;

  const MijelLocationsResultEntity({
    this.defaultPricePerLiter,
    this.locations = const [],
  });

  @override
  List<Object?> get props => [defaultPricePerLiter, locations];
}
