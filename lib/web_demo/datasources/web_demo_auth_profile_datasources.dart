import 'dart:io';

import 'package:akar/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/auth/data/models/ktp_ocr_model.dart';
import 'package:akar/features/auth/data/models/otp_challenge_model.dart';
import 'package:akar/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:akar/features/profile/domain/entities/update_profile_params.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';

/// In-memory demo implementation of [AuthRemoteDatasource] backed by
/// [WebDemoSessionStore].
class WebDemoAuthRemoteDatasource implements AuthRemoteDatasource {
  WebDemoAuthRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  WebDemoRole _resolveRole({required String username, required bool isOfficer}) {
    if (isOfficer) return WebDemoRole.linmas;
    final normalized = username.trim().toLowerCase();
    if (normalized.contains('linmas') || normalized.contains('officer')) {
      return WebDemoRole.linmas;
    }
    return WebDemoRole.masyarakat;
  }

  AuthModel _buildAuthModel(WebDemoRole role, {String? message}) {
    final user = _store.userForRole(role);
    return AuthModel(
      message: message ?? 'Berhasil masuk ke sesi demo',
      accessToken: 'demo-access-token-${role.name}',
      refreshToken: 'demo-refresh-token-${role.name}',
      tokenType: 'Bearer',
      isInitialQuizCompleted: user.isInitialQuizCompleted ?? true,
      isInitialQuizFilled: user.isInitialQuizFilled ?? true,
      needsDataUpdate: user.needsDataUpdate ?? false,
      isDataUpdated: user.isDataUpdated ?? true,
      dataUpdatedAt: user.dataUpdatedAt,
      completionPercentage: user.completionPercentage ?? 100,
      user: user,
    );
  }

  @override
  Future<AuthModel> login({
    required String username,
    required String password,
    String? deviceId,
    bool isOfficer = false,
  }) async {
    await _delay();
    final role = _resolveRole(username: username, isOfficer: isOfficer);
    _store.switchRole(role);
    AppLogger.i('[WEB_DEMO_AUTH] Demo login as ${role.name}');
    return _buildAuthModel(role);
  }

  @override
  Future<AuthModel> refreshToken(String refreshToken) async {
    await _delay();
    final role = _store.activeRole;
    return _buildAuthModel(role, message: 'Token sesi demo diperbarui');
  }

  @override
  Future<AuthModel> register({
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
    await _delay();
    const role = WebDemoRole.masyarakat;
    _store.switchRole(role);

    final current = _store.userForRole(role);
    final updated = current.copyWith(
      name: name.trim().isNotEmpty ? name.trim() : current.name,
      phoneNumber: phoneNumber.trim().isNotEmpty
          ? phoneNumber.trim()
          : current.phoneNumber,
      nik: nik.trim().isNotEmpty ? nik.trim() : current.nik,
      birthPlace: birthPlace.trim().isNotEmpty
          ? birthPlace.trim()
          : current.birthPlace,
      birthDate: birthDate.trim().isNotEmpty
          ? birthDate.trim()
          : current.birthDate,
      address: address.trim().isNotEmpty ? address.trim() : current.address,
      longitude: longitude,
      latitude: latitude,
      username: username.trim().isNotEmpty ? username.trim() : current.username,
      email: email.trim().isNotEmpty ? email.trim() : current.email,
      ktpPhoto: ktpPhoto != null
          ? ktpPhoto.path
          : WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.ektp),
      updatedAt: DateTime.now(),
    );
    _store.updateUserForRole(role, updated);
    AppLogger.i('[WEB_DEMO_AUTH] Demo register completed');
    return _buildAuthModel(role, message: 'Registrasi demo berhasil');
  }

  @override
  Future<OtpChallengeModel> sendRegisterOtp({
    required String phoneNumber,
  }) async {
    await _delay();
    return const OtpChallengeModel(
      challengeToken: 'demo-otp-challenge-token',
      expiresIn: 300,
      resendAfter: 60,
    );
  }

  @override
  Future<KtpOcrModel> scanKtp(File file) async {
    await _delay();
    AppLogger.d('[WEB_DEMO_AUTH] Demo e-KTP OCR scan invoked');
    return const KtpOcrModel(
      nik: '3201000000000001',
      name: 'CONTOH DEMO',
      birthPlace: 'KOTA CONTOH',
      birthDate: '01-01-1990',
      gender: 'PEREMPUAN',
      religion: 'ISLAM',
      address: 'JL. MELATI NO. 14 RT 001/RW 002',
    );
  }
}

/// In-memory demo implementation of [ProfileRemoteDatasource] backed by
/// [WebDemoSessionStore].
class WebDemoProfileRemoteDatasource implements ProfileRemoteDatasource {
  WebDemoProfileRemoteDatasource({
    WebDemoSessionStore? store,
    this.simulatedDelay = const Duration(milliseconds: 120),
  }) : _store = store ?? WebDemoSessionStore.instance;

  final WebDemoSessionStore _store;
  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<UserModel> getProfile() async {
    await _delay();
    return _store.activeUser;
  }

  @override
  Future<UserModel> updateProfile(UpdateProfileParams params) async {
    await _delay();
    final current = _store.activeUser;

    String? pickNonEmpty(String? incoming, String? fallback) {
      if (incoming == null) return fallback;
      final trimmed = incoming.trim();
      return trimmed.isEmpty ? fallback : trimmed;
    }

    final updated = current.copyWith(
      name: pickNonEmpty(params.name, current.name),
      username: pickNonEmpty(params.username, current.username),
      email: pickNonEmpty(params.email, current.email),
      phoneNumber: pickNonEmpty(params.phone, current.phoneNumber),
      nik: pickNonEmpty(params.nik, current.nik),
      birthDate: pickNonEmpty(params.birthDate, current.birthDate),
      address: pickNonEmpty(params.address, current.address),
      profilePic: params.profilePic != null
          ? params.profilePic!.path
          : current.profilePic,
      updatedAt: DateTime.now(),
    );

    _store.updateActiveUser(updated);
    AppLogger.i('[WEB_DEMO_PROFILE] Updated active demo profile');
    return updated;
  }
}
