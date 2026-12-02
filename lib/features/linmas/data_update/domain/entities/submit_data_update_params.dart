import 'dart:io';

import 'package:equatable/equatable.dart';

class SubmitDataUpdateParams extends Equatable {
  final File? ktpPhoto;
  final File? profilePic;
  final String nik;
  final String name;
  final String birthDate;
  final String? gender;
  final String religion;
  final String address;
  final String phoneNumber;
  final String email;
  final String provinceId;
  final String regencyId;
  final String districtId;
  final String villageId;
  final double? latitude;
  final double? longitude;
  final String? position;
  final bool declarationAccepted;

  const SubmitDataUpdateParams({
    this.ktpPhoto,
    this.profilePic,
    required this.nik,
    required this.name,
    required this.birthDate,
    this.gender,
    required this.religion,
    required this.address,
    required this.phoneNumber,
    required this.email,
    required this.provinceId,
    required this.regencyId,
    required this.districtId,
    required this.villageId,
    this.latitude,
    this.longitude,
    this.position,
    required this.declarationAccepted,
  });

  @override
  List<Object?> get props => [
    ktpPhoto?.path,
    profilePic?.path,
    nik,
    name,
    birthDate,
    gender,
    religion,
    address,
    phoneNumber,
    email,
    provinceId,
    regencyId,
    districtId,
    villageId,
    latitude,
    longitude,
    position,
    declarationAccepted,
  ];
}
