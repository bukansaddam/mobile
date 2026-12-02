import 'package:akar/features/linmas/data_update/domain/entities/data_update_option_entity.dart';
import 'package:equatable/equatable.dart';

class DataUpdateProfileEntity extends Equatable {
  final bool requiresDataUpdate;
  final bool? needsDataUpdate;
  final bool? isDataUpdated;
  final String? dataUpdatedAt;
  final int? completionPercentage;
  final bool ktpPhotoRequired;
  final bool profilePicRequired;
  final bool coordinatesRequired;
  final bool isCoordinateDummy;
  final bool canUpdatePosition;
  final String? noticeMessage;
  final String? declarationText;
  final List<DataUpdateOptionEntity> genderOptions;
  final List<DataUpdateOptionEntity> religionOptions;
  final String? nik;
  final String? name;
  final String? birthDate;
  final String? gender;
  final String? genderLabel;
  final String? religion;
  final String? religionLabel;
  final String? address;
  final String? phoneNumber;
  final String? email;
  final String? existingKtpPhotoUrl;
  final String? existingProfilePicUrl;
  final String? provinceId;
  final String? provinceName;
  final String? provinceCode;
  final String? regencyId;
  final String? regencyName;
  final String? regencyCode;
  final String? districtId;
  final String? districtName;
  final String? districtCode;
  final String? villageId;
  final String? villageName;
  final String? villageCode;
  final double? latitude;
  final double? longitude;
  final String? position;

  const DataUpdateProfileEntity({
    this.requiresDataUpdate = true,
    this.needsDataUpdate,
    this.isDataUpdated,
    this.dataUpdatedAt,
    this.completionPercentage,
    this.ktpPhotoRequired = true,
    this.profilePicRequired = true,
    this.coordinatesRequired = false,
    this.isCoordinateDummy = false,
    this.canUpdatePosition = true,
    this.noticeMessage,
    this.declarationText,
    this.genderOptions = DataUpdateOptionEntity.defaultGenderOptions,
    this.religionOptions = DataUpdateOptionEntity.defaultReligionOptions,
    this.nik,
    this.name,
    this.birthDate,
    this.gender,
    this.genderLabel,
    this.religion,
    this.religionLabel,
    this.address,
    this.phoneNumber,
    this.email,
    this.existingKtpPhotoUrl,
    this.existingProfilePicUrl,
    this.provinceId,
    this.provinceName,
    this.provinceCode,
    this.regencyId,
    this.regencyName,
    this.regencyCode,
    this.districtId,
    this.districtName,
    this.districtCode,
    this.villageId,
    this.villageName,
    this.villageCode,
    this.latitude,
    this.longitude,
    this.position,
  });

  bool get needsFreshCoordinates => coordinatesRequired || isCoordinateDummy;

  @override
  List<Object?> get props => [
    requiresDataUpdate,
    needsDataUpdate,
    isDataUpdated,
    dataUpdatedAt,
    completionPercentage,
    ktpPhotoRequired,
    profilePicRequired,
    coordinatesRequired,
    isCoordinateDummy,
    canUpdatePosition,
    noticeMessage,
    declarationText,
    genderOptions,
    religionOptions,
    nik,
    name,
    birthDate,
    gender,
    genderLabel,
    religion,
    religionLabel,
    address,
    phoneNumber,
    email,
    existingKtpPhotoUrl,
    existingProfilePicUrl,
    provinceId,
    provinceName,
    provinceCode,
    regencyId,
    regencyName,
    regencyCode,
    districtId,
    districtName,
    districtCode,
    villageId,
    villageName,
    villageCode,
    latitude,
    longitude,
    position,
  ];
}
