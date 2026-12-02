import 'dart:convert';
import 'dart:typed_data';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/network/token_refresh_interceptor.dart';
import 'package:akar/core/security/secure_token_storage.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:akar/features/auth/data/mappers/auth_mapper.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:akar/features/auth/domain/usecases/get_saved_token_usecase.dart';
import 'package:akar/features/auth/domain/usecases/get_saved_user_usecase.dart';
import 'package:akar/features/auth/domain/usecases/login_usecase.dart';
import 'package:akar/features/auth/domain/usecases/logout_usecase.dart';
import 'package:akar/features/auth/domain/usecases/refresh_token_usecase.dart';
import 'package:akar/features/auth/domain/usecases/register_usecase.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_application_remote_datasource.dart';
import 'package:akar/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:akar/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:akar/features/profile/domain/entities/update_profile_params.dart';
import 'package:akar/features/survey/data/datasources/survey_local_datasource.dart';
import 'package:akar/features/survey/domain/entities/survey_entity.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.onRequest);

  final ResponseBody Function(RequestOptions options) onRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return onRequest(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Object body, [int statusCode = 200]) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _MemorySurveyLocalDatasource implements SurveyLocalDatasource {
  final Map<int, bool> _status = {};

  @override
  bool isInitialSurveyCompletedSync(int userId) => _status[userId] ?? false;

  @override
  Future<void> setInitialSurveyCompleted(int userId, bool isCompleted) async {
    _status[userId] = isCompleted;
  }

  @override
  Future<void> clearAllSurveys() async => _status.clear();

  @override
  Future<MonthlySurveyFormEntity> getActiveMonthlySurveyForm(String periodKey) {
    throw UnimplementedError();
  }

  @override
  Future<List<SurveyEntity>> getAllSurveyHistory() async => [];

  @override
  Future<InitialSurveyEntity?> getInitialSurvey(int userId) async => null;

  @override
  Future<DynamicMonthlySurveyEntity?> getLatestDynamicSurveyForPeriod(
    String periodKey,
  ) async => null;

  @override
  Future<SurveyEntity?> getLatestSurveyForPeriod(String periodKey) async =>
      null;

  @override
  Future<bool> isSurveyDismissedForPeriod(String periodKey) async => false;

  @override
  Future<bool> isSurveySubmittedForPeriod(String periodKey) async => false;

  @override
  Future<void> saveDynamicMonthlySurvey(
    DynamicMonthlySurveyEntity survey,
  ) async {}

  @override
  Future<void> saveInitialSurvey(int userId, InitialSurveyEntity survey) async {
    _status[userId] = true;
  }

  @override
  Future<void> saveSurvey(SurveyEntity survey) async {}

  @override
  Future<void> setSurveyDismissedForPeriod(String periodKey) async {}
}

class _FakeProfileRemoteDatasource implements ProfileRemoteDatasource {
  late UserModel nextUser;

  @override
  Future<UserModel> getProfile() async => nextUser;

  @override
  Future<UserModel> updateProfile(UpdateProfileParams params) async => nextUser;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  tearDown(() {
    if (sl.isRegistered<AuthLocalDatasource>()) {
      sl.unregister<AuthLocalDatasource>();
    }
  });

