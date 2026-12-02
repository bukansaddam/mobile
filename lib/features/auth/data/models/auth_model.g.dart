// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthModel _$AuthModelFromJson(Map<String, dynamic> json) => _AuthModel(
  message: json['message'] as String?,
  accessToken: json['access_token'] as String,
  refreshToken: json['refresh_token'] as String?,
  tokenType: json['token_type'] as String?,
  isInitialQuizCompleted:
      _readNullableBool(json, 'is_initial_quiz_completed') as bool?,
  isInitialQuizFilled:
      _readNullableBool(json, 'is_initial_quiz_filled') as bool?,
  needsDataUpdate: _readNullableBool(json, 'needs_data_update') as bool?,
  isDataUpdated: _readNullableBool(json, 'is_data_updated') as bool?,
  dataUpdatedAt: _readNullableString(json, 'data_updated_at') as String?,
  completionPercentage:
      (_readNullableInt(json, 'completion_percentage') as num?)?.toInt(),
  user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AuthModelToJson(_AuthModel instance) =>
    <String, dynamic>{
      'message': instance.message,
      'access_token': instance.accessToken,
      'refresh_token': instance.refreshToken,
      'token_type': instance.tokenType,
      'is_initial_quiz_completed': instance.isInitialQuizCompleted,
      'is_initial_quiz_filled': instance.isInitialQuizFilled,
      'needs_data_update': instance.needsDataUpdate,
      'is_data_updated': instance.isDataUpdated,
      'data_updated_at': instance.dataUpdatedAt,
      'completion_percentage': instance.completionPercentage,
      'user': instance.user,
    };

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String?,
  email: json['email'] as String?,
  username: json['username'] as String?,
  phoneNumber: _readPhone(json, 'phone') as String?,
  nik: json['nik'] as String?,
  role: _readRole(json, 'role') as String?,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  emailVerifiedAt: json['email_verified_at'],
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  villageMembersId: (json['village_members_id'] as num?)?.toInt(),
  isInitialQuizCompleted:
      _readNullableBool(json, 'is_initial_quiz_completed') as bool?,
  isInitialQuizFilled:
      _readNullableBool(json, 'is_initial_quiz_filled') as bool?,
  needsDataUpdate: _readNullableBool(json, 'needs_data_update') as bool?,
  isDataUpdated: _readNullableBool(json, 'is_data_updated') as bool?,
  dataUpdatedAt: _readNullableString(json, 'data_updated_at') as String?,
  completionPercentage:
      (_readNullableInt(json, 'completion_percentage') as num?)?.toInt(),
  birthPlace: _readBirthPlace(json, 'birth_place') as String?,
  birthDate: _readBirthDate(json, 'birth_date') as String?,
  address: _readAddress(json, 'address') as String?,
  profilePic: _readProfilePic(json, 'profile_pic') as String?,
  ktpPhoto: _readKtpPhoto(json, 'ktp_photo') as String?,
  points: (_readPoints(json, 'points') as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'username': instance.username,
      'phone': instance.phoneNumber,
      'nik': instance.nik,
      'role': instance.role,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'email_verified_at': instance.emailVerifiedAt,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'village_members_id': instance.villageMembersId,
      'is_initial_quiz_completed': instance.isInitialQuizCompleted,
      'is_initial_quiz_filled': instance.isInitialQuizFilled,
      'needs_data_update': instance.needsDataUpdate,
      'is_data_updated': instance.isDataUpdated,
      'data_updated_at': instance.dataUpdatedAt,
      'completion_percentage': instance.completionPercentage,
      'birth_place': instance.birthPlace,
      'birth_date': instance.birthDate,
      'address': instance.address,
      'profile_pic': instance.profilePic,
      'ktp_photo': instance.ktpPhoto,
      'points': instance.points,
    };
