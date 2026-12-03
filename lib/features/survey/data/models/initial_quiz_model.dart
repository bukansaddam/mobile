class InitialQuizOptionModel {
  final int id;
  final String key;
  final String value;
  final String label;
  final int position;
  final bool triggersSubInput;

  const InitialQuizOptionModel({
    required this.id,
    required this.key,
    required this.value,
    required this.label,
    this.position = 0,
    this.triggersSubInput = false,
  });

  factory InitialQuizOptionModel.fromJson(Map<String, dynamic> json) {
    return InitialQuizOptionModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      key: json['key']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      position: json['position'] is int
          ? json['position'] as int
          : int.tryParse(json['position']?.toString() ?? '') ?? 0,
      triggersSubInput: json['triggers_sub_input'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'key': key,
      'value': value,
      'label': label,
      'position': position,
      'triggers_sub_input': triggersSubInput,
    };
  }
}

class InitialQuizQuestionModel {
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
  final List<InitialQuizOptionModel> options;

  const InitialQuizQuestionModel({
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

  factory InitialQuizQuestionModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    List<InitialQuizOptionModel> parsedOptions = [];
    if (rawOptions is List) {
      parsedOptions = rawOptions
          .whereType<Map>()
          .map(
            (e) =>
                InitialQuizOptionModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    }

    return InitialQuizQuestionModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '') ?? 0,
      questionNumber: json['question_number'] is int
          ? json['question_number'] as int
          : int.tryParse(json['question_number']?.toString() ?? ''),
      questionCode: json['question_code']?.toString(),
      text: json['text']?.toString() ?? '',
      type: json['type']?.toString() ?? 'single_choice',
      hasSubInput: json['has_sub_input'] as bool? ?? false,
      subInputLabel: json['sub_input_label']?.toString(),
      subInputType: json['sub_input_type']?.toString(),
      subInputTriggerValue: json['sub_input_trigger_value']?.toString(),
      isRequired: json['is_required'] as bool? ?? true,
      options: parsedOptions,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_number': questionNumber,
      'question_code': questionCode,
      'text': text,
      'type': type,
      'has_sub_input': hasSubInput,
      'sub_input_label': subInputLabel,
      'sub_input_type': subInputType,
      'sub_input_trigger_value': subInputTriggerValue,
      'is_required': isRequired,
      'options': options.map((e) => e.toJson()).toList(),
    };
  }
}

class MemberCompletenessFieldModel {
  final String field;
  final String label;
  final String status;
  final String? issueCode;
  final String? issueMessage;
  final dynamic value;
  final String? displayValue;

  const MemberCompletenessFieldModel({
    required this.field,
    required this.label,
    required this.status,
    this.issueCode,
    this.issueMessage,
    this.value,
    this.displayValue,
  });

  factory MemberCompletenessFieldModel.fromJson(Map<String, dynamic> json) {
    return MemberCompletenessFieldModel(
      field: json['field']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      issueCode: json['issue_code']?.toString(),
      issueMessage: json['issue_message']?.toString(),
      value: json['value'],
      displayValue: json['display_value']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'field': field,
      'label': label,
      'status': status,
      'issue_code': issueCode,
      'issue_message': issueMessage,
      'value': value,
      'display_value': displayValue,
    };
  }
}

class MemberCurrentProfileModel {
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

