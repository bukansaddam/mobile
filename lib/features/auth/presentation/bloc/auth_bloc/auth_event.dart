part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthStatusEvent extends AuthEvent {
  const CheckAuthStatusEvent();
}

class LoginEvent extends AuthEvent {
  final String username;
  final String password;
  final String? deviceId;

  /// Role chosen on the welcome page. When set, the account must match it.
  final bool? expectOfficer;

  const LoginEvent({
    required this.username,
    required this.password,
    this.deviceId,
    this.expectOfficer,
  });

  @override
  List<Object?> get props => [username, password, deviceId, expectOfficer];
}

class RegisterEvent extends AuthEvent {
  final String name;
  final String phoneNumber;
  final String nik;
  final String birthPlace;
  final String birthDate;
  final String address;
  final double longitude;
  final double latitude;
  final String username;
  final String email;
  final String password;
  final String passwordConfirmation;
  final String otpChallengeToken;
  final String otpCode;
  final File? ktpPhoto;
  final String? deviceId;

  const RegisterEvent({
    required this.name,
    required this.phoneNumber,
    required this.nik,
    this.birthPlace = '',
    this.birthDate = '',
    this.address = '',
    required this.longitude,
    required this.latitude,
    required this.username,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    this.otpChallengeToken = '',
    this.otpCode = '',
    this.ktpPhoto,
    this.deviceId,
  });

  @override
  List<Object?> get props => [
    name,
    phoneNumber,
    nik,
    birthPlace,
    birthDate,
    address,
    longitude,
    latitude,
    username,
    email,
    password,
    passwordConfirmation,
    otpChallengeToken,
    otpCode,
    ktpPhoto,
    deviceId,
  ];
}

class LogoutEvent extends AuthEvent {
  final bool clearOfflineQueue;

  const LogoutEvent({this.clearOfflineQueue = true});

  @override
  List<Object?> get props => [clearOfflineQueue];
}

class UpdateAuthUserEvent extends AuthEvent {
  final UserEntity user;

  const UpdateAuthUserEvent(this.user);

  @override
  List<Object?> get props => [user];
}

class UpgradeSessionRoleEvent extends AuthEvent {
  final AuthEntity authEntity;

  const UpgradeSessionRoleEvent(this.authEntity);

  @override
  List<Object?> get props => [authEntity];
}
