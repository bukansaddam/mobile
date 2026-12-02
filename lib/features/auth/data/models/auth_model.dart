import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_model.freezed.dart';
part 'auth_model.g.dart';

@freezed
abstract class AuthModel with _$AuthModel {
  const AuthModel._();

  const factory AuthModel({
    @JsonKey(name: "message") String? message,
    @JsonKey(name: "access_token") required String accessToken,
    @JsonKey(name: "refresh_token") String? refreshToken,
    @JsonKey(name: "token_type") String? tokenType,
    @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)
    bool? isInitialQuizCompleted,
    @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)
    bool? isInitialQuizFilled,
    @JsonKey(name: "needs_data_update", readValue: _readNullableBool)
    bool? needsDataUpdate,
    @JsonKey(name: "is_data_updated", readValue: _readNullableBool)
    bool? isDataUpdated,
    @JsonKey(name: "data_updated_at", readValue: _readNullableString)
    String? dataUpdatedAt,
    @JsonKey(name: "completion_percentage", readValue: _readNullableInt)
    int? completionPercentage,
    @JsonKey(name: "user") required UserModel user,
  }) = _AuthModel;

  factory AuthModel.fromJson(Map<String, dynamic> json) =>
      _$AuthModelFromJson(json);

  factory AuthModel.fromPayload(Map<String, dynamic> rawMap) {
    final outer = Map<String, dynamic>.from(rawMap);
    final map =
        outer['data'] is Map &&
            !outer.containsKey('access_token') &&
            !outer.containsKey('token')
        ? Map<String, dynamic>.from(outer['data'] as Map)
        : outer;

    if (map['message'] == null && outer['message'] != null) {
      map['message'] = outer['message'];
    }
    if ((map['access_token'] == null ||
            map['access_token'].toString().isEmpty) &&
        map['token'] != null) {
      map['access_token'] = map['token'];
    }

    if (map['user'] is Map) {
      final userMap = Map<String, dynamic>.from(map['user'] as Map);
      copyRootFlagsToUserMap(map, userMap);
      map['user'] = userMap;
    }

    return AuthModel.fromJson(map);
  }

  static void copyRootFlagsToUserMap(
    Map<String, dynamic> root,
    Map<String, dynamic> userMap,
  ) {
    final userHasQuizFlags =
        userMap['is_initial_quiz_completed'] != null ||
        userMap['is_initial_quiz_filled'] != null;
    if (!userHasQuizFlags) {
      if (root['is_initial_quiz_completed'] != null) {
        userMap['is_initial_quiz_completed'] =
            root['is_initial_quiz_completed'];
      }
      if (root['is_initial_quiz_filled'] != null) {
        userMap['is_initial_quiz_filled'] = root['is_initial_quiz_filled'];
      }
    }

    final userHasDataUpdateFlags =
        userMap['needs_data_update'] != null ||
        userMap['is_data_updated'] != null;
    if (!userHasDataUpdateFlags) {
      if (root['needs_data_update'] != null) {
        userMap['needs_data_update'] = root['needs_data_update'];
      }
      if (root['is_data_updated'] != null) {
        userMap['is_data_updated'] = root['is_data_updated'];
      }
    }

    if (userMap['data_updated_at'] == null &&
        root['data_updated_at'] != null) {
      userMap['data_updated_at'] = root['data_updated_at'];
    }
    if (userMap['completion_percentage'] == null &&
        root['completion_percentage'] != null) {
      userMap['completion_percentage'] = root['completion_percentage'];
    }
  }

  UserModel resolveUserWithRootFlags() {
    final hasUserDataUpdateFlags =
        user.needsDataUpdate != null || user.isDataUpdated != null;
    final hasUserQuizFlags =
        user.isInitialQuizCompleted != null || user.isInitialQuizFilled != null;
    return user.copyWith(
      isInitialQuizCompleted: hasUserQuizFlags
          ? user.isInitialQuizCompleted
          : isInitialQuizCompleted,
      isInitialQuizFilled: hasUserQuizFlags
          ? user.isInitialQuizFilled
          : isInitialQuizFilled,
      needsDataUpdate: hasUserDataUpdateFlags
          ? user.needsDataUpdate
          : needsDataUpdate,
      isDataUpdated: hasUserDataUpdateFlags
          ? user.isDataUpdated
          : isDataUpdated,
      dataUpdatedAt: user.dataUpdatedAt ?? dataUpdatedAt,
      completionPercentage: user.completionPercentage ?? completionPercentage,
    );
  }
}