  group('AuthModel.fromPayload & requiresDataUpdate', () {
    test('parses real login-officer payload flags and metadata', () {
      final payload = <String, dynamic>{
        'access_token': '476|officer-token',
        'refresh_token': 'refresh-476',
        'token_type': 'Bearer',
        'is_initial_quiz_completed': true,
        'is_initial_quiz_filled': true,
        'needs_data_update': true,
        'is_data_updated': false,
        'data_updated_at': null,
        'completion_percentage': 42,
        'user': <String, dynamic>{
          'id': 250420,
          'name': 'Agus Sunandar',
          'email': 'agus@example.test',
          'username': 'agusunandar',
          'phone': '081234567890',
          'nik': '3204051234560001',
          'role': 'officer',
          'village_members_id': 5714542,
          'birth_place': 'Bandung',
          'birth_date': '1990-08-17',
          'address': 'Jl. Raya Cicalengka No. 12',
          'ktp_photo_url': 'https://akaraslinmas.id/api/files/ktp/5714542.webp',
          'village_member': <String, dynamic>{
            'id': 5714542,
            'ktp_url': 'https://akaraslinmas.id/api/files/ktp/5714542.webp',
            'photo_url': 'https://akaraslinmas.id/api/files/profile/5714542.webp',
          },
        },
      };

      final model = AuthModel.fromPayload(payload);
      expect(model.needsDataUpdate, isTrue);
      expect(model.isDataUpdated, isFalse);
      expect(model.completionPercentage, 42);
      expect(model.dataUpdatedAt, isNull);
      expect(model.user.needsDataUpdate, isTrue);
      expect(model.user.isDataUpdated, isFalse);
      expect(model.user.completionPercentage, 42);
      expect(model.user.birthPlace, 'Bandung');
      expect(
        model.user.ktpPhoto,
        'https://akaraslinmas.id/api/files/ktp/5714542.webp',
      );
      expect(
        model.user.profilePic,
        'https://akaraslinmas.id/api/files/profile/5714542.webp',
      );

      final entity = model.toDomain();
      expect(entity.requiresDataUpdate, isTrue);
      expect(entity.user.requiresDataUpdate, isTrue);
      expect(entity.completionPercentage, 42);
      expect(entity.user.birthPlace, 'Bandung');
      expect(
        entity.user.displayKtpPhoto,
        'https://akaraslinmas.id/api/files/ktp/5714542.webp',
      );

      final roundTripModel = entity.toModel();
      expect(roundTripModel.needsDataUpdate, isTrue);
      expect(roundTripModel.isDataUpdated, isFalse);
      expect(roundTripModel.completionPercentage, 42);
      expect(roundTripModel.user.birthPlace, 'Bandung');
      expect(
        roundTripModel.user.ktpPhoto,
        'https://akaraslinmas.id/api/files/ktp/5714542.webp',
      );
    });

    test(
      'returns requiresDataUpdate == false when both flags are null (legacy / member response)',
      () {
        final model = AuthModel.fromPayload({
          'access_token': 'member-token',
          'user': {
            'id': 11,
            'name': 'Warga',
            'role': 'member',
          },
        });

        final entity = model.toDomain();
        expect(entity.needsDataUpdate, isNull);
        expect(entity.isDataUpdated, isNull);
        expect(entity.requiresDataUpdate, isFalse);
        expect(entity.user.requiresDataUpdate, isFalse);
      },
    );

    test('copies root-level quiz and data-update flags into user map when missing', () {
      final model = AuthModel.fromPayload({
        'access_token': 'tok',
        'is_initial_quiz_completed': true,
        'is_initial_quiz_filled': false,
        'needs_data_update': null,
        'is_data_updated': false,
        'data_updated_at': '2026-12-01T10:00:00Z',
        'completion_percentage': 75,
        'user': {'id': 5, 'name': 'Petugas'},
      });

      expect(model.user.isInitialQuizCompleted, isTrue);
      expect(model.user.isInitialQuizFilled, isFalse);
      expect(model.user.needsDataUpdate, isNull);
      expect(model.user.isDataUpdated, isFalse);
      expect(model.user.dataUpdatedAt, '2026-12-01T10:00:00Z');
      expect(model.user.completionPercentage, 75);
      expect(model.toDomain().requiresDataUpdate, isTrue);
    });
  });

