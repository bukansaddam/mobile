import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/utils/error_utils.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/auth/data/mappers/auth_mapper.dart';
import 'package:akar/features/auth/domain/entities/ktp_ocr_entity.dart';
import 'package:akar/features/auth/data/mappers/ktp_ocr_mapper.dart';
import 'package:akar/features/auth/domain/entities/otp_challenge_entity.dart';
import 'package:akar/features/auth/data/mappers/otp_challenge_mapper.dart';
import 'package:akar/features/auth/domain/repositories/auth_repository.dart';
import 'package:akar/features/survey/data/datasources/survey_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const Duration _sessionLifetime = Duration(hours: 12);

  final AuthRemoteDatasource remoteDatasource;
  final AuthLocalDatasource localDatasource;
  final SurveyLocalDatasource? surveyLocalDatasource;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.localDatasource,
    this.surveyLocalDatasource,
  });

  @override
  Future<Either<Failure, AuthEntity>> login({
    required String username,
    required String password,
    String? deviceId,
    bool isOfficer = false,
  }) async {
    try {
      final authModel = await remoteDatasource.login(
        username: username,
        password: password,
        deviceId: deviceId,
        isOfficer: isOfficer,
      );

      // Akun multi-role: kunci role sesi aktif mengikuti endpoint login yang dipilih.
      final scopedAuth = authModel.copyWith(
        user: authModel.resolveUserWithRootFlags().copyWith(
          role: isOfficer ? 'officer' : 'member',
        ),
      );

      await _saveSession(scopedAuth);

      final isQuizCompleted =
          (scopedAuth.isInitialQuizCompleted == true) ||
          (scopedAuth.user.isInitialQuizCompleted == true) ||
          (scopedAuth.isInitialQuizFilled == true) ||
          (scopedAuth.user.isInitialQuizFilled == true);
      if (surveyLocalDatasource != null) {
        await surveyLocalDatasource!.setInitialSurveyCompleted(
          scopedAuth.user.id,
          isQuizCompleted,
        );
      }

      return Right(scopedAuth.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> register({
    required String name,
    required String phoneNumber,
    required String nik,
    String birthPlace = '',
    String birthDate = '',
    String address = '',
    required double longitude,
    required double latitude,
    required String username,
    required String email,
    required String password,
    required String passwordConfirmation,
    String otpChallengeToken = '',
    String otpCode = '',
    File? ktpPhoto,
    String? deviceId,
  }) async {
    try {
      final authModel = await remoteDatasource.register(
        name: name,
        phoneNumber: phoneNumber,
        nik: nik,
        birthPlace: birthPlace,
        birthDate: birthDate,
        address: address,
        longitude: longitude,
        latitude: latitude,
        username: username,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
        otpChallengeToken: otpChallengeToken,
        otpCode: otpCode,
        ktpPhoto: ktpPhoto,
        deviceId: deviceId,
      );

      if (authModel.accessToken.isNotEmpty) {
        await _saveSession(authModel);
      }

      return Right(authModel.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, OtpChallengeEntity>> sendRegisterOtp({
    required String phoneNumber,
  }) async {
    try {
      final model = await remoteDatasource.sendRegisterOtp(
        phoneNumber: phoneNumber,
      );
      return Right(model.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, KtpOcrEntity>> scanKtp(File file) async {
    try {
      final model = await remoteDatasource.scanKtp(file);
      return Right(model.toDomain());
    } on FileSecurityException catch (e) {
      return Left(ValidationFailure(e.message));
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getSavedUser() async {
    try {
      final userModel = await localDatasource.getUser();
      if (userModel != null && surveyLocalDatasource != null) {
        final isQuizCompleted =
            (userModel.isInitialQuizCompleted == true) ||
            (userModel.isInitialQuizFilled == true);
        await surveyLocalDatasource!.setInitialSurveyCompleted(
          userModel.id,
          isQuizCompleted,
        );
      }
      return Right(userModel?.toDomain());
    } catch (e) {
      return const Left(CacheFailure("Failed to retrieve cached user data"));
    }
  }

  @override
  Future<Either<Failure, String?>> getSavedToken() async {
    try {
      final token = await localDatasource.getToken();
      return Right(token);
    } catch (e) {
      return const Left(CacheFailure("Failed to retrieve cached token"));
    }
  }

  @override
  Future<Either<Failure, AuthEntity>> refreshToken() async {
    try {
      final refreshToken = await localDatasource.getRefreshToken();
      final lastActivity = await localDatasource.getLastActivityAt();
      final expired =
          lastActivity == null ||
          DateTime.now().difference(lastActivity) >= _sessionLifetime;

      // Server memperpanjang sesi tiap request, jadi refresh hanya saat idle 12 jam.
      if (!expired || refreshToken == null || refreshToken.isEmpty) {
        final user = await localDatasource.getUser();
        final token = await localDatasource.getToken();
        if (user == null || token == null) {
          return const Left(CacheFailure('Sesi tersimpan tidak lengkap'));
        }
        final domainUser = user.toDomain();
        return Right(
          AuthEntity(
            user: domainUser,
            accessToken: token,
            isInitialQuizCompleted: domainUser.isInitialQuizCompleted,
            isInitialQuizFilled: domainUser.isInitialQuizFilled,
            needsDataUpdate: domainUser.needsDataUpdate,
            isDataUpdated: domainUser.isDataUpdated,
            dataUpdatedAt: domainUser.dataUpdatedAt,
            completionPercentage: domainUser.completionPercentage,
          ),
        );
      }

      final cachedUser = await localDatasource.getUser();
      final authModel = await remoteDatasource
          .refreshToken(refreshToken)
          // Batasi agar splash tidak menunggu melewati batas waktunya.
          .timeout(const Duration(seconds: 8));
      final incomingUser = authModel.resolveUserWithRootFlags();
      final mergedUser = cachedUser != null
          ? incomingUser.mergePreservedSessionFields(cachedUser)
          : incomingUser;
      final scopedAuth = authModel.copyWith(user: mergedUser);
      await _saveSession(scopedAuth);
      return Right(scopedAuth.toDomain());
    } catch (e) {
      return Left(ErrorUtils.toFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await localDatasource.clearSession();
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure("Failed to clear local session"));
    }
  }

  Future<void> _saveSession(AuthModel authModel) async {
    await localDatasource.saveToken(authModel.accessToken);
    final refreshToken = authModel.refreshToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await localDatasource.saveRefreshToken(refreshToken);
    }
    await localDatasource.saveUser(authModel.user);
  }
}