Object? _readNullableBool(Map json, String key) {
  final raw = json[key];
  if (raw == null) return null;
  if (raw is bool) return raw;
  if (raw is num) return raw != 0;
  if (raw is String) {
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return null;
}

Object? _readNullableInt(Map json, String key) {
  final raw = json[key];
  if (raw == null) return null;
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  if (raw is String) {
    final trimmed = raw.trim();
    return int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt();
  }
  return null;
}

Object? _readNullableString(Map json, String key) {
  final raw = json[key];
  if (raw == null) return null;
  final text = raw.toString().trim();
  return text.isEmpty ? null : text;
}

String? _firstNonEmptyString(Iterable<Object?> candidates) {
  for (final candidate in candidates) {
    if (candidate == null) continue;
    final value = candidate.toString().trim();
    if (value.isNotEmpty) return value;
  }
  return null;
}

Object? _readPhone(Map json, String key) {
  return _firstNonEmptyString([
    json['phone'],
    json['phone_number'],
    if (json['public_member'] is Map) json['public_member']['phone'],
    if (json['village_member'] is Map) json['village_member']['phone'],
  ]);
}

Object? _readRole(Map json, String key) {
  if (json['role'] != null) return json['role'].toString();

  final username = (json['username'] ?? '').toString().trim().toLowerCase();
  if (username == 'officer') {
    return 'officer';
  }
  if (username == 'member') {
    return 'member';
  }

  if (json['roles'] is List && (json['roles'] as List).isNotEmpty) {
    final first = (json['roles'] as List).first;
    if (first is Map && first['name'] != null) return first['name'].toString();
    return first.toString();
  }
  if (json['village_members_id'] != null) return 'officer';
  if (json['public_member'] != null) return 'member';
  return null;
}

Object? _readAddress(Map json, String key) {
  return _firstNonEmptyString([
    json['address'],
    json['alamat'],
    if (json['public_member'] is Map) json['public_member']['address'],
    if (json['village_member'] is Map) json['village_member']['address'],
  ]);
}

Object? _readBirthPlace(Map json, String key) {
  return _firstNonEmptyString([
    json['birth_place'],
    json['birthplace'],
    json['tempat_lahir'],
    if (json['public_member'] is Map) json['public_member']['birth_place'],
    if (json['village_member'] is Map) json['village_member']['birth_place'],
  ]);
}

Object? _readBirthDate(Map json, String key) {
  return _firstNonEmptyString([
    json['birth_date'],
    json['birthdate'],
    json['tanggal_lahir'],
    if (json['public_member'] is Map) json['public_member']['birth_date'],
    if (json['village_member'] is Map) json['village_member']['birth_date'],
  ]);
}

Object? _readProfilePic(Map json, String key) {
  return _firstNonEmptyString([
    json['profile_pic'],
    json['profile_pic_url'],
    json['profile_photo'],
    json['avatar'],
    json['photo'],
    json['photo_url'],
    if (json['public_member'] is Map) ...[
      json['public_member']['profile_pic'],
      json['public_member']['photo_url'],
    ],
    if (json['village_member'] is Map) ...[
      json['village_member']['photo_url'],
      json['village_member']['profile_pic'],
      json['village_member']['profile_pic_url'],
    ],
  ]);
}

Object? _readKtpPhoto(Map json, String key) {
  return _firstNonEmptyString([
    json['ktp_photo_url'],
    json['ktp_url'],
    json['ktp_photo'],
    if (json['village_member'] is Map) ...[
      json['village_member']['ktp_url'],
      json['village_member']['ktp_photo_url'],
      json['village_member']['ktp_photo'],
    ],
    if (json['public_member'] is Map) ...[
      json['public_member']['ktp_url'],
      json['public_member']['ktp_photo_url'],
      json['public_member']['ktp_photo'],
    ],
  ]);
}

Object? _readPoints(Map json, String key) {
  dynamic raw = json['points'] ?? json['total_points'] ?? json['point'];
  if (raw == null && json['public_member'] is Map) {
    raw = json['public_member']['points'] ??
        json['public_member']['total_points'] ??
        json['public_member']['point'];
  }
  if (raw == null && json['village_member'] is Map) {
    raw = json['village_member']['points'] ??
        json['village_member']['total_points'] ??
        json['village_member']['point'];
  }
  if (raw is num) {
    final val = raw.toInt();
    return val > 0 ? val : 0;
  }
  if (raw is String) {
    final cleaned = raw.trim();
    final intVal = int.tryParse(cleaned);
    if (intVal != null) return intVal > 0 ? intVal : 0;
    final doubleVal = double.tryParse(cleaned);
    if (doubleVal != null) {
      final val = doubleVal.toInt();
      return val > 0 ? val : 0;
    }
  }
  return 0;
}

@freezed
abstract class UserModel with _$UserModel {
  const UserModel._();

  const factory UserModel({
    @JsonKey(name: "id") required int id,
    @JsonKey(name: "name") String? name,
    @JsonKey(name: "email") String? email,
    @JsonKey(name: "username") String? username,
    @JsonKey(name: "phone", readValue: _readPhone) String? phoneNumber,
    @JsonKey(name: "nik") String? nik,
    @JsonKey(name: "role", readValue: _readRole) String? role,
    @JsonKey(name: "latitude") double? latitude,
    @JsonKey(name: "longitude") double? longitude,
    @JsonKey(name: "email_verified_at") dynamic emailVerifiedAt,
    @JsonKey(name: "created_at") DateTime? createdAt,
    @JsonKey(name: "updated_at") DateTime? updatedAt,
    @JsonKey(name: "village_members_id") int? villageMembersId,
    @JsonKey(name: "is_initial_quiz_completed", readValue: _readNullableBool)
    bool? isInitialQuizCompleted,
    @JsonKey(name: "is_initial_quiz_filled", readValue: _readNullableBool)
    bool? isInitialQuizFilled,
    @JsonKey(name: "needs_data_update", readValue: _readNullableBool)
    bool? needsDataUpdate,
    @JsonKey(name: "is_data_updated", readValue: _readNullableBool)
    bool? isDataUpdated,
    @JsonKey(name: "data_updated_at", readValue: _readNullableString)
    String? dataUpdatedAt,
    @JsonKey(name: "completion_percentage", readValue: _readNullableInt)
    int? completionPercentage,
    @JsonKey(name: "birth_place", readValue: _readBirthPlace)
    String? birthPlace,
    @JsonKey(name: "birth_date", readValue: _readBirthDate) String? birthDate,
    @JsonKey(name: "address", readValue: _readAddress) String? address,
    @JsonKey(name: "profile_pic", readValue: _readProfilePic)
    String? profilePic,
    @JsonKey(name: "ktp_photo", readValue: _readKtpPhoto) String? ktpPhoto,
    @JsonKey(name: "points", readValue: _readPoints) @Default(0) int points,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  UserModel mergePreservedSessionFields(UserModel cached) {
    final hasIncomingDataUpdateFlags =
        needsDataUpdate != null || isDataUpdated != null;
    final hasIncomingQuizFlags =
        isInitialQuizCompleted != null || isInitialQuizFilled != null;

    final resolvedNeedsDataUpdate = hasIncomingDataUpdateFlags
        ? needsDataUpdate
        : cached.needsDataUpdate;
    final resolvedIsDataUpdated = hasIncomingDataUpdateFlags
        ? isDataUpdated
        : cached.isDataUpdated;
    final resolvedDataUpdatedAt = hasIncomingDataUpdateFlags
        ? (dataUpdatedAt ??
              (resolvedNeedsDataUpdate == true ||
                      resolvedIsDataUpdated == false
                  ? null
                  : cached.dataUpdatedAt))
        : (dataUpdatedAt ?? cached.dataUpdatedAt);

    return copyWith(
      name: name ?? cached.name,
      email: email ?? cached.email,
      username: username ?? cached.username,
      phoneNumber: phoneNumber ?? cached.phoneNumber,
      nik: nik ?? cached.nik,
      // Active session role wins for multi-role accounts when /me or refresh infers another role.
      role: cached.role ?? role,
      latitude: latitude ?? cached.latitude,
      longitude: longitude ?? cached.longitude,
      emailVerifiedAt: emailVerifiedAt ?? cached.emailVerifiedAt,
      createdAt: createdAt ?? cached.createdAt,
      updatedAt: updatedAt ?? cached.updatedAt,
      villageMembersId: villageMembersId ?? cached.villageMembersId,
      isInitialQuizCompleted: hasIncomingQuizFlags
          ? isInitialQuizCompleted
          : cached.isInitialQuizCompleted,
      isInitialQuizFilled: hasIncomingQuizFlags
          ? isInitialQuizFilled
          : cached.isInitialQuizFilled,
      needsDataUpdate: resolvedNeedsDataUpdate,
      isDataUpdated: resolvedIsDataUpdated,
      dataUpdatedAt: resolvedDataUpdatedAt,
      completionPercentage:
          completionPercentage ?? cached.completionPercentage,
      birthPlace: birthPlace ?? cached.birthPlace,
      birthDate: birthDate ?? cached.birthDate,
      address: address ?? cached.address,
      profilePic: profilePic ?? cached.profilePic,
      ktpPhoto: ktpPhoto ?? cached.ktpPhoto,
    );
  }
}