  group('UserModel & UserEntity mergePreservedSessionFields', () {
    test('atomic pair re-trigger: incoming (null, false) overrides cached (false, true)', () {
      const cached = UserModel(
        id: 1,
        needsDataUpdate: false,
        isDataUpdated: true,
        dataUpdatedAt: '2026-11-01T00:00:00Z',
      );
      const incoming = UserModel(
        id: 1,
        needsDataUpdate: null,
        isDataUpdated: false,
      );

      final merged = incoming.mergePreservedSessionFields(cached);
      expect(merged.needsDataUpdate, isNull);
      expect(merged.isDataUpdated, isFalse);
      expect(merged.dataUpdatedAt, isNull);
      expect(merged.toDomain().requiresDataUpdate, isTrue);

      final mergedEntity = incoming.toDomain().mergePreservedSessionFields(
        cached.toDomain(),
      );
      expect(mergedEntity.needsDataUpdate, isNull);
      expect(mergedEntity.isDataUpdated, isFalse);
      expect(mergedEntity.requiresDataUpdate, isTrue);
    });

    test('anti-wipe on GET /api/me: incoming (null, null) inherits cached flags and metadata', () {
      const cached = UserModel(
        id: 1,
        role: 'officer',
        needsDataUpdate: true,
        isDataUpdated: false,
        isInitialQuizCompleted: true,
        isInitialQuizFilled: true,
        ktpPhoto: 'ktp/1.jpg',
        birthPlace: 'Bandung',
        completionPercentage: 42,
      );
      const incoming = UserModel(
        id: 1,
        name: 'Siti',
        needsDataUpdate: null,
        isDataUpdated: null,
      );

      final merged = incoming.mergePreservedSessionFields(cached);
      expect(merged.name, 'Siti');
      expect(merged.needsDataUpdate, isTrue);
      expect(merged.isDataUpdated, isFalse);
      expect(merged.isInitialQuizCompleted, isTrue);
      expect(merged.isInitialQuizFilled, isTrue);
      expect(merged.role, 'officer');
      expect(merged.ktpPhoto, 'ktp/1.jpg');
      expect(merged.birthPlace, 'Bandung');
      expect(merged.completionPercentage, 42);
    });
  });

  group('UserModel photo extraction & UserEntity.displayKtpPhoto', () {
    test('reads ktp_photo_url, ktp_url, ktp_photo, village_member.ktp_url, and village_member.photo_url', () {
      final fromKtpPhotoUrl = UserModel.fromJson({
        'id': 1,
        'ktp_photo_url': 'https://cdn.example/ktp-1.webp',
        'ktp_url': 'https://cdn.example/ktp-2.webp',
        'village_member': {
          'ktp_url': 'https://cdn.example/ktp-3.webp',
          'photo_url': 'https://cdn.example/avatar-3.webp',
        },
      });
      expect(fromKtpPhotoUrl.ktpPhoto, 'https://cdn.example/ktp-1.webp');
      expect(fromKtpPhotoUrl.profilePic, 'https://cdn.example/avatar-3.webp');

      final fromKtpUrl = UserModel.fromJson({
        'id': 2,
        'ktp_url': 'ktp/2.jpg',
      });
      expect(fromKtpUrl.ktpPhoto, 'ktp/2.jpg');
      expect(
        fromKtpUrl.toDomain().displayKtpPhoto,
        '${ApiConstants.baseUrl}/storage/ktp/2.jpg',
      );

      final fromVillageMember = UserModel.fromJson({
        'id': 3,
        'village_member': {
          'ktp_url': '/storage/ktp/3.jpg',
          'photo_url': 'profile/3.jpg',
        },
      });
      expect(fromVillageMember.ktpPhoto, '/storage/ktp/3.jpg');
      expect(fromVillageMember.profilePic, 'profile/3.jpg');
      expect(
        fromVillageMember.toDomain().displayKtpPhoto,
        '${ApiConstants.baseUrl}/storage/ktp/3.jpg',
      );
      expect(
        fromVillageMember.toDomain().displayProfilePic,
        '${ApiConstants.baseUrl}/storage/profile/3.jpg',
      );

      const emptyUser = UserEntity(id: 4, ktpPhoto: '  ');
      expect(emptyUser.displayKtpPhoto, isNull);
    });
  });

