import 'dart:async';
import 'dart:io';

import 'package:akar/core/di/injection_container.dart' as di;
import 'package:akar/core/errors/failures.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/domain/entities/ktp_ocr_entity.dart';
import 'package:akar/features/auth/domain/repositories/auth_repository.dart';
import 'package:akar/features/auth/domain/usecases/scan_ktp_usecase.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/member_category_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/submit_data_update_params.dart';
import 'package:akar/features/linmas/data_update/domain/repositories/data_update_repository.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/get_data_update_profile_usecase.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/submit_data_update_usecase.dart';
import 'package:akar/features/linmas/data_update/presentation/bloc/data_update_bloc/data_update_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDataUpdateRepository implements DataUpdateRepository {
  Future<Either<Failure, DataUpdateProfileEntity>> Function()? onGetProfile;
  Future<Either<Failure, UserEntity>> Function(SubmitDataUpdateParams params)?
  onSubmit;

  int getProfileCalls = 0;
  int submitCalls = 0;
  int cancelCalls = 0;

  @override
  Future<Either<Failure, DataUpdateProfileEntity>> getDataUpdateProfile() {
    getProfileCalls++;
    final handler = onGetProfile;
    if (handler != null) return handler();
    return Future.value(const Right(DataUpdateProfileEntity()));
  }

  @override
  Future<Either<Failure, UserEntity>> submitDataUpdate(
    SubmitDataUpdateParams params,
  ) {
    submitCalls++;
    final handler = onSubmit;
    if (handler != null) return handler(params);
    return Future.value(
      const Right(
        UserEntity(
          id: 1,
          name: 'Agus Sunandar',
          role: 'officer',
          needsDataUpdate: false,
          isDataUpdated: true,
        ),
      ),
    );
  }

  @override
  void cancelPending() {
    cancelCalls++;
  }
}

class _FakeAuthRepository implements AuthRepository {
  Future<Either<Failure, KtpOcrEntity>> Function(File file)? onScanKtp;
  int scanKtpCalls = 0;

