import 'package:akar/features/survey/data/models/initial_quiz_model.dart';
import 'package:akar/features/survey/domain/entities/initial_quiz_entity.dart';

extension InitialQuizOptionModelMapper on InitialQuizOptionModel {
  InitialQuizOptionEntity toDomain() {
    return InitialQuizOptionEntity(
      id: id,
      key: key,
      value: value,
      label: label,
      position: position,
      triggersSubInput: triggersSubInput,
    );
  }
}

extension InitialQuizQuestionModelMapper on InitialQuizQuestionModel {
  InitialQuizQuestionEntity toDomain() {
    return InitialQuizQuestionEntity(
      id: id,
      questionNumber: questionNumber,
      questionCode: questionCode,
      text: text,
      type: type,
      hasSubInput: hasSubInput,
      subInputLabel: subInputLabel,
      subInputType: subInputType,
      subInputTriggerValue: subInputTriggerValue,
      isRequired: isRequired,
      options: options.map((e) => e.toDomain()).toList(),
    );
  }
}

extension MemberCompletenessFieldModelMapper on MemberCompletenessFieldModel {
  MemberCompletenessFieldEntity toDomain() {
    return MemberCompletenessFieldEntity(
      field: field,
      label: label,
      status: status,
      issueCode: issueCode,
      issueMessage: issueMessage,
      value: value,
      displayValue: displayValue,
    );
  }
}

extension MemberCurrentProfileModelMapper on MemberCurrentProfileModel {
  MemberCurrentProfileEntity toDomain() {
    return MemberCurrentProfileEntity(
      id: id,
      villageMembersId: villageMembersId,
      username: username,
      name: name,
      email: email,
      emailVerifiedAt: emailVerifiedAt,
      roles: roles,
      status: status,
      nik: nik,
      birthDate: birthDate,
      gender: gender,
      religion: religion,
      phone: phone,
      address: address,
      position: position,
      nipNrp: nipNrp,
      profilePic: profilePic,
      ktpUrl: ktpUrl,
      ktaUrl: ktaUrl,
      assignmentLevel: assignmentLevel,
      province: province,
      regency: regency,
      district: district,
      village: village,
      primaryVillage: primaryVillage,
      latitude: latitude,
      longitude: longitude,
      isCoordinateDummy: isCoordinateDummy,
      isEmergency: isEmergency,
      points: points,
      aslinmasMemberId: aslinmasMemberId,
      membershipNo: membershipNo,
      registeredAt: registeredAt,
      isActive: isActive,
      aslinmasSyncedAt: aslinmasSyncedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

extension MemberDataCompletenessModelMapper on MemberDataCompletenessModel {
  MemberDataCompletenessEntity toDomain() {
    return MemberDataCompletenessEntity(
      isComplete: isComplete,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      completionPercentage: completionPercentage,
      totalFields: totalFields,
      filledCount: filledCount,
      emptyCount: emptyCount,
      needsUpdateCount: needsUpdateCount,
      incompleteCount: incompleteCount,
      emptyFields: emptyFields,
      needsUpdateFields: needsUpdateFields,
      fields: fields.map((e) => e.toDomain()).toList(),
      currentProfile: currentProfile?.toDomain(),
    );
  }
}

extension InitialQuizResponseModelMapper on InitialQuizResponseModel {
  InitialQuizResponseEntity toDomain() {
    return InitialQuizResponseEntity(
      success: success,
      hasSubmitted: hasSubmitted,
      isInitialQuizCompleted: isInitialQuizCompleted,
      isInitialQuizFilled: isInitialQuizFilled,
      submittedAt: submittedAt,
      isAslinmasMember: isAslinmasMember,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      needsDataUpdate: needsDataUpdate,
      completionPercentage: completionPercentage,
      memberDataCompleteness: memberDataCompleteness?.toDomain(),
      questions: questions.map((e) => e.toDomain()).toList(),
      message: message,
    );
  }
}