  group('AuthBloc, Repositories, Datasources & Interceptor Integration', () {
    test('AuthBloc._onUpdateAuthUser preserves needsDataUpdate & isInitialQuizCompleted when incoming fields are null', () async {
      final prefs = await SharedPreferences.getInstance();
      final local = AuthLocalDatasourceImpl(
        sharedPreferences: prefs,
        tokenStorage: const SecureTokenStorage(),
      );
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _StubAdapter(
          (_) => _jsonResponse({
            'success': true,
            'message': 'Login berhasil',
            'data': {
              'access_token': 'officer-jwt',
              'token_type': 'Bearer',
              'is_initial_quiz_completed': true,
              'is_initial_quiz_filled': true,
              'needs_data_update': true,
              'is_data_updated': false,
              'completion_percentage': 42,
              'user': {
                'id': 99,
                'name': 'Petugas Awal',
                'role': 'officer',
                'ktp_url': 'ktp/99.jpg',
              },
            },
          }),
        );
      final remote = AuthRemoteDatasourceImpl(dioClient: dio);
      final repo = AuthRepositoryImpl(
        remoteDatasource: remote,
        localDatasource: local,
      );
      final bloc = AuthBloc(
        loginUsecase: LoginUsecase(repo),
        registerUsecase: RegisterUsecase(repo),
        getSavedUserUsecase: GetSavedUserUsecase(repo),
        getSavedTokenUsecase: GetSavedTokenUsecase(repo),
        logoutUsecase: LogoutUsecase(repo),
        refreshTokenUsecase: RefreshTokenUsecase(repo),
      );
      addTearDown(bloc.close);

      final loginDone = expectLater(
        bloc.stream,
        emitsInOrder([isA<AuthLoading>(), isA<AuthAuthenticated>()]),
      );
      bloc.add(
        const LoginEvent(
          username: 'petugas',
          password: 'secret',
          expectOfficer: true,
        ),
      );
      await loginDone;

      final updateDone = expectLater(
        bloc.stream,
        emits(isA<AuthAuthenticated>()),
      );
      bloc.add(
        const UpdateAuthUserEvent(
          UserEntity(id: 99, name: 'Petugas Baru'),
        ),
      );
      await updateDone;

      final authState = bloc.state as AuthAuthenticated;
      expect(authState.user.name, 'Petugas Baru');
      expect(authState.user.requiresDataUpdate, isTrue);
      expect(authState.user.needsDataUpdate, isTrue);
      expect(authState.user.isDataUpdated, isFalse);
      expect(authState.user.hasCompletedInitialQuiz, isTrue);
      expect(authState.user.role, 'officer');
      expect(authState.user.ktpPhoto, 'ktp/99.jpg');
    });

    test('ProfileRepositoryImpl.getProfile preserves needsDataUpdate & quiz flags on disk in AuthLocalDatasource', () async {
      final prefs = await SharedPreferences.getInstance();
      final local = AuthLocalDatasourceImpl(
        sharedPreferences: prefs,
        tokenStorage: const SecureTokenStorage(),
      );
      await local.saveUser(
        const UserModel(
          id: 1,
          name: 'Agus',
          role: 'officer',
          needsDataUpdate: true,
          isDataUpdated: false,
          isInitialQuizCompleted: true,
          isInitialQuizFilled: true,
          ktpPhoto: 'ktp/1.jpg',
          birthPlace: 'Bandung',
        ),
      );
      final surveyLocal = _MemorySurveyLocalDatasource();
      final profileRemote = _FakeProfileRemoteDatasource()
        ..nextUser = const UserModel(id: 1, name: 'Agus Updated');
      final repo = ProfileRepositoryImpl(
        remoteDatasource: profileRemote,
        localDatasource: local,
        surveyLocalDatasource: surveyLocal,
      );

      final result = await repo.getProfile();
      expect(result.isRight, isTrue);
      expect(result.right.name, 'Agus Updated');
      expect(result.right.requiresDataUpdate, isTrue);
      expect(result.right.hasCompletedInitialQuiz, isTrue);
      expect(result.right.role, 'officer');
      expect(result.right.ktpPhoto, 'ktp/1.jpg');

      final onDisk = await local.getUser();
      expect(onDisk?.needsDataUpdate, isTrue);
      expect(onDisk?.isDataUpdated, isFalse);
      expect(onDisk?.isInitialQuizCompleted, isTrue);
      expect(onDisk?.ktpPhoto, 'ktp/1.jpg');
      expect(surveyLocal.isInitialSurveyCompletedSync(1), isTrue);

      profileRemote.nextUser = const UserModel(id: 1, name: 'Agus Patch');
      final updateResult = await repo.updateProfile(
        const UpdateProfileParams(name: 'Agus Patch'),
      );
      expect(updateResult.isRight, isTrue);
      expect(updateResult.right.requiresDataUpdate, isTrue);
      expect((await local.getUser())?.needsDataUpdate, isTrue);
      expect((await local.getUser())?.role, 'officer');
      expect((await local.getUser())?.ktpPhoto, 'ktp/1.jpg');
    });

    test('ProfileRemoteDatasourceImpl.getProfile reads root data-update flags and village_member photo fields', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _StubAdapter(
          (_) => _jsonResponse({
            'success': true,
            'data': {
              'needs_data_update': true,
              'is_data_updated': false,
              'completion_percentage': 55,
              'user': {
                'id': 12,
                'name': 'Petugas Desa',
                'birth_place': 'Garut',
                'village_member': {
                  'ktp_url': 'ktp/12.webp',
                  'photo_url': 'profile/12.webp',
                },
              },
            },
          }),
        );
      final ds = ProfileRemoteDatasourceImpl(dioClient: dio);

      final user = await ds.getProfile();
      expect(user.needsDataUpdate, isTrue);
      expect(user.isDataUpdated, isFalse);
      expect(user.completionPercentage, 55);
      expect(user.birthPlace, 'Garut');
      expect(user.ktpPhoto, 'ktp/12.webp');
      expect(user.profilePic, 'profile/12.webp');
    });

    test('AuthRepositoryImpl.refreshToken preserves cached flags when omitted and applies atomic re-trigger', () async {
      final prefs = await SharedPreferences.getInstance();
      final local = AuthLocalDatasourceImpl(
        sharedPreferences: prefs,
        tokenStorage: const SecureTokenStorage(),
      );
      await local.saveToken('old-access');
      await local.saveRefreshToken('old-refresh');
      // Make lastActivityAt stale (> 12 hours) so remote refresh executes.
      await prefs.setInt(
        AuthLocalDatasourceImpl.lastActivityAtKey,
        DateTime.now().subtract(const Duration(hours: 13)).millisecondsSinceEpoch,
      );
      await local.saveUser(
        const UserModel(
          id: 50,
          role: 'officer',
          needsDataUpdate: true,
          isDataUpdated: false,
          ktpPhoto: 'ktp/50.jpg',
        ),
      );

      Map<String, dynamic> serverPayload = {
        'success': true,
        'data': {
          'access_token': 'new-access-1',
          'user': {'id': 50, 'name': 'Agus'},
        },
      };
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _StubAdapter((_) => _jsonResponse(serverPayload));
      final repo = AuthRepositoryImpl(
        remoteDatasource: AuthRemoteDatasourceImpl(dioClient: dio),
        localDatasource: local,
      );

      final firstRefresh = await repo.refreshToken();
      expect(firstRefresh.isRight, isTrue);
      expect(firstRefresh.right.requiresDataUpdate, isTrue);
      expect((await local.getUser())?.needsDataUpdate, isTrue);
      expect((await local.getUser())?.ktpPhoto, 'ktp/50.jpg');

      // Now simulate cached completed state and server re-trigger with only is_data_updated: false
      await local.saveUser(
        const UserModel(
          id: 50,
          role: 'officer',
          needsDataUpdate: false,
          isDataUpdated: true,
        ),
      );
      await prefs.setInt(
        AuthLocalDatasourceImpl.lastActivityAtKey,
        DateTime.now().subtract(const Duration(hours: 13)).millisecondsSinceEpoch,
      );
      serverPayload = {
        'success': true,
        'data': {
          'access_token': 'new-access-2',
          'is_data_updated': false,
          'user': {'id': 50, 'name': 'Agus'},
        },
      };

      final retriggeredRefresh = await repo.refreshToken();
      expect(retriggeredRefresh.isRight, isTrue);
      expect(retriggeredRefresh.right.requiresDataUpdate, isTrue);
      expect((await local.getUser())?.needsDataUpdate, isNull);
      expect((await local.getUser())?.isDataUpdated, isFalse);
    });

    test('LinmasApplicationRemoteDatasourceImpl.activateLinmasRole copies root data-update flags via AuthModel.fromPayload', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _StubAdapter(
          (_) => _jsonResponse({
            'success': true,
            'message': 'Aktif',
            'data': {
              'access_token': 'activated-jwt',
              'needs_data_update': true,
              'is_data_updated': false,
              'completion_percentage': 30,
              'user': {'id': 77, 'name': 'Aktivasi Baru', 'role': 'officer'},
            },
          }),
        );
      final ds = LinmasApplicationRemoteDatasourceImpl(dioClient: dio);

      final auth = await ds.activateLinmasRole();
      expect(auth.needsDataUpdate, isTrue);
      expect(auth.isDataUpdated, isFalse);
      expect(auth.user.needsDataUpdate, isTrue);
      expect(auth.user.isDataUpdated, isFalse);
      expect(auth.toDomain().requiresDataUpdate, isTrue);
    });