  @override
  Future<Either<Failure, KtpOcrEntity>> scanKtp(File file) {
    scanKtpCalls++;
    final handler = onScanKtp;
    if (handler != null) return handler(file);
    return Future.value(
      const Right(
        KtpOcrEntity(
          nik: '3204051234560001',
          name: 'AGUS SUNANDAR',
          birthPlace: 'BANDUNG',
          address: 'JL. RAYA CICALENGKA NO. 12',
        ),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

SubmitDataUpdateParams _sampleParams() {
  return const SubmitDataUpdateParams(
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
    declarationAccepted: true,
  );
}

void main() {
  late _FakeDataUpdateRepository dataUpdateRepository;
  late _FakeAuthRepository authRepository;
  late DataUpdateBloc bloc;

  setUp(() {
    dataUpdateRepository = _FakeDataUpdateRepository();
    authRepository = _FakeAuthRepository();
    bloc = DataUpdateBloc(
      getDataUpdateProfileUsecase: GetDataUpdateProfileUsecase(
        dataUpdateRepository,
      ),
      submitDataUpdateUsecase: SubmitDataUpdateUsecase(dataUpdateRepository),
      scanKtpUsecase: ScanKtpUsecase(authRepository),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test(
    '1. LoadDataUpdateProfileEvent emits loadingProfile then ready with profile',
    () async {
      const profile = DataUpdateProfileEntity(
        requiresDataUpdate: true,
        needsDataUpdate: true,
        isDataUpdated: false,
        nik: '3204051234560001',
        name: 'Agus Sunandar',
        memberCategories: [
          MemberCategoryEntity(id: 'linmas_reguler', name: 'Anggota Linmas'),
        ],
      );
      dataUpdateRepository.onGetProfile = () async => const Right(profile);

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(const LoadDataUpdateProfileEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.loadingProfile,
        DataUpdateStatus.ready,
      ]);
      expect(emitted.last.profile, profile);
      expect(emitted.last.errorMessage, isNull);
    },
  );

  test(
    '2. LoadDataUpdateProfileEvent emits alreadyCompleted when requiresDataUpdate is false',
    () async {
      const profile = DataUpdateProfileEntity(
        requiresDataUpdate: false,
        needsDataUpdate: false,
        isDataUpdated: true,
        completionPercentage: 100,
      );
      dataUpdateRepository.onGetProfile = () async => const Right(profile);

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(const LoadDataUpdateProfileEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.loadingProfile,
        DataUpdateStatus.alreadyCompleted,
      ]);
      expect(emitted.last.profile, profile);
    },
  );

  test(
    '3. LoadDataUpdateProfileEvent failure emits loadError with friendly message',
    () async {
      dataUpdateRepository.onGetProfile = () async =>
          const Left(NetworkFailure('Tidak ada koneksi internet'));

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(const LoadDataUpdateProfileEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.loadingProfile,
        DataUpdateStatus.loadError,
      ]);
      expect(emitted.last.errorMessage, 'Tidak ada koneksi internet');
    },
  );

  test(
    '4. ScanKtpForDataUpdateEvent success emits scanningKtp then ready with ocrResult',
    () async {
      final photo = File('/tmp/ktp_sample.jpg');
      final ocrEntity = KtpOcrEntity(
        nik: '3204051234560001',
        name: 'AGUS SUNANDAR',
        birthPlace: 'BANDUNG',
        birthDate: DateTime(1990, 8, 17),
        address: 'JL. RAYA CICALENGKA NO. 12',
      );
      authRepository.onScanKtp = (_) async => Right(ocrEntity);

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(ScanKtpForDataUpdateEvent(photo));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.scanningKtp,
        DataUpdateStatus.ready,
      ]);
      expect(emitted.last.ocrResult, ocrEntity);
      expect(emitted.last.ocrPhotoPath, photo.path);
      expect(emitted.last.isInvalidKtpPhoto, isFalse);
    },
  );

  test(
    '5. ScanKtpForDataUpdateEvent ValidationFailure emits failure with isInvalidKtpPhoto == true',
    () async {
      final photo = File('/tmp/not_ktp.jpg');
      authRepository.onScanKtp = (_) async => const Left(
        ValidationFailure(
          'Foto yang diunggah bukan e-KTP yang valid',
          statusCode: 422,
        ),
      );

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(ScanKtpForDataUpdateEvent(photo));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.scanningKtp,
        DataUpdateStatus.failure,
      ]);
      expect(emitted.last.isInvalidKtpPhoto, isTrue);
      expect(
        emitted.last.errorMessage,
        'Foto yang diunggah bukan e-KTP yang valid',
      );
      expect(emitted.last.ocrResult, isNull);
      expect(emitted.last.ocrPhotoPath, isNull);
    },
  );

  test(
    '6. SubmitDataUpdateEvent ignores duplicate dispatch while submitting',
    () async {
      final completer = Completer<Either<Failure, UserEntity>>();
      dataUpdateRepository.onSubmit = (_) => completer.future;

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      final params = _sampleParams();
      bloc.add(SubmitDataUpdateEvent(params));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.status, DataUpdateStatus.submitting);

      // Duplicate dispatch while first request is still in-flight
      bloc.add(SubmitDataUpdateEvent(params));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(dataUpdateRepository.submitCalls, 1);

      completer.complete(
        const Right(
          UserEntity(
            id: 42,
            name: 'Agus Sunandar',
            role: 'officer',
            needsDataUpdate: false,
            isDataUpdated: true,
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.submitting,
        DataUpdateStatus.submitted,
      ]);
      expect(dataUpdateRepository.submitCalls, 1);
    },
  );

  test(
    '7. SubmitDataUpdateEvent 422 preserves all fieldErrors and computes earliest firstErrorStep',
    () async {
      dataUpdateRepository.onSubmit = (_) async => const Left(
        ValidationFailure(
          'Data belum valid',
          statusCode: 422,
          fieldErrors: {
            'nik': ['NIK sudah terdaftar'],
            'domicile_postal_code': ['Kode pos wajib 5 digit'],
          },
        ),
      );

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(SubmitDataUpdateEvent(_sampleParams()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.submitting,
        DataUpdateStatus.failure,
      ]);
      final failureState = emitted.last;
      expect(failureState.fieldErrors, {
        'nik': ['NIK sudah terdaftar'],
        'domicile_postal_code': ['Kode pos wajib 5 digit'],
      });
      expect(failureState.firstErrorStep, 1);
      expect(failureState.errorMessage, 'Data belum valid');
    },
  );

