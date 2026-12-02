import 'dart:io';

import 'package:equatable/equatable.dart';

class SubmitDataUpdateParams extends Equatable {
  final File? ktpPhoto;
  final File? profilePic;
  final String nik;
  final String name;
  final String birthPlace;
  final String birthDate;
  final String address;
  final String phoneNumber;
  final String email;
  final String domicileProvinceId;
  final String domicileProvinceName;
  final String domicileRegencyId;
  final String domicileRegencyName;
  final String domicileDistrictId;
  final String domicileDistrictName;
  final String domicileVillageId;
  final String domicileVillageName;
  final String domicilePostalCode;
  final String domicileAddress;
  final double? domicileLatitude;
  final double? domicileLongitude;
  final String memberCategoryId;
  final String? memberCategory;
  final bool declarationAccepted;

  const SubmitDataUpdateParams({
    this.ktpPhoto,
    this.profilePic,
    required this.nik,
    required this.name,
    required this.birthPlace,
    required this.birthDate,
    required this.address,
    required this.phoneNumber,
    required this.email,
    required this.domicileProvinceId,
    required this.domicileProvinceName,
    required this.domicileRegencyId,
    required this.domicileRegencyName,
    required this.domicileDistrictId,
    required this.domicileDistrictName,
    required this.domicileVillageId,
    required this.domicileVillageName,
    required this.domicilePostalCode,
    required this.domicileAddress,
    this.domicileLatitude,
    this.domicileLongitude,
    required this.memberCategoryId,
    this.memberCategory,
    required this.declarationAccepted,
  });

  @override
  List<Object?> get props => [
    ktpPhoto?.path,
    profilePic?.path,
    nik,
    name,
    birthPlace,
    birthDate,
    address,
    phoneNumber,
    email,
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
    memberCategory,
    declarationAccepted,
  ];
}
