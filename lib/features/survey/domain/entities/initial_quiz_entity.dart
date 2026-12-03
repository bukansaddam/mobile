class InitialQuizOptionEntity {
  final int id;
  final String key;
  final String value;
  final String label;
  final int position;
  final bool triggersSubInput;

  const InitialQuizOptionEntity({
    required this.id,
    required this.key,
    required this.value,
    required this.label,
    this.position = 0,
    this.triggersSubInput = false,
  });

  String get displayLabel {
    if (label.isEmpty) return key.toUpperCase();
    final lower = label.trim().toLowerCase();
    final keyPrefix = '${key.toLowerCase()}.';
    if (lower.startsWith(keyPrefix)) return label;
    return '${key.toUpperCase()}. $label';
  }
}

class InitialQuizQuestionEntity {
  final int id;
  final int? questionNumber;
  final String? questionCode;
  final String text;
  final String type;
  final bool hasSubInput;
  final String? subInputLabel;
  final String? subInputType;
  final String? subInputTriggerValue;
  final bool isRequired;
  final List<InitialQuizOptionEntity> options;

  const InitialQuizQuestionEntity({
    required this.id,
    this.questionNumber,
    this.questionCode,
    required this.text,
    required this.type,
    this.hasSubInput = false,
    this.subInputLabel,
    this.subInputType,
    this.subInputTriggerValue,
    this.isRequired = true,
    this.options = const [],
  });

  bool isOptionTriggeringSubInput(String? selectedValue) {
    if (selectedValue == null) return false;
    final normalized = selectedValue.trim().toLowerCase();

    // Check if the selected option explicitly has triggersSubInput == true
    for (final opt in options) {
      if (opt.value.trim().toLowerCase() == normalized &&
          opt.triggersSubInput) {
        return true;
      }
    }

    // Check if subInputTriggerValue matches
    if (hasSubInput &&
        subInputTriggerValue != null &&
        subInputTriggerValue!.isNotEmpty) {
      return subInputTriggerValue!.trim().toLowerCase() == normalized;
    }

    return false;
  }
}

class MemberCompletenessFieldEntity {
  final String field;
  final String label;
  final String status;
  final String? issueCode;
  final String? issueMessage;
  final dynamic value;
  final String? displayValue;

  const MemberCompletenessFieldEntity({
    required this.field,
    required this.label,
    required this.status,
    this.issueCode,
    this.issueMessage,
    this.value,
    this.displayValue,
  });

  bool get isMissing => status == 'missing';
  bool get isNeedsUpdate => status == 'needs_update';
  bool get isComplete => status == 'complete' || status == 'valid';
}

class MemberCurrentProfileEntity {
  final int? id;
  final int? villageMembersId;
  final String? username;
  final String? name;
  final String? email;
  final String? emailVerifiedAt;
  final List<String> roles;
  final String? status;
  final String? nik;
  final String? birthDate;
  final String? gender;
  final String? religion;
  final String? phone;
  final String? address;
  final String? position;
  final String? nipNrp;
  final String? profilePic;
  final String? ktpUrl;
  final String? ktaUrl;
  final String? assignmentLevel;
  final String? province;
  final String? regency;
  final String? district;
  final String? village;
  final String? primaryVillage;
  final double? latitude;
  final double? longitude;
  final bool isCoordinateDummy;
  final bool isEmergency;
  final int points;
  final String? aslinmasMemberId;
  final String? membershipNo;
  final String? registeredAt;
  final bool isActive;
  final String? aslinmasSyncedAt;
  final String? createdAt;
  final String? updatedAt;

  const MemberCurrentProfileEntity({
    this.id,
    this.villageMembersId,
    this.username,
    this.name,
    this.email,
    this.emailVerifiedAt,
    this.roles = const [],
    this.status,
    this.nik,
    this.birthDate,
    this.gender,
    this.religion,
    this.phone,
    this.address,
    this.position,
    this.nipNrp,
    this.profilePic,
    this.ktpUrl,
    this.ktaUrl,
    this.assignmentLevel,
    this.province,
    this.regency,
    this.district,
    this.village,
    this.primaryVillage,
    this.latitude,
    this.longitude,
    this.isCoordinateDummy = false,
    this.isEmergency = false,
    this.points = 0,
    this.aslinmasMemberId,
    this.membershipNo,
    this.registeredAt,
    this.isActive = true,
    this.aslinmasSyncedAt,
    this.createdAt,
    this.updatedAt,
  });
}

class MemberDataCompletenessEntity {
  final bool isComplete;
  final bool needsDataUpdate;
  final bool isDataUpdated;
  final String? dataUpdatedAt;
  final int completionPercentage;
  final int totalFields;
  final int filledCount;
  final int emptyCount;
  final int needsUpdateCount;
  final int incompleteCount;
  final List<String> emptyFields;
  final List<String> needsUpdateFields;
  final List<MemberCompletenessFieldEntity> fields;
  final MemberCurrentProfileEntity? currentProfile;

  const MemberDataCompletenessEntity({
    this.isComplete = false,
    this.needsDataUpdate = false,
    this.isDataUpdated = false,
    this.dataUpdatedAt,
    this.completionPercentage = 0,
    this.totalFields = 0,
    this.filledCount = 0,
    this.emptyCount = 0,
    this.needsUpdateCount = 0,
    this.incompleteCount = 0,
    this.emptyFields = const [],
    this.needsUpdateFields = const [],
    this.fields = const [],
    this.currentProfile,
  });

  bool get isKtpMissing =>
      emptyFields.contains('ktp_url') ||
      needsUpdateFields.contains('ktp_url') ||
      (currentProfile?.ktpUrl?.trim().isEmpty ?? true);

  MemberCompletenessFieldEntity? fieldByName(String name) {
    for (final item in fields) {
      if (item.field == name) return item;
    }
    return null;
  }
}

class InitialQuizResponseEntity {
  final bool success;
  final bool hasSubmitted;
  final bool isInitialQuizCompleted;
  final bool isInitialQuizFilled;
  final String? submittedAt;
  final bool isAslinmasMember;
  final bool? isDataUpdated;
  final String? dataUpdatedAt;
  final bool? needsDataUpdate;
  final int? completionPercentage;
  final MemberDataCompletenessEntity? memberDataCompleteness;
  final List<InitialQuizQuestionEntity> questions;
  final String? message;

  const InitialQuizResponseEntity({
    this.success = false,
    this.hasSubmitted = false,
    this.isInitialQuizCompleted = false,
    this.isInitialQuizFilled = false,
    this.submittedAt,
    this.isAslinmasMember = false,
    this.isDataUpdated,
    this.dataUpdatedAt,
    this.needsDataUpdate,
    this.completionPercentage,
    this.memberDataCompleteness,
    this.questions = const [],
    this.message,
  });

  bool get isAlreadyCompleted =>
      hasSubmitted || isInitialQuizCompleted || isInitialQuizFilled;

  bool get requiresDataUpdate {
    final explicitNeeds =
        needsDataUpdate ?? memberDataCompleteness?.needsDataUpdate;
    if (explicitNeeds != null) return explicitNeeds;
    if (isDataUpdated != null) return !isDataUpdated!;
    return false;
  }
}