  test(
    '8. SubmitDataUpdateEvent success emits submitting then submitted with updatedUser',
    () async {
      const updatedUser = UserEntity(
        id: 77,
        name: 'Agus Sunandar',
        role: 'officer',
        needsDataUpdate: false,
        isDataUpdated: true,
        completionPercentage: 100,
      );
      dataUpdateRepository.onSubmit = (_) async => const Right(updatedUser);

      final emitted = <DataUpdateState>[];
      final sub = bloc.stream.listen(emitted.add);
      addTearDown(sub.cancel);

      bloc.add(SubmitDataUpdateEvent(_sampleParams()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(emitted.map((s) => s.status), [
        DataUpdateStatus.submitting,
        DataUpdateStatus.submitted,
      ]);
      expect(emitted.last.updatedUser, updatedUser);
      expect(emitted.last.fieldErrors, isEmpty);
      expect(emitted.last.errorMessage, isNull);
      expect(emitted.last.submissionSeq, 1);
    },
  );

  test(
    'ClearScannedKtpEvent and ClearFieldErrorEvent clear targeted state cleanly',
    () async {
      authRepository.onScanKtp = (_) async => const Right(
        KtpOcrEntity(nik: '3204051234560001', name: 'AGUS'),
      );
      bloc.add(ScanKtpForDataUpdateEvent(File('/tmp/ktp.jpg')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.ocrResult, isNotNull);

      bloc.add(const ClearScannedKtpEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.ocrResult, isNull);
      expect(bloc.state.ocrPhotoPath, isNull);

      dataUpdateRepository.onSubmit = (_) async => const Left(
        ValidationFailure(
          'Validasi gagal',
          statusCode: 422,
          fieldErrors: {
            'nik': ['NIK invalid'],
            'email': ['Email invalid'],
          },
        ),
      );
      bloc.add(SubmitDataUpdateEvent(_sampleParams()));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.firstErrorStep, 1);

      bloc.add(const ClearFieldErrorEvent('nik'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.fieldErrors, {
        'email': ['Email invalid'],
      });
      expect(bloc.state.firstErrorStep, 2);
    },
  );

  test('close() cancels pending profile and submit requests', () async {
    await bloc.close();
    expect(dataUpdateRepository.cancelCalls, 2);
  });

  test('firstErrorStep maps all step field groups accurately', () {
    expect(const DataUpdateState().firstErrorStep, isNull);
    expect(
      const DataUpdateState(
        fieldErrors: {
          'ktp_photo': ['Wajib'],
          'declaration_accepted': ['Wajib'],
        },
      ).firstErrorStep,
      0,
    );
    expect(
      const DataUpdateState(
        fieldErrors: {
          'member_category_id': ['Wajib'],
          'declaration_accepted': ['Wajib'],
        },
      ).firstErrorStep,
      4,
    );
    expect(
      const DataUpdateState(
        fieldErrors: {
          'declaration_accepted': ['Wajib'],
        },
      ).firstErrorStep,
      5,
    );
  });

  test('di.init registers DataUpdateBloc as a factory', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await di.sl.reset();
    addTearDown(di.sl.reset);

    await di.init();

    expect(di.sl.isRegistered<DataUpdateBloc>(), isTrue);
    final first = di.sl<DataUpdateBloc>();
    final second = di.sl<DataUpdateBloc>();
    expect(first, isNot(same(second)));
    await first.close();
    await second.close();
  });

  test(
    '13. ScanKtpForDataUpdateEvent clears prior ocrResult when a new scan fails',
    () async {
      final photoA = File('/tmp/ktp_a.jpg');
      final photoB = File('/tmp/ktp_b.jpg');
      const ocrEntity = KtpOcrEntity(
        nik: '3204051234560001',
        name: 'AGUS SUNANDAR',
      );
      authRepository.onScanKtp = (file) async {
        if (file.path == photoA.path) return const Right(ocrEntity);
        return const Left(NetworkFailure('Koneksi terputus'));
      };

      bloc.add(ScanKtpForDataUpdateEvent(photoA));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.ocrResult, ocrEntity);
      expect(bloc.state.ocrPhotoPath, photoA.path);

      bloc.add(ScanKtpForDataUpdateEvent(photoB));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.status, DataUpdateStatus.failure);
      expect(bloc.state.ocrResult, isNull);
      expect(bloc.state.ocrPhotoPath, isNull);
    },
  );
}
