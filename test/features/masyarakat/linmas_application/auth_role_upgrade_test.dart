import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/domain/usecases/get_saved_token_usecase.dart';
import 'package:akar/features/auth/domain/usecases/get_saved_user_usecase.dart';
import 'package:akar/features/auth/domain/usecases/login_usecase.dart';
import 'package:akar/features/auth/domain/usecases/logout_usecase.dart';
import 'package:akar/features/auth/domain/usecases/refresh_token_usecase.dart';
import 'package:akar/features/auth/domain/usecases/register_usecase.dart';
import 'package:akar/features/auth/domain/repositories/auth_repository.dart';
import 'package:akar/features/auth/domain/entities/ktp_ocr_entity.dart';
import 'package:akar/features/auth/domain/entities/otp_challenge_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:io';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<Failure, String?>> getSavedToken() async => const Right(null);

  @override
  Future<Either<Failure, UserEntity?>> getSavedUser() async =>
      const Right(null);

  @override
  Future<Either<Failure, AuthEntity>> login({
    required String username,
    required String password,
    String? deviceId,
    bool isOfficer = false,
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, void>> logout() async => const Right(null);

  @override
  Future<Either<Failure, AuthEntity>> refreshToken() =>
      throw UnimplementedError();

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
  }) => throw UnimplementedError();

  @override
  Future<Either<Failure, KtpOcrEntity>> scanKtp(File file) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, OtpChallengeEntity>> sendRegisterOtp({
    required String phoneNumber,
  }) => throw UnimplementedError();
}

void main() {
  group('UserModel role parsing & AuthBloc UpgradeSessionRoleEvent', () {
    test('UserModel.fromJson prioritizes village_members_id over public_member when role is omitted', () {
      final model = UserModel.fromJson({
        'id': 105,
        'name': 'Budi Santoso',
        'public_member': {'id': 12, 'nik': '3204051234560001'},
        'village_members_id': 88,
      });

      expect(model.role, 'officer');
    });

    test('UpgradeSessionRoleEvent emits AuthAuthenticated with officer user and updates Authorization header', () async {
      final repo = _FakeAuthRepository();
      final bloc = AuthBloc(
        loginUsecase: LoginUsecase(repo),
        registerUsecase: RegisterUsecase(repo),
        getSavedUserUsecase: GetSavedUserUsecase(repo),
        getSavedTokenUsecase: GetSavedTokenUsecase(repo),
        logoutUsecase: LogoutUsecase(repo),
        refreshTokenUsecase: RefreshTokenUsecase(repo),
      );
      addTearDown(bloc.close);

      const officerUser = UserEntity(
        id: 105,
        name: 'Budi Santoso',
        role: 'officer',
        villageMembersId: 88,
      );
      const upgradedAuth = AuthEntity(
        accessToken: 'officer-jwt-token',
        user: officerUser,
        message: 'Selamat! Akun Anda kini aktif sebagai Linmas.',
      );

      bloc.add(const UpgradeSessionRoleEvent(upgradedAuth));

      await expectLater(
        bloc.stream,
        emits(
          isA<AuthAuthenticated>()
              .having((s) => s.user.isOfficer, 'isOfficer', isTrue)
              .having((s) => s.token, 'token', 'officer-jwt-token'),
        ),
      );
      expect(
        DioClient.instance.options.headers['Authorization'],
        'Bearer officer-jwt-token',
      );
    });
  });
}
