import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_option_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';

class DataUpdateProfileModel {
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

  const DataUpdateProfileModel({
    required this.requiresDataUpdate,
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

  factory DataUpdateProfileModel.fromJson(Map<String, dynamic> rawJson) {
    final data = _unwrapPayload(rawJson);
    final completeness =
        _asMap(data['member_data_completeness']) ?? _asMap(data['completeness']);
    final profile =
        _asMap(data['profile']) ??
        _asMap(completeness?['current_profile']) ??
        _asMap(data['user']) ??
        const <String, dynamic>{};
    final regional = _extractRegionalAccess(profile) ?? _extractRegionalAccess(data);
    final sources = <Map<String, dynamic>>[
      profile,
      ?regional,
      ?completeness,
      data,
    ];

    final needsDataUpdate =
        _readNullableBool(data['needs_data_update']) ??
        _readNullableBool(completeness?['needs_data_update']);
    final isDataUpdated =
        _readNullableBool(data['is_data_updated']) ??
        _readNullableBool(completeness?['is_data_updated']);
    final requiresDataUpdate =
        needsDataUpdate ?? (isDataUpdated != null ? !isDataUpdated : true);

    final parsedGenders = _parseOptions(data['gender_options']);
    final parsedReligions = _parseOptions(data['religion_options']);

    final isCoordinateDummy =
        _firstBool(sources, const ['is_coordinate_dummy']) ?? false;
    final rawLatitude = _firstDouble(
      sources,
      const ['latitude', 'domicile_latitude'],
    );
    final rawLongitude = _firstDouble(
      sources,
      const ['longitude', 'domicile_longitude'],
    );
    final coordinatesRequired =
        _readNullableBool(data['coordinates_required']) ??
        (isCoordinateDummy || rawLatitude == null || rawLongitude == null);

    return DataUpdateProfileModel(
      requiresDataUpdate: requiresDataUpdate,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt:
          _readString(data['data_updated_at']) ??
          _readString(completeness?['data_updated_at']),
      completionPercentage:
          _readInt(data['completion_percentage']) ??
          _readInt(completeness?['completion_percentage']),
      ktpPhotoRequired:
          _readNullableBool(data['ktp_photo_required']) ?? true,
      profilePicRequired:
          _readNullableBool(data['profile_pic_required']) ?? true,
      coordinatesRequired: coordinatesRequired,
      isCoordinateDummy: isCoordinateDummy,
      canUpdatePosition:
          _readNullableBool(data['can_update_position']) ?? true,
      noticeMessage: _readString(data['notice_message']),
      declarationText: _readString(data['declaration_text']),
      genderOptions: parsedGenders.isNotEmpty
          ? parsedGenders
          : DataUpdateOptionEntity.defaultGenderOptions,
      religionOptions: parsedReligions.isNotEmpty
          ? parsedReligions
          : DataUpdateOptionEntity.defaultReligionOptions,
      nik: _firstString(sources, const ['nik']),
      name: _firstString(sources, const ['name']),
      birthDate: _firstString(
        sources,
        const ['birth_date', 'birthdate', 'tanggal_lahir'],
      ),
      gender: _firstString(sources, const ['gender'])?.toLowerCase(),
      genderLabel: _firstString(sources, const ['gender_label']),
      religion: _firstString(sources, const ['religion'])?.toLowerCase(),
      religionLabel: _firstString(sources, const ['religion_label']),
      address: _firstString(
        sources,
        const ['address', 'domicile_address', 'alamat'],
      ),
      phoneNumber: _firstString(sources, const ['phone', 'phone_number']),
      email: _firstString(sources, const ['email']),
      existingKtpPhotoUrl: _resolveStorageUrl(
        _firstString(sources, const ['ktp_photo_url', 'ktp_url', 'ktp_photo']),
      ),
      existingProfilePicUrl: _resolveStorageUrl(
        _firstString(
          sources,
          const ['profile_pic_url', 'profile_pic', 'photo_url', 'avatar'],
        ),
      ),
      provinceId: _firstString(
        sources,
        const ['province_id', 'domicile_province_id'],
      ),
      provinceName: _firstString(
        sources,
        const ['province_name', 'domicile_province_name'],
      ),
      provinceCode: _firstString(sources, const ['province_code']),
      regencyId: _firstString(
        sources,
        const ['regency_id', 'domicile_regency_id'],
      ),
      regencyName: _firstString(
        sources,
        const ['regency_name', 'domicile_regency_name'],
      ),
      regencyCode: _firstString(sources, const ['regency_code']),
      districtId: _firstString(
        sources,
        const ['district_id', 'domicile_district_id'],
      ),
      districtName: _firstString(
        sources,
        const ['district_name', 'domicile_district_name'],
      ),
      districtCode: _firstString(sources, const ['district_code']),
      villageId: _firstString(
        sources,
        const ['village_id', 'domicile_village_id'],
      ),
      villageName: _firstString(
        sources,
        const ['village_name', 'domicile_village_name'],
      ),
      villageCode: _firstString(sources, const ['village_code']),
      latitude: rawLatitude,
      longitude: rawLongitude,
      position: _firstString(sources, const ['position']),
    );
  }

  static Map<String, dynamic> _unwrapPayload(Map<String, dynamic> rawJson) {
    final nested = _asMap(rawJson['data']);
    if (nested != null) {
      return nested;
    }
    return rawJson;
  }

  static Map<String, dynamic>? _extractRegionalAccess(
    Map<String, dynamic> source,
  ) {
    final raw = source['regional_access'];
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    if (raw is List && raw.isNotEmpty && raw.first is Map) {
      return Map<String, dynamic>.from(raw.first as Map);
    }
    return null;
  }

  static List<DataUpdateOptionEntity> _parseOptions(dynamic raw) {
    if (raw is! List) return const [];
    final items = <DataUpdateOptionEntity>[];
    for (final entry in raw) {
      final map = _asMap(entry);
      if (map == null) continue;
      final value = _readString(map['value']) ?? _readString(map['id']);
      final label = _readString(map['label']) ?? _readString(map['name']);
      if (value == null || label == null) continue;
      items.add(DataUpdateOptionEntity(value: value, label: label));
    }
    return items;
  }

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }

  static String? _firstString(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      for (final key in keys) {
        final value = _readString(source[key]);
        if (value != null) return value;
      }
    }
    return null;
  }

