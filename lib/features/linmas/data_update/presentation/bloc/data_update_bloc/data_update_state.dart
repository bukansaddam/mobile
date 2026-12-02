part of 'data_update_bloc.dart';

enum DataUpdateStatus {
  initial,
  loadingProfile,
  loadError,
  alreadyCompleted,
  ready,
  scanningKtp,
  submitting,
  submitted,
  failure,
}

class DataUpdateState extends Equatable {
  final DataUpdateStatus status;
  final DataUpdateProfileEntity? profile;
  final KtpOcrEntity? ocrResult;
  final String? ocrPhotoPath;
  final Map<String, List<String>> fieldErrors;
  final String? errorMessage;
  final bool isInvalidKtpPhoto;
  final UserEntity? updatedUser;
  final int submissionSeq;

  const DataUpdateState({
    this.status = DataUpdateStatus.initial,
    this.profile,
    this.ocrResult,
    this.ocrPhotoPath,
    this.fieldErrors = const {},
    this.errorMessage,
    this.isInvalidKtpPhoto = false,
    this.updatedUser,
    this.submissionSeq = 0,
  });

  int? get firstErrorStep {
    if (fieldErrors.isEmpty) return null;
    int? earliest;
    for (final rawKey in fieldErrors.keys) {
      final step = _stepIndexForFieldKey(rawKey);
      if (step != null && (earliest == null || step < earliest)) {
        earliest = step;
      }
    }
    return earliest;
  }

  static int? _stepIndexForFieldKey(String rawKey) {
    final key = rawKey.trim().toLowerCase();
    if (key == 'ktp_photo' || key == 'profile_pic' || key == 'photo') {
      return 0;
    }
    if (key == 'nik' ||
        key == 'name' ||
        key == 'birth_date' ||
        key == 'gender' ||
        key == 'religion' ||
        key == 'address' ||
        key == 'domicile_address') {
      return 1;
    }
    if (key == 'phone' || key == 'phone_number' || key == 'email') {
      return 2;
    }
    if (key.startsWith('domicile_') ||
        key == 'province_id' ||
        key == 'regency_id' ||
        key == 'district_id' ||
        key == 'village_id' ||
        key == 'latitude' ||
        key == 'longitude') {
      return 3;
    }
    if (key == 'position' ||
        key == 'member_category_id' ||
        key == 'member_category') {
      return 4;
    }
    if (key == 'declaration_accepted') {
      return 5;
    }
    return null;
  }

  DataUpdateState copyWith({
    DataUpdateStatus? status,
    DataUpdateProfileEntity? profile,
    bool clearProfile = false,
    KtpOcrEntity? ocrResult,
    bool clearOcrResult = false,
    String? ocrPhotoPath,
    bool clearOcrPhotoPath = false,
    Map<String, List<String>>? fieldErrors,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? isInvalidKtpPhoto,
    UserEntity? updatedUser,
    bool clearUpdatedUser = false,
    int? submissionSeq,
  }) {
    final resolvedFieldErrors = fieldErrors == null
        ? this.fieldErrors
        : (fieldErrors.isEmpty
              ? const <String, List<String>>{}
              : Map<String, List<String>>.unmodifiable({
                  for (final entry in fieldErrors.entries)
                    entry.key: List<String>.unmodifiable(entry.value),
                }));
    return DataUpdateState(
      status: status ?? this.status,
      profile: clearProfile ? null : (profile ?? this.profile),
      ocrResult: clearOcrResult ? null : (ocrResult ?? this.ocrResult),
      ocrPhotoPath: clearOcrPhotoPath
          ? null
          : (ocrPhotoPath ?? this.ocrPhotoPath),
      fieldErrors: resolvedFieldErrors,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      isInvalidKtpPhoto: isInvalidKtpPhoto ?? this.isInvalidKtpPhoto,
      updatedUser: clearUpdatedUser ? null : (updatedUser ?? this.updatedUser),
      submissionSeq: submissionSeq ?? this.submissionSeq,
    );
  }

  @override
  List<Object?> get props => [
    status,
    profile,
    ocrResult,
    ocrPhotoPath,
    fieldErrors,
    errorMessage,
    isInvalidKtpPhoto,
    updatedUser,
    submissionSeq,
  ];
}
