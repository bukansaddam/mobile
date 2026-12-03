import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/di/injection_container.dart' as di;
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/models/auth_model.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/linmas/data_update/data/datasources/data_update_remote_datasource.dart';
import 'package:akar/features/linmas/data_update/data/models/data_update_profile_model.dart';
import 'package:akar/features/linmas/data_update/data/repositories/data_update_repository_impl.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/data_update/domain/repositories/data_update_repository.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/get_data_update_profile_usecase.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/submit_data_update_usecase.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.onRequest);

  final Future<ResponseBody> Function(
    RequestOptions options,
    Future<void>? cancelFuture,
  ) onRequest;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return onRequest(options, cancelFuture);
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

SubmitDataUpdateParams _sampleSubmitParams({
  File? ktpPhoto,
  File? profilePic,
  String? gender = 'm',
  String religion = 'islam',
  double? latitude = -6.985412,
  double? longitude = 107.834219,
  String? position = 'SATLINMAS',
  bool declarationAccepted = true,
}) {
  return SubmitDataUpdateParams(
    ktpPhoto: ktpPhoto,
    profilePic: profilePic,
    nik: '3204051708900001',
    name: 'Agus Sunandar',
    birthDate: '1990-08-17',
    gender: gender,
    religion: religion,
    address: 'Jl. Raya Cicalengka No. 12, RT 02/RW 04',
    phoneNumber: '081234567890',
    email: 'agus@example.test',
    provinceId: '12',
    regencyId: '182',
    districtId: '2401',
    villageId: '31042',
    latitude: latitude,
    longitude: longitude,
    position: position,
    declarationAccepted: declarationAccepted,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthLocalDatasourceImpl authLocalDatasource;
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    authLocalDatasource = AuthLocalDatasourceImpl(sharedPreferences: prefs);
    tempDir = await Directory.systemTemp.createTemp('data_update_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
    await di.sl.reset();
  });

  group('DataUpdateProfileModel', () {
    test('parses full synced BE payload and resolves relative storage URLs', () {
      final model = DataUpdateProfileModel.fromJson({
        'success': true,
        'data': {
          'needs_data_update': true,
          'is_data_updated': false,
          'data_updated_at': null,
          'completion_percentage': 42,
          'ktp_photo_required': true,
          'profile_pic_required': false,
          'coordinates_required': true,
          'can_update_position': false,
          'notice_message': 'Mohon perbarui data Anda.',
          'declaration_text': 'Saya menyatakan data benar.',
          'gender_options': [
            {'value': 'm', 'label': 'Laki-laki'},
            {'value': 'f', 'label': 'Perempuan'},
          ],
          'religion_options': [
            {'value': 'islam', 'label': 'Islam'},
            {'value': 'kristen', 'label': 'Kristen'},
          ],
          'profile': {
            'nik': '3204051708900001',
            'name': 'Agus Sunandar',
            'birth_date': '1990-08-17',
            'gender': 'm',
            'gender_label': 'Laki-laki',
            'religion': 'islam',
            'religion_label': 'Islam',
            'address': 'Jl. Raya Cicalengka No. 12',
            'phone': '081234567890',
            'email': 'agus@example.test',
            'ktp_photo_url': 'ktp/5714542.webp',
            'profile_pic_url':
                'https://akaraslinmas.id/api/files/profile/5714542.webp',
            'province_id': 12,
            'province_name': 'JAWA BARAT',
            'province_code': '32',
            'regency_id': 182,
            'regency_name': 'KABUPATEN BANDUNG',
            'regency_code': '3204',
            'district_id': 2401,
            'district_name': 'CICALENGKA',
            'district_code': '320405',
            'village_id': 31042,
            'village_name': 'CICALENGKA KULON',
            'village_code': '3204052001',
            'latitude': '-6.98541200',
            'longitude': '107.83421900',
            'is_coordinate_dummy': true,
            'position': 'SIMPATISAN',
          },
        },
      });

      final entity = model.toDomain();
      expect(entity.requiresDataUpdate, isTrue);
      expect(entity.ktpPhotoRequired, isTrue);
      expect(entity.profilePicRequired, isFalse);
      expect(entity.coordinatesRequired, isTrue);
      expect(entity.isCoordinateDummy, isTrue);
      expect(entity.needsFreshCoordinates, isTrue);
      expect(entity.canUpdatePosition, isFalse);
      expect(entity.noticeMessage, 'Mohon perbarui data Anda.');
      expect(entity.declarationText, 'Saya menyatakan data benar.');
      expect(entity.genderOptions, hasLength(2));
      expect(entity.religionOptions, hasLength(2));
      expect(entity.nik, '3204051708900001');
      expect(entity.gender, 'm');
      expect(entity.genderLabel, 'Laki-laki');
      expect(entity.religion, 'islam');
      expect(entity.religionLabel, 'Islam');
      expect(entity.phoneNumber, '081234567890');
      expect(entity.existingKtpPhotoUrl, startsWith(ApiConstants.baseUrl));
      expect(
        entity.existingProfilePicUrl,
        'https://akaraslinmas.id/api/files/profile/5714542.webp',
      );
      expect(entity.provinceId, '12');
      expect(entity.provinceCode, '32');
      expect(entity.regencyId, '182');
      expect(entity.districtId, '2401');
      expect(entity.villageId, '31042');
      expect(entity.villageCode, '3204052001');
      expect(entity.latitude, closeTo(-6.985412, 0.000001));
      expect(entity.longitude, closeTo(107.834219, 0.000001));
      expect(entity.position, 'SIMPATISAN');
    });

    test('provides default gender and religion options when absent or empty', () {
      final model = DataUpdateProfileModel.fromJson({
        'needs_data_update': true,
        'is_data_updated': false,
        'gender_options': <dynamic>[],
        'religion_options': <dynamic>[],
        'profile': <String, dynamic>{},
      });

      final entity = model.toDomain();
      expect(entity.genderOptions.map((o) => o.value), ['m', 'f']);
      expect(entity.religionOptions.map((o) => o.value), [
        'islam',
        'kristen',
        'katolik',
        'hindu',
        'buddha',
        'konghucu',
        'lainnya',
      ]);
      expect(entity.canUpdatePosition, isTrue);
    });

    test('resolves relative /api/files/ktp path without /storage prefix and attaches auth header only for API host', () {
      final model = DataUpdateProfileModel.fromJson({
        'needs_data_update': true,
        'profile': {
          'ktp_url': '/api/files/ktp/5714542.webp',
          'profile_pic_url': 'api/files/profile/5714542.webp',
        },
      });

      final cleanBase = ApiConstants.baseUrl.endsWith('/')
          ? ApiConstants.baseUrl.substring(0, ApiConstants.baseUrl.length - 1)
          : ApiConstants.baseUrl;
      final entity = model.toDomain();
      expect(entity.existingKtpPhotoUrl, '$cleanBase/api/files/ktp/5714542.webp');
      expect(
        entity.existingProfilePicUrl,
        '$cleanBase/api/files/profile/5714542.webp',
      );

      final prevAuth = DioClient.instance.options.headers['Authorization'];
      addTearDown(() {
        if (prevAuth == null) {
          DioClient.instance.options.headers.remove('Authorization');
        } else {
          DioClient.instance.options.headers['Authorization'] = prevAuth;
        }
      });
      DioClient.instance.options.headers['Authorization'] = 'Bearer test-jwt';

      expect(
        AppNetworkImage.resolveApiAuthHeaders(entity.existingKtpPhotoUrl!),
        {'Authorization': 'Bearer test-jwt', 'Accept': '*/*'},
      );
      expect(
        AppNetworkImage.normalizeApiUrl(
          'http://akaraslinmas.id/api/files/ktp/5714542.webp',
        ),
        'https://akaraslinmas.id/api/files/ktp/5714542.webp',
      );
      expect(
        AppNetworkImage.resolveApiAuthHeaders('https://cdn.external.test/ktp.webp'),
        isNull,
      );
    });
  });

  group('DataUpdateRepositoryImpl & DataUpdateRemoteDatasourceImpl', () {
    test('getDataUpdateProfile maps full BE payload with options and flags', () async {
      final adapter = _StubAdapter((options, _) async {
        expect(options.method, 'GET');
        expect(options.path, ApiConstants.officerDataUpdate);
        return _jsonResponse({
          'success': true,
          'data': {
            'needs_data_update': true,
            'is_data_updated': false,
            'completion_percentage': 42,
            'ktp_photo_required': true,
            'profile_pic_required': true,
            'coordinates_required': false,
            'can_update_position': true,
            'notice_message': 'Mohon lengkapi data.',
            'gender_options': [
              {'value': 'm', 'label': 'Laki-laki'},
              {'value': 'f', 'label': 'Perempuan'},
            ],
            'religion_options': [
              {'value': 'islam', 'label': 'Islam'},
            ],
            'profile': {
              'nik': '3204051708900001',
              'name': 'Agus Sunandar',
              'birth_date': '1990-08-17',
              'gender': 'm',
              'religion': 'islam',
              'address': 'Jl. Raya Cicalengka No. 12',
              'phone': '081234567890',
              'email': 'agus@example.test',
              'province_id': 12,
              'province_name': 'JAWA BARAT',
              'latitude': -6.985412,
              'longitude': 107.834219,
              'is_coordinate_dummy': false,
              'position': 'SATLINMAS',
            },
          },
        });
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final repo = DataUpdateRepositoryImpl(
        remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
        authLocalDatasource: authLocalDatasource,
      );

      final result = await repo.getDataUpdateProfile();
      expect(result.isRight, isTrue);
      final entity = result.right;
      expect(entity.requiresDataUpdate, isTrue);
      expect(entity.genderOptions, hasLength(2));
      expect(entity.religionOptions, hasLength(1));
      expect(entity.nik, '3204051708900001');
      expect(entity.provinceId, '12');
      expect(entity.position, 'SATLINMAS');
      expect(entity.needsFreshCoordinates, isFalse);
    });

    test(
      'getDataUpdateProfile when needs_data_update: false clears flag in AuthLocalDatasource',
      () async {
        await authLocalDatasource.saveUser(
          const UserModel(
            id: 250420,
            name: 'Agus Sunandar',
            role: 'officer',
            isInitialQuizCompleted: true,
            isInitialQuizFilled: true,
            needsDataUpdate: true,
            isDataUpdated: false,
          ),
        );

        final adapter = _StubAdapter((options, _) async {
          return _jsonResponse({
            'success': true,
            'data': {
              'needs_data_update': false,
              'is_data_updated': true,
              'data_updated_at': '2026-12-02T15:45:00+07:00',
              'completion_percentage': 100,
              'ktp_photo_required': false,
              'profile_pic_required': false,
              'coordinates_required': false,
              'can_update_position': true,
              'profile': <String, dynamic>{},
            },
          });
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = adapter;
        final repo = DataUpdateRepositoryImpl(
          remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
          authLocalDatasource: authLocalDatasource,
        );

        final result = await repo.getDataUpdateProfile();
        expect(result.isRight, isTrue);
        expect(result.right.requiresDataUpdate, isFalse);

        final cached = await authLocalDatasource.getUser();
        expect(cached, isNotNull);
        expect(cached!.needsDataUpdate, isFalse);
        expect(cached.isDataUpdated, isTrue);
        expect(cached.dataUpdatedAt, '2026-12-02T15:45:00+07:00');
        expect(cached.completionPercentage, 100);
        expect(cached.role, 'officer');
        expect(cached.isInitialQuizCompleted, isTrue);
      },
    );

    test(
      'getDataUpdateProfile on 404 (officer missing village_members_id) returns Failure without calling /api/auth/me',
      () async {
        final adapter = _StubAdapter((options, _) async {
          return _jsonResponse({
            'success': false,
            'message': 'Data anggota Linmas untuk akun ini belum terhubung.',
          }, 404);
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = adapter;
        final repo = DataUpdateRepositoryImpl(
          remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
          authLocalDatasource: authLocalDatasource,
        );

        final result = await repo.getDataUpdateProfile();
        expect(result.isLeft, isTrue);
        expect(adapter.requests.map((r) => r.path), [
          ApiConstants.officerDataUpdate,
        ]);
      },
    );

    test(
      'getDataUpdateProfile does NOT fall back to /api/auth/me on HTTP 500 or 501',
      () async {
        final adapter = _StubAdapter((options, _) async {
          return _jsonResponse({'message': 'Internal Server Error'}, 500);
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = adapter;
        final repo = DataUpdateRepositoryImpl(
          remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
          authLocalDatasource: authLocalDatasource,
        );

        final result = await repo.getDataUpdateProfile();
        expect(result.isLeft, isTrue);
        expect(result.left, isA<ServerFailure>());
        expect(adapter.requests.map((r) => r.path), [
          ApiConstants.officerDataUpdate,
        ]);
      },
    );

    test(
      'submitDataUpdate sends canonical BE keys and persists unlocked flags on 200',
      () async {
        await authLocalDatasource.saveUser(
          const UserModel(
            id: 250420,
            name: 'Agus Lama',
            role: 'officer',
            villageMembersId: 5714542,
            isInitialQuizCompleted: true,
            isInitialQuizFilled: true,
            needsDataUpdate: true,
            isDataUpdated: false,
          ),
        );

        final ktpFile = File('${tempDir.path}/ktp.jpg')
          ..writeAsBytesSync([1, 2, 3, 4]);
        final profileFile = File('${tempDir.path}/profile.png')
          ..writeAsBytesSync([5, 6, 7, 8]);

        final adapter = _StubAdapter((options, _) async {
          expect(options.method, 'POST');
          expect(options.path, ApiConstants.officerDataUpdate);
          expect(options.data, isA<FormData>());
          final formData = options.data as FormData;
          final fieldMap = {for (final f in formData.fields) f.key: f.value};

          expect(fieldMap['nik'], '3204051708900001');
          expect(fieldMap['name'], 'Agus Sunandar');
          expect(fieldMap['birth_date'], '1990-08-17');
          expect(fieldMap['gender'], 'm');
          expect(fieldMap['religion'], 'islam');
          expect(fieldMap['address'], 'Jl. Raya Cicalengka No. 12, RT 02/RW 04');
          expect(fieldMap['phone'], '081234567890');
          expect(fieldMap['email'], 'agus@example.test');
          expect(fieldMap['province_id'], '12');
          expect(fieldMap['regency_id'], '182');
          expect(fieldMap['district_id'], '2401');
          expect(fieldMap['village_id'], '31042');
          expect(fieldMap['latitude'], '-6.985412');
          expect(fieldMap['longitude'], '107.834219');
          expect(fieldMap['position'], 'SATLINMAS');
          expect(fieldMap['declaration_accepted'], '1');

          // Removed draft fields must NOT be sent
          expect(fieldMap.containsKey('birth_place'), isFalse);
          expect(fieldMap.containsKey('domicile_postal_code'), isFalse);
          expect(fieldMap.containsKey('domicile_address'), isFalse);
          expect(fieldMap.containsKey('domicile_province_name'), isFalse);
          expect(fieldMap.containsKey('member_category_id'), isFalse);
          expect(fieldMap.containsKey('member_category'), isFalse);

          expect(
            formData.files.map((e) => e.key),
            containsAll(['ktp_photo', 'profile_pic']),
          );

          return _jsonResponse({
            'success': true,
            'message': 'Pengkinian data berhasil disimpan.',
            'data': {
              'needs_data_update': false,
              'is_data_updated': true,
              'data_updated_at': '2026-12-02T15:45:00+07:00',
              'completion_percentage': 100,
              'changed': true,
              'user': {
                'id': 250420,
                'name': 'Agus Sunandar',
                'email': 'agus@example.test',
                'phone': '081234567890',
                'nik': '3204051708900001',
                'birth_date': '1990-08-17',
                'address': 'Jl. Raya Cicalengka No. 12, RT 02/RW 04',
              },
            },
          });
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = adapter;
        final repo = DataUpdateRepositoryImpl(
          remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
          authLocalDatasource: authLocalDatasource,
        );

        final result = await repo.submitDataUpdate(
          _sampleSubmitParams(ktpPhoto: ktpFile, profilePic: profileFile),
        );
        expect(result.isRight, isTrue);
        final entity = result.right;
        expect(entity.needsDataUpdate, isFalse);
        expect(entity.isDataUpdated, isTrue);
        expect(entity.requiresDataUpdate, isFalse);
        expect(entity.role, 'officer');
        expect(entity.isInitialQuizCompleted, isTrue);
        expect(entity.completionPercentage, 100);

        final cached = await authLocalDatasource.getUser();
        expect(cached, isNotNull);
        expect(cached!.needsDataUpdate, isFalse);
        expect(cached.isDataUpdated, isTrue);
        expect(cached.role, 'officer');
        expect(cached.isInitialQuizCompleted, isTrue);
      },
    );

    test(
      'submitDataUpdate on 422 array format [{field, error}] returns Left(ValidationFailure) with intact fieldErrors',
      () async {
        final adapter = _StubAdapter((options, _) async {
          return _jsonResponse({
            'success': false,
            'message': 'Validasi gagal.',
            'errors': [
              {
                'field': 'nik',
                'error': 'NIK sudah digunakan oleh petugas lain.',
              },
              {
                'field': 'position',
                'error': 'Jabatan Simpatisan tidak dapat diubah.',
              },
            ],
          }, 422);
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = adapter;
        final repo = DataUpdateRepositoryImpl(
          remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
          authLocalDatasource: authLocalDatasource,
        );

        final result = await repo.submitDataUpdate(_sampleSubmitParams());
        expect(result.isLeft, isTrue);
        expect(result.left, isA<ValidationFailure>());
        final failure = result.left as ValidationFailure;
        expect(failure.statusCode, 422);
        expect(failure.fieldErrors['nik'], [
          'NIK sudah digunakan oleh petugas lain.',
        ]);
        expect(failure.fieldErrors['position'], [
          'Jabatan Simpatisan tidak dapat diubah.',
        ]);
      },
    );

    test(
      'submitDataUpdate rejects unsupported image files with ValidationFailure',
      () async {
        final invalidFile = File('${tempDir.path}/bad.txt')
          ..writeAsStringSync('not an image');
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = _StubAdapter(
            (_, _) async => _jsonResponse({'success': true}),
          );
        final repo = DataUpdateRepositoryImpl(
          remoteDatasource: DataUpdateRemoteDatasourceImpl(dioClient: dio),
          authLocalDatasource: authLocalDatasource,
        );

        final result = await repo.submitDataUpdate(
          _sampleSubmitParams(ktpPhoto: invalidFile),
        );
        expect(result.isLeft, isTrue);
        expect(result.left, isA<ValidationFailure>());
      },
    );

    test(
      'usecases delegate call and cancel() cancels an in-flight CancelToken',
      () async {
        CancelToken? capturedToken;
        var requestStarted = Completer<void>();
        var shouldBlock = true;
        final adapter = _StubAdapter((options, cancelFuture) async {
          capturedToken = options.cancelToken;
          if (!requestStarted.isCompleted) {
            requestStarted.complete();
          }
          if (shouldBlock) {
            await cancelFuture;
            throw DioException.requestCancelled(
              requestOptions: options,
              reason: 'cancelled',
            );
          }
          return _jsonResponse({
            'success': true,
            'data': {
              'needs_data_update': false,
              'is_data_updated': true,
              'user': {'id': 250420, 'name': 'Agus Sunandar'},
            },
          });
        });
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
          ..httpClientAdapter = adapter;
        final datasource = DataUpdateRemoteDatasourceImpl(dioClient: dio);
        final repository = DataUpdateRepositoryImpl(
          remoteDatasource: datasource,
          authLocalDatasource: authLocalDatasource,
        );
        final getUsecase = GetDataUpdateProfileUsecase(repository);
        final submitUsecase = SubmitDataUpdateUsecase(repository);

        final getFuture = getUsecase();
        await requestStarted.future;
        expect(capturedToken, isNotNull);
        expect(capturedToken!.isCancelled, isFalse);

        getUsecase.cancel();
        expect(capturedToken!.isCancelled, isTrue);
        final getRes = await getFuture;
        expect(getRes.isLeft, isTrue);

        requestStarted = Completer<void>();
        final submitFuture = submitUsecase(_sampleSubmitParams());
        await requestStarted.future;
        expect(capturedToken!.isCancelled, isFalse);

        submitUsecase.cancel();
        expect(capturedToken!.isCancelled, isTrue);
        final submitRes = await submitFuture;
        expect(submitRes.isLeft, isTrue);

        shouldBlock = false;
        final okSubmit = await submitUsecase(_sampleSubmitParams());
        expect(okSubmit.isRight, isTrue);
      },
    );
  });

  group('DI Registration', () {
    test('di.init registers data update datasource, repository, and usecases', () async {
      await di.sl.reset();
      await di.init();

      expect(di.sl.isRegistered<DataUpdateRemoteDatasource>(), isTrue);
      expect(di.sl.isRegistered<DataUpdateRepository>(), isTrue);
      expect(di.sl.isRegistered<GetDataUpdateProfileUsecase>(), isTrue);
      expect(di.sl.isRegistered<SubmitDataUpdateUsecase>(), isTrue);

      expect(
        di.sl<DataUpdateRepository>(),
        same(di.sl<DataUpdateRepository>()),
      );
      expect(
        di.sl<GetDataUpdateProfileUsecase>(),
        same(di.sl<GetDataUpdateProfileUsecase>()),
      );
      expect(
        di.sl<SubmitDataUpdateUsecase>(),
        same(di.sl<SubmitDataUpdateUsecase>()),
      );
    });
  });
}
