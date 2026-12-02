import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/member_category_entity.dart';

class DataUpdateProfileModel {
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

  const DataUpdateProfileModel({
    required this.requiresDataUpdate,
    this.needsDataUpdate,
    this.isDataUpdated,
    this.dataUpdatedAt,
    this.completionPercentage,
    this.ktpPhotoRequired = true,
    this.profilePicRequired = true,
    this.noticeMessage,
    this.declarationText,
    this.memberCategories = MemberCategoryEntity.fallbackDefaults,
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

  static const List<MemberCategoryEntity> defaultMemberCategories =
      MemberCategoryEntity.fallbackDefaults;

  factory DataUpdateProfileModel.fromJson(Map<String, dynamic> rawJson) {
    final data = _unwrapPayload(rawJson);
    final profile = _asMap(data['profile']) ??
        _asMap(data['user']) ??
        const <String, dynamic>{};
    final sources = <Map<String, dynamic>>[profile, data];

    final needsDataUpdate = _readNullableBool(data['needs_data_update']);
    final isDataUpdated = _readNullableBool(data['is_data_updated']);
    final requiresDataUpdate =
        needsDataUpdate ?? (isDataUpdated != null ? !isDataUpdated : true);

    final parsedCategories = _parseCategories(data['member_categories']);

    return DataUpdateProfileModel(
      requiresDataUpdate: requiresDataUpdate,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: _readString(data['data_updated_at']),
      completionPercentage: _readInt(data['completion_percentage']),
      ktpPhotoRequired:
          _readNullableBool(data['ktp_photo_required']) ?? true,
      profilePicRequired:
          _readNullableBool(data['profile_pic_required']) ?? true,
      noticeMessage: _readString(data['notice_message']),
      declarationText: _readString(data['declaration_text']),
      memberCategories: parsedCategories.isNotEmpty
          ? parsedCategories
          : defaultMemberCategories,
      nik: _firstString(sources, const ['nik']),
      name: _firstString(sources, const ['name']),
      birthPlace: _firstString(
        sources,
        const ['birth_place', 'birthplace', 'tempat_lahir'],
      ),
      birthDate: _firstString(
        sources,
        const ['birth_date', 'birthdate', 'tanggal_lahir'],
      ),
      address: _firstString(sources, const ['address', 'alamat']),
      phoneNumber: _firstString(sources, const ['phone', 'phone_number']),
      email: _firstString(sources, const ['email']),
      existingKtpPhotoUrl: _resolveStorageUrl(
        _firstString(sources, const ['ktp_photo_url', 'ktp_url', 'ktp_photo']),
      ),
      existingProfilePicUrl: _resolveStorageUrl(
        _firstString(
          sources,
          const ['profile_pic_url', 'profile_pic', 'photo_url', 'photo'],
        ),
      ),
      domicileProvinceId: _firstString(sources, const ['domicile_province_id']),
      domicileProvinceName: _firstString(
        sources,
        const ['domicile_province_name'],
      ),
      domicileRegencyId: _firstString(sources, const ['domicile_regency_id']),
      domicileRegencyName: _firstString(
        sources,
        const ['domicile_regency_name'],
      ),
      domicileDistrictId: _firstString(sources, const ['domicile_district_id']),
      domicileDistrictName: _firstString(
        sources,
        const ['domicile_district_name'],
      ),
      domicileVillageId: _firstString(sources, const ['domicile_village_id']),
      domicileVillageName: _firstString(
        sources,
        const ['domicile_village_name'],
      ),
      domicilePostalCode: _firstString(
        sources,
        const ['domicile_postal_code', 'postal_code'],
      ),
      domicileAddress: _firstString(sources, const ['domicile_address']),
      domicileLatitude: _firstDouble(
        sources,
        const ['domicile_latitude', 'latitude'],
      ),
      domicileLongitude: _firstDouble(
        sources,
        const ['domicile_longitude', 'longitude'],
      ),
      memberCategoryId: _firstString(sources, const ['member_category_id']),
    );
  }

  factory DataUpdateProfileModel.fromMePayload(Map<String, dynamic> rawJson) {
    final payload = _unwrapPayload(rawJson);
    final userMap = _asMap(payload['user']) ?? payload;
    final villageMember =
        _asMap(userMap['village_member']) ?? _asMap(payload['village_member']);
    final publicMember =
        _asMap(userMap['public_member']) ?? _asMap(payload['public_member']);
    final regionalAccess = _firstMap(
      userMap['regional_access'] ??
          villageMember?['regional_access'] ??
          payload['regional_access'],
    );

    final hasUserFlags =
        userMap['needs_data_update'] != null ||
        userMap['is_data_updated'] != null;
    final needsDataUpdate = hasUserFlags
        ? _readNullableBool(userMap['needs_data_update'])
        : _readNullableBool(payload['needs_data_update']);
    final isDataUpdated = hasUserFlags
        ? _readNullableBool(userMap['is_data_updated'])
        : _readNullableBool(payload['is_data_updated']);
    // Legacy /me payloads without flags must not unlock an already gated officer.
    final requiresDataUpdate =
        needsDataUpdate ?? (isDataUpdated != null ? !isDataUpdated : true);

    final sources = <Map<String, dynamic>>[
      userMap,
      ?villageMember,
      ?publicMember,
      payload,
    ];
    final regionSources = <Map<String, dynamic>>[
      ...sources,
      ?regionalAccess,
    ];

    return DataUpdateProfileModel(
      requiresDataUpdate: requiresDataUpdate,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt:
          _readString(userMap['data_updated_at']) ??
          _readString(payload['data_updated_at']),
      completionPercentage:
          _readInt(userMap['completion_percentage']) ??
          _readInt(payload['completion_percentage']),
      ktpPhotoRequired: true,
      profilePicRequired: true,
      memberCategories: defaultMemberCategories,
      nik: _firstString(sources, const ['nik']),
      name: _firstString(sources, const ['name']),
      birthPlace: _firstString(
        sources,
        const ['birth_place', 'birthplace', 'tempat_lahir'],
      ),
      birthDate: _firstString(
        sources,
        const ['birth_date', 'birthdate', 'tanggal_lahir'],
      ),
      address: _firstString(sources, const ['address', 'alamat']),
      phoneNumber: _firstString(sources, const ['phone', 'phone_number']),
      email: _firstString(sources, const ['email']),
      existingKtpPhotoUrl: _resolveStorageUrl(
        _firstString(sources, const ['ktp_photo_url', 'ktp_url', 'ktp_photo']),
      ),
      existingProfilePicUrl: _resolveStorageUrl(
        _firstString(
          sources,
          const [
            'profile_pic_url',
            'profile_pic',
            'photo_url',
            'photo',
            'avatar',
          ],
        ),
      ),
      domicileProvinceId:
          _firstString(regionSources, const ['domicile_province_id', 'province_id']) ??
          _readNestedRegionField(regionalAccess, 'province', 'id'),
      domicileProvinceName:
          _firstString(regionSources, const ['domicile_province_name', 'province_name']) ??
          _readNestedRegionField(regionalAccess, 'province', 'name'),
      domicileRegencyId:
          _firstString(regionSources, const ['domicile_regency_id', 'regency_id', 'city_id']) ??
          _readNestedRegionField(regionalAccess, 'regency', 'id'),
      domicileRegencyName:
          _firstString(regionSources, const ['domicile_regency_name', 'regency_name', 'city_name']) ??
          _readNestedRegionField(regionalAccess, 'regency', 'name'),
      domicileDistrictId:
          _firstString(regionSources, const ['domicile_district_id', 'district_id']) ??
          _readNestedRegionField(regionalAccess, 'district', 'id'),
      domicileDistrictName:
          _firstString(regionSources, const ['domicile_district_name', 'district_name']) ??
          _readNestedRegionField(regionalAccess, 'district', 'name'),
      domicileVillageId:
          _firstString(regionSources, const ['domicile_village_id', 'village_id']) ??
          _readNestedRegionField(regionalAccess, 'village', 'id'),
      domicileVillageName:
          _firstString(regionSources, const ['domicile_village_name', 'village_name']) ??
          _readNestedRegionField(regionalAccess, 'village', 'name'),
      domicilePostalCode: _firstString(
        regionSources,
        const ['domicile_postal_code', 'postal_code'],
      ),
      domicileAddress: _firstString(
        regionSources,
        const ['domicile_address'],
      ),
      domicileLatitude: _firstDouble(
        regionSources,
        const ['domicile_latitude', 'latitude'],
      ),
      domicileLongitude: _firstDouble(
        regionSources,
        const ['domicile_longitude', 'longitude'],
      ),
      memberCategoryId: _firstString(sources, const ['member_category_id']),
    );
  }

  static Map<String, dynamic> _unwrapPayload(Map<String, dynamic> rawJson) {
    final data = _asMap(rawJson['data']);
    if (data != null &&
        rawJson['profile'] == null &&
        rawJson['member_categories'] == null &&
        rawJson['needs_data_update'] == null &&
        rawJson['is_data_updated'] == null &&
        rawJson['id'] == null &&
        rawJson['user'] == null) {
      return data;
    }
    return rawJson;
  }

  static List<MemberCategoryEntity> _parseCategories(dynamic raw) {
    if (raw is! List) return const [];
    final categories = <MemberCategoryEntity>[];
    for (final item in raw) {
      final map = _asMap(item);
      if (map == null) continue;
      final id = _readString(map['id']) ?? _readString(map['code']);
      final name = _readString(map['name']);
      if (id == null || name == null) continue;
      categories.add(
        MemberCategoryEntity(
          id: id,
          code: _readString(map['code']) ?? id,
          name: name,
          description: _readString(map['description']),
        ),
      );
    }
    return categories;
  }

  static Map<String, dynamic>? _asMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  static Map<String, dynamic>? _firstMap(dynamic raw) {
    if (raw is Map) return _asMap(raw);
    if (raw is List) {
      for (final item in raw) {
        final map = _asMap(item);
        if (map != null) return map;
      }
    }
    return null;
  }

  static String? _readNestedRegionField(
    Map<String, dynamic>? regionalAccess,
    String parentKey,
    String childKey,
  ) {
    final nested = _asMap(regionalAccess?[parentKey]);
    return _readString(nested?[childKey]);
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

  static String? _readString(dynamic raw) {
    if (raw == null) return null;
    final text = raw.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _readInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) {
      final text = raw.trim();
      return int.tryParse(text) ?? double.tryParse(text)?.toInt();
    }
    return null;
  }

  static double? _readDouble(dynamic raw) {
    if (raw is double) return raw.isFinite ? raw : null;
    if (raw is num) {
      final val = raw.toDouble();
      return val.isFinite ? val : null;
    }
    if (raw is String) {
      final parsed = double.tryParse(raw.trim());
      return parsed != null && parsed.isFinite ? parsed : null;
    }
    return null;
  }

  static bool? _readNullableBool(dynamic raw) {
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

  static String? _resolveStorageUrl(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) return null;
    final raw = rawValue.trim();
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

    if (path.startsWith('/storage/')) {
      return '$cleanBase$path';
    } else if (path.startsWith('storage/')) {
      return '$cleanBase/$path';
    } else if (path.startsWith('/')) {
      return '$cleanBase/storage$path';
    } else {
      return '$cleanBase/storage/$path';
    }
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
      noticeMessage: noticeMessage,
      declarationText: declarationText,
      memberCategories: memberCategories,
      nik: nik,
      name: name,
      birthPlace: birthPlace,
      birthDate: birthDate,
      address: address,
      phoneNumber: phoneNumber,
      email: email,
      existingKtpPhotoUrl: existingKtpPhotoUrl,
      existingProfilePicUrl: existingProfilePicUrl,
      domicileProvinceId: domicileProvinceId,
      domicileProvinceName: domicileProvinceName,
      domicileRegencyId: domicileRegencyId,
      domicileRegencyName: domicileRegencyName,
      domicileDistrictId: domicileDistrictId,
      domicileDistrictName: domicileDistrictName,
      domicileVillageId: domicileVillageId,
      domicileVillageName: domicileVillageName,
      domicilePostalCode: domicilePostalCode,
      domicileAddress: domicileAddress,
      domicileLatitude: domicileLatitude,
      domicileLongitude: domicileLongitude,
      memberCategoryId: memberCategoryId,
    );
  }
}