  const MemberCurrentProfileModel({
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

  factory MemberCurrentProfileModel.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['roles'];
    final parsedRoles = rawRoles is List
        ? rawRoles
              .map((e) => e is Map ? e['name']?.toString() : e?.toString())
              .whereType<String>()
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[];

    return MemberCurrentProfileModel(
      id: _parseNullableInt(json['id']),
      villageMembersId: _parseNullableInt(json['village_members_id']),
      username: _parseNullableString(json['username']),
      name: _parseNullableString(json['name']),
      email: _parseNullableString(json['email']),
      emailVerifiedAt: _parseNullableString(json['email_verified_at']),
      roles: parsedRoles,
      status: _parseNullableString(json['status']),
      nik: _parseNullableString(json['nik']),
      birthDate: _parseNullableString(json['birth_date']),
      gender: _parseNullableString(json['gender']),
      religion: _parseNullableString(json['religion']),
      phone: _parseNullableString(json['phone']),
      address: _parseNullableString(json['address']),
      position: _parseNullableString(json['position']),
      nipNrp: _parseNullableString(json['nip_nrp']),
      profilePic: _parseNullableString(json['profile_pic'] ?? json['photo_url']),
      ktpUrl: _parseNullableString(json['ktp_url'] ?? json['ktp_photo_url']),
      ktaUrl: _parseNullableString(json['kta_url']),
      assignmentLevel: _parseNullableString(json['assignment_level']),
      province: _parseRegionDisplay(json['province']),
      regency: _parseRegionDisplay(json['regency']),
      district: _parseRegionDisplay(json['district']),
      village: _parseRegionDisplay(json['village']),
      primaryVillage: _parseRegionDisplay(json['primary_village']),
      latitude: _parseNullableDouble(json['latitude']),
      longitude: _parseNullableDouble(json['longitude']),
      isCoordinateDummy: _parseBool(json['is_coordinate_dummy']) ?? false,
      isEmergency: _parseBool(json['is_emergency']) ?? false,
      points: _parseNullableInt(json['points']) ?? 0,
      aslinmasMemberId: _parseNullableString(json['aslinmas_member_id']),
      membershipNo: _parseNullableString(json['membership_no']),
      registeredAt: _parseNullableString(json['registered_at']),
      isActive: _parseBool(json['is_active']) ?? true,
      aslinmasSyncedAt: _parseNullableString(json['aslinmas_synced_at']),
      createdAt: _parseNullableString(json['created_at']),
      updatedAt: _parseNullableString(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'village_members_id': villageMembersId,
      'username': username,
      'name': name,
      'email': email,
      'email_verified_at': emailVerifiedAt,
      'roles': roles,
      'status': status,
      'nik': nik,
      'birth_date': birthDate,
      'gender': gender,
      'religion': religion,
      'phone': phone,
      'address': address,
      'position': position,
      'nip_nrp': nipNrp,
      'profile_pic': profilePic,
      'ktp_url': ktpUrl,
      'kta_url': ktaUrl,
      'assignment_level': assignmentLevel,
      'province': province,
      'regency': regency,
      'district': district,
      'village': village,
      'primary_village': primaryVillage,
      'latitude': latitude,
      'longitude': longitude,
      'is_coordinate_dummy': isCoordinateDummy,
      'is_emergency': isEmergency,
      'points': points,
      'aslinmas_member_id': aslinmasMemberId,
      'membership_no': membershipNo,
      'registered_at': registeredAt,
      'is_active': isActive,
      'aslinmas_synced_at': aslinmasSyncedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

class MemberDataCompletenessModel {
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
  final List<MemberCompletenessFieldModel> fields;
  final MemberCurrentProfileModel? currentProfile;

  const MemberDataCompletenessModel({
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

  factory MemberDataCompletenessModel.fromJson(Map<String, dynamic> json) {
    final rawFields = json['fields'];
    final parsedFields = rawFields is List
        ? rawFields
              .whereType<Map>()
              .map(
                (e) => MemberCompletenessFieldModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
        : const <MemberCompletenessFieldModel>[];

    final rawProfile = json['current_profile'];
    final parsedProfile = rawProfile is Map
        ? MemberCurrentProfileModel.fromJson(
            Map<String, dynamic>.from(rawProfile),
          )
        : null;

    return MemberDataCompletenessModel(
      isComplete: _parseBool(json['is_complete']) ?? false,
      needsDataUpdate: _parseBool(json['needs_data_update']) ?? false,
      isDataUpdated: _parseBool(json['is_data_updated']) ?? false,
      dataUpdatedAt: _parseNullableString(json['data_updated_at']),
      completionPercentage:
          _parseNullableInt(json['completion_percentage']) ?? 0,
      totalFields: _parseNullableInt(json['total_fields']) ?? 0,
      filledCount: _parseNullableInt(json['filled_count']) ?? 0,
      emptyCount: _parseNullableInt(json['empty_count']) ?? 0,
      needsUpdateCount: _parseNullableInt(json['needs_update_count']) ?? 0,
      incompleteCount: _parseNullableInt(json['incomplete_count']) ?? 0,
      emptyFields: _parseStringList(json['empty_fields']),
      needsUpdateFields: _parseStringList(json['needs_update_fields']),
      fields: parsedFields,
      currentProfile: parsedProfile,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_complete': isComplete,
      'needs_data_update': needsDataUpdate,
      'is_data_updated': isDataUpdated,
      'data_updated_at': dataUpdatedAt,
      'completion_percentage': completionPercentage,
      'total_fields': totalFields,
      'filled_count': filledCount,
      'empty_count': emptyCount,
      'needs_update_count': needsUpdateCount,
      'incomplete_count': incompleteCount,
      'empty_fields': emptyFields,
      'needs_update_fields': needsUpdateFields,
      'fields': fields.map((e) => e.toJson()).toList(),
      'current_profile': currentProfile?.toJson(),
    };
  }
}

class InitialQuizResponseModel {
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
  final MemberDataCompletenessModel? memberDataCompleteness;
  final List<InitialQuizQuestionModel> questions;
  final String? message;

  const InitialQuizResponseModel({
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

  factory InitialQuizResponseModel.fromJson(Map<String, dynamic> json) {
    final nestedData = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : null;
    final payload = nestedData ?? json;

    final rawQuestions = payload['questions'];
    List<InitialQuizQuestionModel> parsedQuestions = [];
    if (rawQuestions is List) {
      parsedQuestions = rawQuestions
          .whereType<Map>()
          .map(
            (e) =>
                InitialQuizQuestionModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    }

    final rawCompleteness = payload['member_data_completeness'];
    final parsedCompleteness = rawCompleteness is Map
        ? MemberDataCompletenessModel.fromJson(
            Map<String, dynamic>.from(rawCompleteness),
          )
        : null;

    return InitialQuizResponseModel(
      success:
          _parseBool(json['success']) ??
          _parseBool(payload['success']) ??
          false,
      hasSubmitted: _parseBool(payload['has_submitted']) ?? false,
      isInitialQuizCompleted:
          _parseBool(payload['is_initial_quiz_completed']) ?? false,
      isInitialQuizFilled:
          _parseBool(payload['is_initial_quiz_filled']) ?? false,
      submittedAt: _parseNullableString(payload['submitted_at']),
      isAslinmasMember: _parseBool(payload['is_aslinmas_member']) ?? false,
      isDataUpdated:
          _parseBool(payload['is_data_updated']) ??
          parsedCompleteness?.isDataUpdated,
      dataUpdatedAt:
          _parseNullableString(payload['data_updated_at']) ??
          parsedCompleteness?.dataUpdatedAt,
      needsDataUpdate:
          _parseBool(payload['needs_data_update']) ??
          parsedCompleteness?.needsDataUpdate,
      completionPercentage:
          _parseNullableInt(payload['completion_percentage']) ??
          parsedCompleteness?.completionPercentage,
      memberDataCompleteness: parsedCompleteness,
      questions: parsedQuestions,
      message:
          _parseNullableString(payload['message']) ??
          _parseNullableString(json['message']),
    );
  }

  InitialQuizResponseModel copyWith({
    bool? success,
    String? message,
  }) {
    return InitialQuizResponseModel(
      success: success ?? this.success,
      hasSubmitted: hasSubmitted,
      isInitialQuizCompleted: isInitialQuizCompleted,
      isInitialQuizFilled: isInitialQuizFilled,
      submittedAt: submittedAt,
      isAslinmasMember: isAslinmasMember,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      needsDataUpdate: needsDataUpdate,
      completionPercentage: completionPercentage,
      memberDataCompleteness: memberDataCompleteness,
      questions: questions,
      message: message ?? this.message,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'has_submitted': hasSubmitted,
      'is_initial_quiz_completed': isInitialQuizCompleted,
      'is_initial_quiz_filled': isInitialQuizFilled,
      'submitted_at': submittedAt,
      'is_aslinmas_member': isAslinmasMember,
      'is_data_updated': isDataUpdated,
      'data_updated_at': dataUpdatedAt,
      'needs_data_update': needsDataUpdate,
      'completion_percentage': completionPercentage,
      'member_data_completeness': memberDataCompleteness?.toJson(),
      'questions': questions.map((e) => e.toJson()).toList(),
      'message': message,
    };
  }
}

bool? _parseBool(dynamic raw) {
  if (raw is bool) return raw;
  if (raw is num) return raw != 0;
  if (raw is String) {
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return null;
}

int? _parseNullableInt(dynamic raw) {
  if (raw == null) return null;
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  return int.tryParse(raw.toString().trim());
}

double? _parseNullableDouble(dynamic raw) {
  if (raw == null) return null;
  if (raw is double) return raw;
  if (raw is num) return raw.toDouble();
  return double.tryParse(raw.toString().trim());
}

String? _parseNullableString(dynamic raw) {
  if (raw == null) return null;
  final text = raw.toString().trim();
  return text.isEmpty ? null : text;
}

String? _parseRegionDisplay(dynamic raw) {
  if (raw == null) return null;
  if (raw is Map) {
    return _parseNullableString(raw['name'] ?? raw['label'] ?? raw['id']);
  }
  return _parseNullableString(raw);
}

List<String> _parseStringList(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .map((e) => e?.toString().trim() ?? '')
      .where((e) => e.isNotEmpty)
      .toList();
}

class InitialQuizAnswerItemModel {
  final int questionNumber;
  final String value;
  final String? subValue;

  const InitialQuizAnswerItemModel({
    required this.questionNumber,
    required this.value,
    this.subValue,
  });

  factory InitialQuizAnswerItemModel.fromJson(Map<String, dynamic> json) {
    return InitialQuizAnswerItemModel(
      questionNumber: json['question_number'] is int
          ? json['question_number'] as int
          : int.tryParse(json['question_number']?.toString() ?? '') ?? 0,
      value: json['value']?.toString() ?? '',
      subValue: json['sub_value']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question_number': questionNumber,
      'value': value,
      if (subValue != null && subValue!.isNotEmpty) 'sub_value': subValue,
    };
  }
}

class InitialQuizSubmitRequestModel {
  final List<InitialQuizAnswerItemModel> answers;

  const InitialQuizSubmitRequestModel({this.answers = const []});

  factory InitialQuizSubmitRequestModel.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    List<InitialQuizAnswerItemModel> parsed = [];
    if (rawAnswers is List) {
      parsed = rawAnswers
          .whereType<Map>()
          .map(
            (e) => InitialQuizAnswerItemModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    }
    return InitialQuizSubmitRequestModel(answers: parsed);
  }

  Map<String, dynamic> toJson() {
    return {'answers': answers.map((e) => e.toJson()).toList()};
  }
}