    test('TokenRefreshInterceptor preserves cached data-update flags on disk and applies re-trigger', () async {
      final prefs = await SharedPreferences.getInstance();
      final local = AuthLocalDatasourceImpl(
        sharedPreferences: prefs,
        tokenStorage: const SecureTokenStorage(),
      );
      await local.saveToken('old-access');
      await local.saveRefreshToken('refresh-1');
      await local.saveUser(
        const UserModel(
          id: 88,
          role: 'officer',
          needsDataUpdate: true,
          isDataUpdated: false,
          ktpPhoto: 'ktp/88.jpg',
        ),
      );
      sl.registerSingleton<AuthLocalDatasource>(local);

      final mainDio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _StubAdapter((options) {
          if (options.headers['Authorization'] == 'Bearer old-access') {
            return _jsonResponse({'message': 'Unauthenticated'}, 401);
          }
          return _jsonResponse({'success': true});
        });
      mainDio.options.headers['Authorization'] = 'Bearer old-access';

      Map<String, dynamic> refreshPayload = {
        'success': true,
        'data': {
          'access_token': 'fresh-access',
          'user': {'id': 88, 'name': 'Agus'},
        },
      };
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://test.local'))
        ..httpClientAdapter = _StubAdapter((_) => _jsonResponse(refreshPayload));

      mainDio.interceptors.add(
        TokenRefreshInterceptor(dio: mainDio, refreshDio: refreshDio),
      );

      final response = await mainDio.get('/api/profile');
      expect(response.statusCode, 200);
      final persisted = await local.getUser();
      expect(persisted?.needsDataUpdate, isTrue);
      expect(persisted?.isDataUpdated, isFalse);
      expect(persisted?.role, 'officer');
      expect(persisted?.ktpPhoto, 'ktp/88.jpg');

      // Re-trigger via TokenRefreshInterceptor: cached completed, server sends is_data_updated: false
      await local.saveUser(
        const UserModel(
          id: 88,
          role: 'officer',
          needsDataUpdate: false,
          isDataUpdated: true,
        ),
      );
      await local.saveToken('old-access');
      mainDio.options.headers['Authorization'] = 'Bearer old-access';
      refreshPayload = {
        'success': true,
        'data': {
          'access_token': 'retriggered-access',
          'is_data_updated': false,
          'user': {'id': 88, 'name': 'Agus'},
        },
      };

      final retriggeredResponse = await mainDio.get('/api/profile');
      expect(retriggeredResponse.statusCode, 200);
      final retriggeredPersisted = await local.getUser();
      expect(retriggeredPersisted?.needsDataUpdate, isNull);
      expect(retriggeredPersisted?.isDataUpdated, isFalse);
      expect(retriggeredPersisted?.toDomain().requiresDataUpdate, isTrue);
    });
  });
}
