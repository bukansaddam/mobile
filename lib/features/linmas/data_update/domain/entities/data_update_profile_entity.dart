import 'package:akar/features/linmas/data_update/domain/entities/member_category_entity.dart';
import 'package:equatable/equatable.dart';

class DataUpdateProfileEntity extends Equatable {
  final bool requiresDataUpdate;
  final bool? needsDataUpdate;
  final bool? isDataUpdated;
  final String? dataUpdatedAt;
  final int? completionPercentage;
  final bool ktpPhotoRequired;
  final bool profilePicRequired;
  final String? noticeMessage;
  final String? declarationText;
  final List<MemberCategoryEntity> memberCategories;
  final String? nik;
  final String? name;
  final String? birthPlace;
  final String? birthDate;
  final String? address;
  final String? phoneNumber;
  final String? email;
  final String? existingKtpPhotoUrl;
  final String? existingProfilePicUrl;
  final String? domicileProvinceId;
  final String? domicileProvinceName;
  final String? domicileRegencyId;
  final String? domicileRegencyName;
  final String? domicileDistrictId;
  final String? domicileDistrictName;
  final String? domicileVillageId;
  final String? domicileVillageName;
  final String? domicilePostalCode;
  final String? domicileAddress;
  final double? domicileLatitude;
  final double? domicileLongitude;
  final String? memberCategoryId;

  const DataUpdateProfileEntity({
    this.requiresDataUpdate = true,
    this.needsDataUpdate,
    this.isDataUpdated,
    this.dataUpdatedAt,
    this.completionPercentage,
    this.ktpPhotoRequired = true,
    this.profilePicRequired = true,
    this.noticeMessage,
    this.declarationText,
    this.memberCategories = const [],
    this.nik,
    this.name,
    this.birthPlace,
    this.birthDate,
    this.address,
    this.phoneNumber,
    this.email,
    this.existingKtpPhotoUrl,
    this.existingProfilePicUrl,
    this.domicileProvinceId,
    this.domicileProvinceName,
    this.domicileRegencyId,
    this.domicileRegencyName,
    this.domicileDistrictId,
    this.domicileDistrictName,
    this.domicileVillageId,
    this.domicileVillageName,
    this.domicilePostalCode,
    this.domicileAddress,
    this.domicileLatitude,
    this.domicileLongitude,
    this.memberCategoryId,
  });

  @override
  List<Object?> get props => [
    requiresDataUpdate,
    needsDataUpdate,
    isDataUpdated,
    dataUpdatedAt,
    completionPercentage,
    ktpPhotoRequired,
    profilePicRequired,
    noticeMessage,
    declarationText,
    memberCategories,
    nik,
    name,
    birthPlace,
    birthDate,
    address,
    phoneNumber,
    email,
    existingKtpPhotoUrl,
    existingProfilePicUrl,
    domicileProvinceId,
    domicileProvinceName,
    domicileRegencyId,
    domicileRegencyName,
    domicileDistrictId,
    domicileDistrictName,
    domicileVillageId,
    domicileVillageName,
    domicilePostalCode,
    domicileAddress,
    domicileLatitude,
    domicileLongitude,
    memberCategoryId,
  ];
}
