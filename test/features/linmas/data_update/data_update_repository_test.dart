import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/di/injection_container.dart' as di;
import 'package:akar/core/errors/failures.dart';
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
  bool declarationAccepted = true,
}) {
  return SubmitDataUpdateParams(
    ktpPhoto: ktpPhoto,
    profilePic: profilePic,
    nik: '3204051234560001',
    name: 'Agus Sunandar',
    birthPlace: 'Bandung',
    birthDate: '1990-08-17',
    address: 'Jl. Raya Cicalengka No. 12',
    phoneNumber: '081234567890',
    email: 'agus@example.test',
    domicileProvinceId: '32',
    domicileProvinceName: 'JAWA BARAT',
    domicileRegencyId: '3204',
    domicileRegencyName: 'KABUPATEN BANDUNG',
    domicileDistrictId: '320405',
    domicileDistrictName: 'CICALENGKA',
    domicileVillageId: '3204052001',
    domicileVillageName: 'CICALENGKA KULON',
    domicilePostalCode: '40395',
    domicileAddress: 'Kp. Sukamaju RT 03 RW 05 No. 18',
    domicileLatitude: -6.985412,
    domicileLongitude: 107.834219,
    memberCategoryId: 'linmas_reguler',
    memberCategory: 'Anggota Linmas',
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
    test('parses full payload and resolves relative storage URLs', () {
      final model = DataUpdateProfileModel.fromJson({
        'success': true,
        'data': {
          'needs_data_update': true,
          'is_data_updated': false,
          'data_updated_at': null,
          'completion_percentage': 42,
          'ktp_photo_required': true,
          'profile_pic_required': false,
          'notice_message': 'Mohon perbarui data Anda.',
          'declaration_text': 'Saya menyatakan data benar.',
          'member_categories': [
            {
              'id': 'danru',
              'code': 'danru',
              'name': 'Komandan Regu (Danru)',
              'description': 'Koordinator regu',
            },
          ],
          'profile': {
            'nik': '3204051234560001',
            'name': 'Agus Sunandar',
            'birth_place': 'Bandung',
            'birth_date': '1990-08-17',
            'address': 'Jl. Raya Cicalengka No. 12',
            'phone': '081234567890',
            'email': 'agus@example.test',
            'ktp_photo_url': 'ktp/5714542.webp',
            'profile_pic_url': 'https://akaraslinmas.id/api/files/profile/5714542.webp',
            'domicile_province_id': '32',
            'domicile_province_name': 'JAWA BARAT',
            'domicile_regency_id': '3204',
            'domicile_regency_name': 'KABUPATEN BANDUNG',
            'domicile_district_id': '320405',
            'domicile_district_name': 'CICALENGKA',
            'domicile_village_id': '3204052001',
            'domicile_village_name': 'CICALENGKA KULON',
            'domicile_postal_code': '40395',
            'domicile_address': 'Kp. Sukamaju RT 03 RW 05',
            'domicile_latitude': -6.985412,
            'domicile_longitude': 107.834219,
            'member_category_id': 'danru',
          },
        },
      });

      final entity = model.toDomain();
      expect(entity.requiresDataUpdate, isTrue);
      expect(entity.ktpPhotoRequired, isTrue);
      expect(entity.profilePicRequired, isFalse);
      expect(entity.noticeMessage, 'Mohon perbarui data Anda.');
      expect(entity.declarationText, 'Saya menyatakan data benar.');
      expect(entity.memberCategories, hasLength(1));
      expect(entity.memberCategories.first.id, 'danru');
      expect(entity.nik, '3204051234560001');
      expect(entity.phoneNumber, '081234567890');
      expect(
        entity.existingKtpPhotoUrl,
        startsWith(ApiConstants.baseUrl),
      );
      expect(
        entity.existingProfilePicUrl,
        'https://akaraslinmas.id/api/files/profile/5714542.webp',
      );
      expect(entity.domicileProvinceId, '32');
      expect(entity.domicilePostalCode, '40395');
      expect(entity.domicileLatitude, -6.985412);
      expect(entity.memberCategoryId, 'danru');
    });

    test('provides default member categories when absent or empty', () {
      final model = DataUpdateProfileModel.fromJson({
        'needs_data_update': true,
        'is_data_updated': false,
        'member_categories': <dynamic>[],
        'profile': <String, dynamic>{},
      });

      final names = model.toDomain().memberCategories.map((c) => c.name).toList();
      expect(names, [
        'Anggota Linmas',
        'Komandan Regu (Danru)',
        'Komandan Peleton (Danton)',
        'Pengurus / Koordinator',
      ]);
    });
  });

  group('DataUpdateRepositoryImpl & DataUpdateRemoteDatasourceImpl', () {
    test('getDataUpdateProfile maps full payload + member_categories', () async {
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
            'notice_message': 'Mohon lengkapi data.',
            'member_categories': [
              {
                'id': 'linmas_reguler',
                'code': 'linmas_reguler',
                'name': 'Anggota Linmas',
              },
              {
                'id': 'danru',
                'code': 'danru',
                'name': 'Komandan Regu (Danru)',
              },
            ],
            'profile': {
              'nik': '3204051234560001',
              'name': 'Agus Sunandar',
              'birth_place': 'Bandung',
              'birth_date': '1990-08-17',
              'address': 'Jl. Raya Cicalengka No. 12',
              'phone': '081234567890',
              'email': 'agus@example.test',
              'domicile_postal_code': '40395',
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
      expect(entity.memberCategories, hasLength(2));
      expect(entity.nik, '3204051234560001');
      expect(entity.domicilePostalCode, '40395');
    });

    test(
      'getDataUpdateProfile when needs_data_update: false clears flag in AuthLocalDatasource (Review Focus #5)',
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
              'data_updated_at': '2026-12-02T08:45:00Z',
              'completion_percentage': 100,
              'ktp_photo_required': false,
              'profile_pic_required': false,
              'member_categories': <dynamic>[],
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
        expect(cached.dataUpdatedAt, '2026-12-02T08:45:00Z');
        expect(cached.completionPercentage, 100);
        expect(cached.role, 'officer');
        expect(cached.isInitialQuizCompleted, isTrue);
      },
    );

    test(
      'getDataUpdateProfile on 404 falls back to GET /api/me and populates regional_access pre-fill + fallback categories',
      () async {
        final adapter = _StubAdapter((options, _) async {
          if (options.path == ApiConstants.officerDataUpdate) {
            return _jsonResponse({'message': 'Not Found'}, 404);
          }
          if (options.path == ApiConstants.me) {
            return _jsonResponse({
              'success': true,
              'data': {
                'id': 250420,
                'name': 'Agus Sunandar',
                'email': 'agus@example.test',
                'phone': '081234567890',
                'nik': '3204051234560001',
                'birth_place': 'Bandung',
                'birth_date': '1990-08-17',
                'address': 'Jl. Raya Cicalengka No. 12',
                'regional_access': {
                  'province_id': '32',
                  'province_name': 'JAWA BARAT',
                  'regency_id': '3204',
                  'regency_name': 'KABUPATEN BANDUNG',
                  'district_id': '320405',
                  'district_name': 'CICALENGKA',
                  'village_id': '3204052001',
                  'village_name': 'CICALENGKA KULON',
                },
                'village_member': {
                  'id': 5714542,
                  'ktp_url': 'https://akaraslinmas.id/api/files/ktp/5714542.webp',
                  'photo_url':
                      'https://akaraslinmas.id/api/files/profile/5714542.webp',
                },
              },
            });
          }
          return _jsonResponse({'message': 'Unexpected path'}, 500);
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
        expect(adapter.requests.map((r) => r.path), [
          ApiConstants.officerDataUpdate,
          ApiConstants.me,
        ]);
        expect(entity.requiresDataUpdate, isTrue);
        expect(entity.domicileProvinceId, '32');
        expect(entity.domicileProvinceName, 'JAWA BARAT');
        expect(entity.domicileRegencyId, '3204');
        expect(entity.domicileDistrictId, '320405');
        expect(entity.domicileVillageId, '3204052001');
        expect(entity.domicileVillageName, 'CICALENGKA KULON');
        expect(
          entity.existingKtpPhotoUrl,
          'https://akaraslinmas.id/api/files/ktp/5714542.webp',
        );
        expect(
          entity.existingProfilePicUrl,
          'https://akaraslinmas.id/api/files/profile/5714542.webp',
        );
        expect(entity.memberCategories, hasLength(4));
      },
    );

    test(
      'getDataUpdateProfile does NOT fall back to /api/me on HTTP 500 or network error',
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
      'submitDataUpdate on 200 persists needsDataUpdate: false, isDataUpdated: true while preserving role & isInitialQuizCompleted',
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
          expect(fieldMap['nik'], '3204051234560001');
          expect(fieldMap['phone'], '081234567890');
          expect(fieldMap['domicile_postal_code'], '40395');
          expect(fieldMap['member_category_id'], 'linmas_reguler');
          expect(fieldMap['declaration_accepted'], '1');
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
              'data_updated_at': '2026-12-02T08:45:00Z',
              'completion_percentage': 100,
              // Omit role & quiz flags to verify anti-wipe preservation.
              'user': {
                'id': 250420,
                'name': 'Agus Sunandar',
                'email': 'agus@example.test',
                'phone': '081234567890',
                'nik': '3204051234560001',
                'birth_place': 'Bandung',
                'birth_date': '1990-08-17',
                'address': 'Jl. Raya Cicalengka No. 12',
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
      'submitDataUpdate on 422 returns Left(ValidationFailure) with intact fieldErrors',
      () async {
        final adapter = _StubAdapter((options, _) async {
          return _jsonResponse({
            'success': false,
            'message': 'Data tidak valid',
            'errors': {
              'nik': ['NIK sudah digunakan oleh petugas lain.'],
              'domicile_postal_code': ['Kode pos harus terdiri dari 5 digit angka.'],
            },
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
        expect(failure.fieldErrors['domicile_postal_code'], [
          'Kode pos harus terdiri dari 5 digit angka.',
        ]);
      },
    );

    test(
      'getDataUpdateProfile on 501 also falls back to GET /api/me',
      () async {
        final adapter = _StubAdapter((options, _) async {
          if (options.path == ApiConstants.officerDataUpdate) {
            return _jsonResponse({'message': 'Not Implemented'}, 501);
          }
          return _jsonResponse({
            'success': true,
            'data': {
              'id': 250420,
              'name': 'Agus Sunandar',
              'regional_access': [
                {
                  'province_id': '32',
                  'province_name': 'JAWA BARAT',
                },
              ],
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
        expect(result.right.domicileProvinceId, '32');
        expect(result.right.domicileProvinceName, 'JAWA BARAT');
        expect(result.right.memberCategories, hasLength(4));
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