  static double? _firstDouble(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      for (final key in keys) {
        final value = _readDouble(source[key]);
        if (value != null) return value;
      }
    }
    return null;
  }

  static bool? _firstBool(
    List<Map<String, dynamic>> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      for (final key in keys) {
        final value = _readNullableBool(source[key]);
        if (value != null) return value;
      }
    }
    return null;
  }

  static String? _readString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }

  static int? _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final trimmed = value.trim();
      return int.tryParse(trimmed) ?? double.tryParse(trimmed)?.toInt();
    }
    return null;
  }

  static double? _readDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  static bool? _readNullableBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1' || normalized == 'yes') {
        return true;
      }
      if (normalized == 'false' || normalized == '0' || normalized == 'no') {
        return false;
      }
    }
    return null;
  }

  static String? _resolveStorageUrl(String? rawPath) {
    if (rawPath == null || rawPath.trim().isEmpty) return null;
    final raw = rawPath.trim();
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;

    var cleanBase = ApiConstants.baseUrl;
    if (cleanBase.endsWith('/')) {
      cleanBase = cleanBase.substring(0, cleanBase.length - 1);
    }

    var path = raw;
    if (path.startsWith('public/')) {
      path = path.substring(7);
    } else if (path.startsWith('/public/')) {
      path = path.substring(8);
    }

    if (path.startsWith('/api/') || path.startsWith('/storage/')) {
      return '$cleanBase$path';
    }
    if (path.startsWith('api/') || path.startsWith('storage/')) {
      return '$cleanBase/$path';
    }
    if (path.startsWith('/')) {
      return '$cleanBase/storage$path';
    }
    return '$cleanBase/storage/$path';
  }
}

extension DataUpdateProfileModelMapper on DataUpdateProfileModel {
  DataUpdateProfileEntity toDomain() {
    return DataUpdateProfileEntity(
      requiresDataUpdate: requiresDataUpdate,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      completionPercentage: completionPercentage,
      ktpPhotoRequired: ktpPhotoRequired,
      profilePicRequired: profilePicRequired,
      coordinatesRequired: coordinatesRequired,
      isCoordinateDummy: isCoordinateDummy,
      canUpdatePosition: canUpdatePosition,
      noticeMessage: noticeMessage,
      declarationText: declarationText,
      genderOptions: genderOptions,
      religionOptions: religionOptions,
      nik: nik,
      name: name,
      birthDate: birthDate,
      gender: gender,
      genderLabel: genderLabel,
      religion: religion,
      religionLabel: religionLabel,
      address: address,
      phoneNumber: phoneNumber,
      email: email,
      existingKtpPhotoUrl: existingKtpPhotoUrl,
      existingProfilePicUrl: existingProfilePicUrl,
      provinceId: provinceId,
      provinceName: provinceName,
      provinceCode: provinceCode,
      regencyId: regencyId,
      regencyName: regencyName,
      regencyCode: regencyCode,
      districtId: districtId,
      districtName: districtName,
      districtCode: districtCode,
      villageId: villageId,
      villageName: villageName,
      villageCode: villageCode,
      latitude: latitude,
      longitude: longitude,
      position: position,
    );
  }
}
