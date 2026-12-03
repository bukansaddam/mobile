import 'package:akar/core/constants/api_constants.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_entity.freezed.dart';

@freezed
abstract class AuthEntity with _$AuthEntity {
  const factory AuthEntity({
    String? message,
    required String accessToken,
    String? tokenType,
    bool? isInitialQuizCompleted,
    bool? isInitialQuizFilled,
    bool? needsDataUpdate,
    bool? isDataUpdated,
    String? dataUpdatedAt,
    int? completionPercentage,
    required UserEntity user,
  }) = _AuthEntity;
}

@freezed
abstract class UserEntity with _$UserEntity {
  const UserEntity._();

  const factory UserEntity({
    required int id,
    String? name,
    String? email,
    String? username,
    String? phoneNumber,
    String? nik,
    String? role,
    double? latitude,
    double? longitude,
    dynamic emailVerifiedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? villageMembersId,
    bool? isInitialQuizCompleted,
    bool? isInitialQuizFilled,
    bool? needsDataUpdate,
    bool? isDataUpdated,
    String? dataUpdatedAt,
    int? completionPercentage,
    String? birthPlace,
    String? birthDate,
    String? address,
    String? profilePic,
    String? ktpPhoto,
    @Default(0) int points,
  }) = _UserEntity;

  UserEntity mergePreservedSessionFields(UserEntity fallback) {
    final hasIncomingDataUpdateFlags =
        needsDataUpdate != null || isDataUpdated != null;
    final hasIncomingQuizFlags =
        isInitialQuizCompleted != null || isInitialQuizFilled != null;

    final resolvedNeedsDataUpdate = hasIncomingDataUpdateFlags
        ? needsDataUpdate
        : fallback.needsDataUpdate;
    final resolvedIsDataUpdated = hasIncomingDataUpdateFlags
        ? isDataUpdated
        : fallback.isDataUpdated;
    final resolvedDataUpdatedAt = hasIncomingDataUpdateFlags
        ? (dataUpdatedAt ??
              (resolvedNeedsDataUpdate == true ||
                      resolvedIsDataUpdated == false
                  ? null
                  : fallback.dataUpdatedAt))
        : (dataUpdatedAt ?? fallback.dataUpdatedAt);

    return copyWith(
      name: name ?? fallback.name,
      email: email ?? fallback.email,
      username: username ?? fallback.username,
      phoneNumber: phoneNumber ?? fallback.phoneNumber,
      nik: nik ?? fallback.nik,
      // Active session role wins for multi-role accounts when /me or refresh infers another role.
      role: fallback.role ?? role,
      latitude: latitude ?? fallback.latitude,
      longitude: longitude ?? fallback.longitude,
      emailVerifiedAt: emailVerifiedAt ?? fallback.emailVerifiedAt,
      createdAt: createdAt ?? fallback.createdAt,
      updatedAt: updatedAt ?? fallback.updatedAt,
      villageMembersId: villageMembersId ?? fallback.villageMembersId,
      isInitialQuizCompleted: hasIncomingQuizFlags
          ? isInitialQuizCompleted
          : fallback.isInitialQuizCompleted,
      isInitialQuizFilled: hasIncomingQuizFlags
          ? isInitialQuizFilled
          : fallback.isInitialQuizFilled,
      needsDataUpdate: resolvedNeedsDataUpdate,
      isDataUpdated: resolvedIsDataUpdated,
      dataUpdatedAt: resolvedDataUpdatedAt,
      completionPercentage:
          completionPercentage ?? fallback.completionPercentage,
      birthPlace: birthPlace ?? fallback.birthPlace,
      birthDate: birthDate ?? fallback.birthDate,
      address: address ?? fallback.address,
      profilePic: profilePic ?? fallback.profilePic,
      ktpPhoto: ktpPhoto ?? fallback.ktpPhoto,
    );
  }
}

extension UserEntityRoleExt on UserEntity {
  bool get hasCompletedInitialQuiz =>
      (isInitialQuizCompleted == true) || (isInitialQuizFilled == true);

  bool get requiresDataUpdate {
    if (needsDataUpdate != null) return needsDataUpdate!;
    if (isDataUpdated != null) return !isDataUpdated!;
    return false;
  }

  bool get isOfficer {
    final r = role?.toLowerCase();
    if (r == 'officer' || r == 'linmas') return true;
    if (r == 'member' || r == 'masyarakat') return false;

    final u = (username ?? '').trim().toLowerCase();
    if (u == 'officer') return true;
    if (u == 'member') return false;
    return villageMembersId != null;
  }

  bool get isMember => !isOfficer;
}

extension UserEntityPhotoExt on UserEntity {
  String? get displayProfilePic => _resolveStorageUrl(profilePic);

  String? get displayKtpPhoto => _resolveStorageUrl(ktpPhoto);

  String? _resolveStorageUrl(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) return null;
    final raw = rawValue.trim();
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;

    String cleanBase = ApiConstants.baseUrl;
    if (cleanBase.endsWith('/')) {
      cleanBase = cleanBase.substring(0, cleanBase.length - 1);
    }

    String path = raw;
    if (path.startsWith('public/')) {
      path = path.substring(7);
    } else if (path.startsWith('/public/')) {
      path = path.substring(8);
    }

    if (path.startsWith('/api/') || path.startsWith('/storage/')) {
      return '$cleanBase$path';
    } else if (path.startsWith('api/') || path.startsWith('storage/')) {
      return '$cleanBase/$path';
    } else if (path.startsWith('/')) {
      return '$cleanBase/storage$path';
    } else {
      return '$cleanBase/storage/$path';
    }
  }
}

extension AuthEntityExt on AuthEntity {
  bool get hasCompletedInitialQuiz =>
      (isInitialQuizCompleted == true) ||
      (isInitialQuizFilled == true) ||
      user.hasCompletedInitialQuiz;

  bool get requiresDataUpdate {
    if (needsDataUpdate != null) return needsDataUpdate!;
    if (isDataUpdated != null) return !isDataUpdated!;
    return user.requiresDataUpdate;
  }
}
