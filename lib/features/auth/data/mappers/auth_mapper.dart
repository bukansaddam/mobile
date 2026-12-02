import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';

export 'package:akar/features/auth/domain/entities/auth_entity.dart';

extension AuthModelMapper on AuthModel {
  AuthEntity toDomain() {
    final quizCompleted = isInitialQuizCompleted ?? user.isInitialQuizCompleted;
    final quizFilled = isInitialQuizFilled ?? user.isInitialQuizFilled;
    final hasRootDataUpdate = needsDataUpdate != null || isDataUpdated != null;
    final hasUserDataUpdate =
        user.needsDataUpdate != null || user.isDataUpdated != null;
    final resolvedNeedsDataUpdate = hasRootDataUpdate
        ? needsDataUpdate
        : user.needsDataUpdate;
    final resolvedIsDataUpdated = hasRootDataUpdate
        ? isDataUpdated
        : user.isDataUpdated;
    final resolvedDataUpdatedAt = dataUpdatedAt ?? user.dataUpdatedAt;
    final resolvedCompletionPercentage =
        completionPercentage ?? user.completionPercentage;

    return AuthEntity(
      message: message,
      accessToken: accessToken,
      tokenType: tokenType,
      isInitialQuizCompleted: quizCompleted,
      isInitialQuizFilled: quizFilled,
      needsDataUpdate: resolvedNeedsDataUpdate,
      isDataUpdated: resolvedIsDataUpdated,
      dataUpdatedAt: resolvedDataUpdatedAt,
      completionPercentage: resolvedCompletionPercentage,
      user: user.toDomain().copyWith(
        isInitialQuizCompleted: user.isInitialQuizCompleted ?? quizCompleted,
        isInitialQuizFilled: user.isInitialQuizFilled ?? quizFilled,
        needsDataUpdate: hasUserDataUpdate
            ? user.needsDataUpdate
            : resolvedNeedsDataUpdate,
        isDataUpdated: hasUserDataUpdate
            ? user.isDataUpdated
            : resolvedIsDataUpdated,
        dataUpdatedAt: user.dataUpdatedAt ?? resolvedDataUpdatedAt,
        completionPercentage:
            user.completionPercentage ?? resolvedCompletionPercentage,
      ),
    );
  }
}

extension UserModelMapper on UserModel {
  UserEntity toDomain() {
    return UserEntity(
      id: id,
      name: name,
      email: email,
      username: username,
      phoneNumber: phoneNumber,
      nik: nik,
      role: role,
      latitude: latitude,
      longitude: longitude,
      emailVerifiedAt: emailVerifiedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      villageMembersId: villageMembersId,
      isInitialQuizCompleted: isInitialQuizCompleted,
      isInitialQuizFilled: isInitialQuizFilled,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      completionPercentage: completionPercentage,
      birthPlace: birthPlace,
      birthDate: birthDate,
      address: address,
      profilePic: profilePic,
      ktpPhoto: ktpPhoto,
      points: points,
    );
  }
}

extension UserEntityMapper on UserEntity {
  UserModel toModel() {
    return UserModel(
      id: id,
      name: name,
      email: email,
      username: username,
      phoneNumber: phoneNumber,
      nik: nik,
      role: role,
      latitude: latitude,
      longitude: longitude,
      emailVerifiedAt: emailVerifiedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
      villageMembersId: villageMembersId,
      isInitialQuizCompleted: isInitialQuizCompleted,
      isInitialQuizFilled: isInitialQuizFilled,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      completionPercentage: completionPercentage,
      birthPlace: birthPlace,
      birthDate: birthDate,
      address: address,
      profilePic: profilePic,
      ktpPhoto: ktpPhoto,
      points: points,
    );
  }
}

extension AuthEntityMapper on AuthEntity {
  AuthModel toModel() {
    return AuthModel(
      message: message,
      accessToken: accessToken,
      tokenType: tokenType,
      isInitialQuizCompleted: isInitialQuizCompleted,
      isInitialQuizFilled: isInitialQuizFilled,
      needsDataUpdate: needsDataUpdate,
      isDataUpdated: isDataUpdated,
      dataUpdatedAt: dataUpdatedAt,
      completionPercentage: completionPercentage,
      user: user.toModel(),
    );
  }
}
