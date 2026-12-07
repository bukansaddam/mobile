import 'dart:async';
import 'dart:io';

import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/domain/entities/ktp_ocr_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/auth/presentation/widgets/ektp_scan_step.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_option_entity.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_profile_entity.dart';
import 'package:akar/features/linmas/data_update/presentation/bloc/data_update_bloc/data_update_bloc.dart';
import 'package:akar/features/linmas/data_update/presentation/pages/data_update_screen.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/repositories/jaga_tanah_repository.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_regions_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/models/jaga_tanah_reverse_geocoder.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

class _ControllableDataUpdateBloc extends Fake implements DataUpdateBloc {
  _ControllableDataUpdateBloc(this._state, {this.handleEvent});

  DataUpdateState _state;
  final _controller = StreamController<DataUpdateState>.broadcast();
  final List<DataUpdateEvent> events = [];
  void Function(DataUpdateEvent event, _ControllableDataUpdateBloc bloc)?
  handleEvent;

  @override
  DataUpdateState get state => _state;

  @override
  Stream<DataUpdateState> get stream => _controller.stream;

  @override
  bool get isClosed => _controller.isClosed;

  void emitState(DataUpdateState nextState) {
    _state = nextState;
    if (!_controller.isClosed) {
      _controller.add(nextState);
    }
  }

  @override
  void add(DataUpdateEvent event) {
    events.add(event);
    if (event is ClearFieldErrorEvent &&
        _state.fieldErrors.containsKey(event.fieldKey)) {
      final next = Map<String, List<String>>.from(_state.fieldErrors)
        ..remove(event.fieldKey);
      emitState(_state.copyWith(fieldErrors: next));
    }
    handleEvent?.call(event, this);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

class _RecordingAuthBloc extends Fake implements AuthBloc {
  _RecordingAuthBloc(this._state);

  AuthState _state;
  final _controller = StreamController<AuthState>.broadcast();
  final List<AuthEvent> events = [];

  @override
  AuthState get state => _state;

  @override
  Stream<AuthState> get stream => _controller.stream;

  @override
  bool get isClosed => _controller.isClosed;

  @override
  void add(AuthEvent event) {
    events.add(event);
    if (event is UpdateAuthUserEvent && _state is AuthAuthenticated) {
      _state = (_state as AuthAuthenticated).copyWith(user: event.user);
      if (!_controller.isClosed) {
        _controller.add(_state);
      }
    }
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

class _RecordingTrackingBloc extends Fake implements TrackingBloc {
  final TrackingState _state = const TrackingState();
  final _controller = StreamController<TrackingState>.broadcast();
  final List<TrackingEvent> events = [];

  @override
  TrackingState get state => _state;

  @override
  Stream<TrackingState> get stream => _controller.stream;

  @override
  bool get isClosed => _controller.isClosed;

  @override
  void add(TrackingEvent event) {
    events.add(event);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

class _FakeJagaTanahRepository extends Fake implements JagaTanahRepository {
  _FakeJagaTanahRepository({this.failProvinces = false});

  final bool failProvinces;

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getProvinces({
    bool forceRefresh = false,
  }) async => failProvinces
      ? const Left(NetworkFailure('Server wilayah sibuk'))
      : const Right([
          JagaTanahRegionEntity(id: '12', name: 'JAWA BARAT'),
          JagaTanahRegionEntity(id: '13', name: 'JAWA TENGAH'),
        ]);

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getRegencies(
    String provinceId, {
    bool forceRefresh = false,
  }) async => const Right([
    JagaTanahRegionEntity(id: '182', name: 'KABUPATEN BANDUNG'),
  ]);

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getDistricts(
    String regencyId, {
    bool forceRefresh = false,
  }) async => const Right([
    JagaTanahRegionEntity(id: '2401', name: 'CICALENGKA'),
  ]);

  @override
  Future<Either<Failure, List<JagaTanahRegionEntity>>> getVillages(
    String districtId, {
    bool forceRefresh = false,
  }) async => const Right([
    JagaTanahRegionEntity(id: '31042', name: 'CICALENGKA KULON'),
  ]);
}

const _officerNeedingUpdate = UserEntity(
  id: 250420,
  name: 'Agus Sunandar',
  email: 'agus@example.test',
  phoneNumber: '081234567890',
  nik: '3204051708900001',
  role: 'officer',
  needsDataUpdate: true,
  isDataUpdated: false,
  isInitialQuizCompleted: true,
);

const _prefilledProfile = DataUpdateProfileEntity(
  requiresDataUpdate: true,
  needsDataUpdate: true,
  isDataUpdated: false,
  ktpPhotoRequired: true,
  profilePicRequired: true,
  coordinatesRequired: true,
  isCoordinateDummy: true,
  canUpdatePosition: true,
  noticeMessage: 'Mohon perbarui data identitas dan domisili Anda.',
  declarationText:
      'Saya menyatakan bahwa seluruh data dan dokumen adalah benar.',
  genderOptions: DataUpdateOptionEntity.defaultGenderOptions,
  religionOptions: DataUpdateOptionEntity.defaultReligionOptions,
  nik: '3204051708900001',
  name: 'Agus Sunandar',
  birthDate: '1990-08-17',
  gender: 'm',
  genderLabel: 'Laki-laki',
  religion: 'islam',
  religionLabel: 'Islam',
  address: 'Jl. Raya Cicalengka No. 12',
  phoneNumber: '081234567890',
  email: 'agus@example.test',
  existingKtpPhotoUrl: 'https://example.test/ktp.webp',
  existingProfilePicUrl: 'https://example.test/profile.webp',
);

const _fullPrefilledProfile = DataUpdateProfileEntity(
  requiresDataUpdate: true,
  needsDataUpdate: true,
  isDataUpdated: false,
  ktpPhotoRequired: true,
  profilePicRequired: true,
  coordinatesRequired: false,
  isCoordinateDummy: false,
  canUpdatePosition: true,
  genderOptions: DataUpdateOptionEntity.defaultGenderOptions,
  religionOptions: DataUpdateOptionEntity.defaultReligionOptions,
  nik: '3204051708900001',
  name: 'Agus Sunandar',
  birthDate: '1990-08-17',
  gender: 'm',
  genderLabel: 'Laki-laki',
  religion: 'islam',
  religionLabel: 'Islam',
  address: 'Jl. Raya Cicalengka No. 12',
  phoneNumber: '081234567890',
  email: 'agus@example.test',
  existingKtpPhotoUrl: 'https://example.test/ktp.webp',
  existingProfilePicUrl: 'https://example.test/profile.webp',
  provinceId: '12',
  provinceName: 'JAWA BARAT',
  regencyId: '182',
  regencyName: 'KABUPATEN BANDUNG',
  districtId: '2401',
  districtName: 'CICALENGKA',
  villageId: '31042',
  villageName: 'CICALENGKA KULON',
  latitude: -6.985412,
  longitude: 107.834219,
  position: 'SATLINMAS',
);

Future<void> _pumpScreen(
  WidgetTester tester, {
  required _ControllableDataUpdateBloc dataUpdateBloc,
  required _RecordingAuthBloc authBloc,
  required _RecordingTrackingBloc trackingBloc,
  Future<File?> Function(ImageSource source)? ktpPhotoPickerOverride,
  Future<File?> Function(ImageSource source)? profilePhotoPickerOverride,
  Future<File?> Function(File sourceFile)? profilePhotoCropperOverride,
  Future<LatLng?> Function()? gpsPositionOverride,
  Future<JagaTanahAdminAddress> Function(LatLng position)?
  reverseGeocoderOverride,
  GetJagaTanahRegionsUsecase? regionsUsecaseOverride,
  ThemeData? theme,
  Size size = const Size(412, 915),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<DataUpdateBloc>.value(value: dataUpdateBloc),
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<TrackingBloc>.value(value: trackingBloc),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: DataUpdateScreen(
            ktpPhotoPickerOverride: ktpPhotoPickerOverride,
            profilePhotoPickerOverride: profilePhotoPickerOverride,
            profilePhotoCropperOverride: profilePhotoCropperOverride,
            gpsPositionOverride: gpsPositionOverride,
            reverseGeocoderOverride: reverseGeocoderOverride,
            regionsUsecaseOverride: regionsUsecaseOverride,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _advanceFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late _ControllableDataUpdateBloc dataUpdateBloc;
  late _RecordingAuthBloc authBloc;
  late _RecordingTrackingBloc trackingBloc;

  setUp(() {
    authBloc = _RecordingAuthBloc(
      const AuthAuthenticated(user: _officerNeedingUpdate, token: 'tok'),
    );
    trackingBloc = _RecordingTrackingBloc();
  });

  tearDown(() async {
    await dataUpdateBloc.close();
    await authBloc.close();
    await trackingBloc.close();
  });

  testWidgets(
    '1. Shows loading indicator on loadingProfile, shows LoadError + Retry + Keluar on loadError',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(status: DataUpdateStatus.loadingProfile),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      dataUpdateBloc.emitState(
        const DataUpdateState(
          status: DataUpdateStatus.loadError,
          errorMessage: 'Koneksi ke server bermasalah',
        ),
      );
      await _advanceFrames(tester);

      expect(find.text('Koneksi ke server bermasalah'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        dataUpdateBloc.events.whereType<LoadDataUpdateProfileEvent>(),
        hasLength(1),
      );

      await tester.tap(find.text('Keluar'));
      await _advanceFrames(tester);
      expect(find.text('Keluar dari Akun?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '2. Auto-unlocks (dispatches StartTrackingEvent + UpdateAuthUserEvent) on alreadyCompleted',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(status: DataUpdateStatus.loadingProfile),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      dataUpdateBloc.emitState(
        const DataUpdateState(
          status: DataUpdateStatus.alreadyCompleted,
          profile: DataUpdateProfileEntity(
            requiresDataUpdate: false,
            needsDataUpdate: false,
            isDataUpdated: true,
            completionPercentage: 100,
          ),
        ),
      );
      await _advanceFrames(tester);

      expect(trackingBloc.events.whereType<StartTrackingEvent>(), hasLength(1));
      final authUpdates =
          authBloc.events.whereType<UpdateAuthUserEvent>().toList();
      expect(authUpdates, hasLength(1));
      expect(authUpdates.first.user.requiresDataUpdate, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '3. Step 1 renders both e-KTP & Foto Profil without overflow and OCR completion stays on Step 1 while Foto Profil is missing',
    (tester) async {
      final ocrCompleter = Completer<void>();
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: DataUpdateProfileEntity(
            requiresDataUpdate: true,
            ktpPhotoRequired: true,
            profilePicRequired: true,
          ),
        ),
        handleEvent: (event, bloc) {
          if (event is ScanKtpForDataUpdateEvent) {
            bloc.emitState(
              bloc.state.copyWith(status: DataUpdateStatus.scanningKtp),
            );
            ocrCompleter.future.then((_) {
              bloc.emitState(
                bloc.state.copyWith(
                  status: DataUpdateStatus.ready,
                  ocrPhotoPath: event.photo.path,
                  ocrResult: const KtpOcrEntity(
                    nik: '3204051708900001',
                    name: 'AGUS SUNANDAR',
                    gender: 'm',
                    religion: 'islam',
                    address: 'JL. RAYA CICALENGKA NO. 12',
                  ),
                ),
              );
            });
          }
        },
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        ktpPhotoPickerOverride: (_) async => File('ktp_dummy.jpg'),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.byType(EktpPreviewCard), findsOneWidget);
      expect(find.textContaining('Foto Profil'), findsWidgets);
      expect(find.text('Pilih Foto Profil'), findsOneWidget);
      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Ambil Foto e-KTP'));
      await _advanceFrames(tester);
      await tester.tap(find.text('Pilih dari Galeri'));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Memindai data e-KTP...'), findsOneWidget);

      ocrCompleter.complete();
      await _advanceFrames(tester);

      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(find.text('Dokumen & Foto'), findsOneWidget);
      expect(find.text('Identitas Pribadi'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '4. Full 6-step navigation with gender/religion, GPS regions, and Step 5 dropdown selection',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _prefilledProfile,
        ),
      );
      final regionsUsecase = GetJagaTanahRegionsUsecase(
        _FakeJagaTanahRepository(),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        gpsPositionOverride: () async => const LatLng(-6.985412, 107.834219),
        reverseGeocoderOverride: (_) async => (
          province: 'Jawa Barat',
          regency: 'Kabupaten Bandung',
          district: 'Cicalengka',
          village: 'Cicalengka Kulon',
          landmarkAddress: 'Kp. Sukamaju RT 03 RW 05 No. 18',
          postalCode: '40395',
        ),
        regionsUsecaseOverride: regionsUsecase,
      );

      // Step 1 -> Step 2
      expect(find.text('Step 1 of 6'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      // Step 2: no Tempat Lahir; has Jenis Kelamin, Agama, Alamat Lengkap
      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('3204051708900001'), findsOneWidget);
      expect(find.text('Tempat Lahir'), findsNothing);
      expect(find.text('Jenis Kelamin'), findsOneWidget);
      expect(find.textContaining('Agama', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('Alamat Lengkap', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      // Step 3 -> Step 4
      expect(find.text('Step 3 of 6'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      // Step 4 auto-detects GPS once + populates regions & fresh coordinates
      expect(find.text('Step 4 of 6'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('JAWA BARAT'), findsOneWidget);
      expect(find.text('KABUPATEN BANDUNG'), findsOneWidget);
      expect(find.text('CICALENGKA'), findsOneWidget);
      expect(find.text('CICALENGKA KULON'), findsOneWidget);
      expect(find.text('Kode Pos'), findsNothing);
      expect(find.textContaining('-6.98541'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      // Step 5 dropdown selection
      expect(find.text('Step 5 of 6'), findsOneWidget);
      final dropdown = find.byType(DropdownButtonFormField<String>);
      expect(dropdown, findsOneWidget);
      await tester.tap(dropdown);
      await _advanceFrames(tester);
      await tester.tap(find.text('SATGASLINMAS').last);
      await _advanceFrames(tester);

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      // Step 6 review
      expect(find.text('Step 6 of 6'), findsOneWidget);
      expect(find.text('Review & Konfirmasi'), findsOneWidget);
      expect(find.text('SATGASLINMAS'), findsOneWidget);
      expect(find.text('Laki-laki'), findsOneWidget);
      expect(find.text('Islam'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '5. Step 6 disables Simpan & Konfirmasi until declaration checkbox is checked and dispatches canonical SubmitDataUpdateParams',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 6 of 6'), findsOneWidget);
      final submitButtonBefore = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Simpan & Konfirmasi'),
      );
      expect(submitButtonBefore.onPressed, isNull);

      final checkboxFinder = find.byType(Checkbox);
      await tester.ensureVisible(checkboxFinder);
      await tester.tap(checkboxFinder);
      await tester.pump(const Duration(milliseconds: 50));

      final submitButtonAfter = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Simpan & Konfirmasi'),
      );
      expect(submitButtonAfter.onPressed, isNotNull);

      await tester.tap(find.text('Simpan & Konfirmasi'));
      await tester.pump(const Duration(milliseconds: 50));

      final submitEvents =
          dataUpdateBloc.events.whereType<SubmitDataUpdateEvent>().toList();
      expect(submitEvents, hasLength(1));
      final params = submitEvents.first.params;
      expect(params.declarationAccepted, isTrue);
      expect(params.gender, 'm');
      expect(params.religion, 'islam');
      expect(params.provinceId, '12');
      expect(params.villageId, '31042');
      expect(params.position, 'SATLINMAS');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '6. 422 failure with nik & latitude jumps wizard to Step 2 and clears nik inline error without jumping',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }
      expect(find.text('Step 6 of 6'), findsOneWidget);

      dataUpdateBloc.emitState(
        const DataUpdateState(
          status: DataUpdateStatus.failure,
          profile: _fullPrefilledProfile,
          errorMessage: 'Validasi gagal.',
          fieldErrors: {
            'nik': ['NIK sudah digunakan oleh petugas lain'],
            'latitude': ['Koordinat lokasi wajib diperbarui'],
          },
        ),
      );
      await _advanceFrames(tester);

      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('Identitas Pribadi'), findsOneWidget);
      expect(find.text('NIK sudah digunakan oleh petugas lain'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, '3204051708900001'),
        '3204051708900002',
      );
      await _advanceFrames(tester);

      expect(
        dataUpdateBloc.events.whereType<ClearFieldErrorEvent>().map(
          (e) => e.fieldKey,
        ),
        contains('nik'),
      );
      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('NIK sudah digunakan oleh petugas lain'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '7. Logout button opens AppDialogs confirmation and dispatches StopTrackingEvent + LogoutEvent',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is AkarSvgIcon && w.name == AkarIconName.logout,
        ),
      );
      await _advanceFrames(tester);

      expect(find.text('Keluar dari Akun?'), findsOneWidget);
      await tester.tap(find.text('Keluar'));
      await _advanceFrames(tester);

      expect(
        trackingBloc.events.whereType<StopTrackingEvent>(),
        isNotEmpty,
      );
      final logoutEvents = authBloc.events.whereType<LogoutEvent>().toList();
      expect(logoutEvents, hasLength(1));
      expect(logoutEvents.first.clearOfflineQueue, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '8. Submitted state opens AppDialogs.showSuccess and tapping Lanjutkan dispatches StartTrackingEvent + UpdateAuthUserEvent',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      const updatedUser = UserEntity(
        id: 250420,
        name: 'Agus Sunandar',
        role: 'officer',
        needsDataUpdate: false,
        isDataUpdated: true,
        completionPercentage: 100,
      );

      dataUpdateBloc.emitState(
        const DataUpdateState(
          status: DataUpdateStatus.submitted,
          profile: _fullPrefilledProfile,
          updatedUser: updatedUser,
        ),
      );
      await _advanceFrames(tester);

      expect(find.text('Pengkinian Data Berhasil'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsOneWidget);

      await tester.tap(find.text('Lanjutkan'));
      await _advanceFrames(tester);

      expect(trackingBloc.events.whereType<StartTrackingEvent>(), hasLength(1));
      final authUpdates =
          authBloc.events.whereType<UpdateAuthUserEvent>().toList();
      expect(authUpdates, hasLength(1));
      expect(authUpdates.first.user, updatedUser);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '9. Step 2 OCR Isi Otomatis fills NIK, name, birthDate, gender (NIK fallback), religion, and address',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: const DataUpdateProfileEntity(
            requiresDataUpdate: true,
            existingKtpPhotoUrl: 'https://example.test/ktp.webp',
            existingProfilePicUrl: 'https://example.test/profile.webp',
          ),
          ocrPhotoPath: 'ktp_scan.jpg',
          ocrResult: KtpOcrEntity(
            // Female birth day 60 (20 + 40) -> derives 'f' (Perempuan) when gender is empty
            nik: '3204056005920099',
            name: 'SITI RAHMAWATI',
            birthDate: DateTime(1992, 5, 20),
            gender: '',
            religion: 'kristen',
            address: 'JL. AHMAD YANI NO. 9',
          ),
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('Scan KTP Berhasil'), findsOneWidget);

      await tester.tap(find.text('Isi Manual'));
      await _advanceFrames(tester);

      expect(find.text('3204056005920099'), findsNothing);
      expect(find.text('Isi Otomatis'), findsOneWidget);

      await tester.tap(find.text('Isi Otomatis'));
      await _advanceFrames(tester);

      expect(find.text('3204056005920099'), findsOneWidget);
      expect(find.text('SITI RAHMAWATI'), findsOneWidget);
      expect(find.text('20/05/1992'), findsOneWidget);
      expect(find.text('Perempuan'), findsOneWidget);
      expect(find.text('Kristen'), findsOneWidget);
      expect(find.text('JL. AHMAD YANI NO. 9'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '10. Step 4 changing parent Provinsi resets child Kabupaten/Kota, Kecamatan, and Desa/Kelurahan',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );
      final regionsUsecase = GetJagaTanahRegionsUsecase(
        _FakeJagaTanahRepository(),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        regionsUsecaseOverride: regionsUsecase,
      );

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 4 of 6'), findsOneWidget);
      expect(find.text('JAWA BARAT'), findsOneWidget);
      expect(find.text('KABUPATEN BANDUNG'), findsOneWidget);
      expect(find.text('CICALENGKA'), findsOneWidget);
      expect(find.text('CICALENGKA KULON'), findsOneWidget);

      await tester.tap(find.text('JAWA BARAT'));
      await _advanceFrames(tester);

      await tester.tap(find.text('JAWA TENGAH'));
      await _advanceFrames(tester);

      expect(find.text('JAWA TENGAH'), findsOneWidget);
      expect(find.text('KABUPATEN BANDUNG'), findsNothing);
      expect(find.text('CICALENGKA'), findsNothing);
      expect(find.text('CICALENGKA KULON'), findsNothing);
      expect(find.text('Pilih kabupaten/kota'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '11. Step 6 Ubah button navigates back to corresponding step',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 6 of 6'), findsOneWidget);
      final ubahButtons = find.widgetWithText(TextButton, 'Ubah');
      expect(ubahButtons, findsNWidgets(5));

      await tester.ensureVisible(ubahButtons.at(2));
      await tester.tap(ubahButtons.at(2));
      await _advanceFrames(tester);

      expect(find.text('Step 3 of 6'), findsOneWidget);
      expect(find.text('Informasi Kontak'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '12. Renders without overflow in dark mode at 320x640 with 2x text scale across steps',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        theme: AppTheme.darkTheme,
        size: const Size(320, 640),
        textScale: 2.0,
      );

      for (var stepIndex = 0; stepIndex < 6; stepIndex++) {
        expect(find.text('Step ${stepIndex + 1} of 6'), findsOneWidget);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Unexpected exception on step ${stepIndex + 1}',
        );
        if (stepIndex < 5) {
          await tester.tap(find.text('Lanjut'));
          await _advanceFrames(tester);
        }
      }
    },
  );

  testWidgets(
    '13. OCR scan failure shows Gagal Memindai e-KTP dialog even when stale fieldErrors exist',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
          fieldErrors: {
            'latitude': ['Koordinat tidak valid'],
          },
        ),
        handleEvent: (event, bloc) {
          if (event is ScanKtpForDataUpdateEvent) {
            bloc.emitState(
              bloc.state.copyWith(status: DataUpdateStatus.scanningKtp),
            );
            bloc.emitState(
              bloc.state.copyWith(
                status: DataUpdateStatus.failure,
                errorMessage: 'Koneksi OCR timeout.',
                isInvalidKtpPhoto: false,
              ),
            );
          }
        },
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        ktpPhotoPickerOverride: (_) async => File('ktp_retry.jpg'),
      );

      await tester.tap(find.text('Ganti Foto e-KTP'));
      await _advanceFrames(tester);
      await tester.tap(find.text('Pilih dari Galeri'));
      await _advanceFrames(tester);

      expect(find.text('Gagal Memindai e-KTP'), findsOneWidget);
      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '14. Step 4 Perbarui dari GPS preserves existing regions when getProvinces fails',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );
      final regionsUsecase = GetJagaTanahRegionsUsecase(
        _FakeJagaTanahRepository(failProvinces: true),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        gpsPositionOverride: () async => const LatLng(-6.985412, 107.834219),
        reverseGeocoderOverride: (_) async => (
          province: 'Jawa Barat',
          regency: 'Kabupaten Bandung',
          district: 'Cicalengka',
          village: 'Cicalengka Kulon',
          landmarkAddress: 'Jl. Baru No. 2',
          postalCode: '40395',
        ),
        regionsUsecaseOverride: regionsUsecase,
      );

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 4 of 6'), findsOneWidget);
      expect(find.text('JAWA BARAT'), findsOneWidget);
      expect(find.text('KABUPATEN BANDUNG'), findsOneWidget);

      await tester.tap(find.text('Perbarui dari GPS'));
      await _advanceFrames(tester);

      expect(find.text('JAWA BARAT'), findsOneWidget);
      expect(find.text('KABUPATEN BANDUNG'), findsOneWidget);
      expect(find.text('CICALENGKA'), findsOneWidget);
      expect(find.text('CICALENGKA KULON'), findsOneWidget);
      expect(
        find.text(
          'Daftar wilayah tidak dapat dimuat. Silakan pilih secara manual.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '15. initState stops TrackingBloc on re-trigger and success dialog blocks system back',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.submitted,
          profile: _fullPrefilledProfile,
          updatedUser: UserEntity(
            id: 250419,
            name: 'SITI AMINAH',
            role: 'officer',
            needsDataUpdate: false,
            isDataUpdated: true,
          ),
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      expect(
        trackingBloc.events.any((e) => e is StopTrackingEvent),
        isTrue,
      );
      expect(find.text('Pengkinian Data Berhasil'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await _advanceFrames(tester);

      expect(find.text('Pengkinian Data Berhasil'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '16. Empty profile fields fall back to AuthAuthenticated user on prefill',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: DataUpdateProfileEntity(
            requiresDataUpdate: true,
            ktpPhotoRequired: false,
            profilePicRequired: false,
            existingKtpPhotoUrl: 'https://example.test/ktp.webp',
            existingProfilePicUrl: 'https://example.test/avatar.webp',
          ),
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('3204051708900001'), findsOneWidget);
      expect(find.text('Agus Sunandar'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '17. Step 3 rejects placeholder @aslinmas.id email domain client-side',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);
      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      expect(find.text('Step 3 of 6'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'agus@example.test'),
        'officer123@aslinmas.id',
      );
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      expect(find.text('Step 3 of 6'), findsOneWidget);
      expect(
        find.text('Gunakan email aktif pribadi (bukan domain @aslinmas.id)'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '18. Step 4 blocks Lanjut when coordinatesRequired/isCoordinateDummy is true until fresh GPS is captured',
    (tester) async {
      var allowGps = false;
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: DataUpdateProfileEntity(
            requiresDataUpdate: true,
            ktpPhotoRequired: false,
            profilePicRequired: false,
            coordinatesRequired: true,
            isCoordinateDummy: true,
            canUpdatePosition: true,
            nik: '3204051708900001',
            name: 'Agus Sunandar',
            birthDate: '1990-08-17',
            gender: 'm',
            religion: 'islam',
            address: 'Jl. Raya Cicalengka No. 12',
            phoneNumber: '081234567890',
            email: 'agus@example.test',
            provinceId: '12',
            provinceName: 'JAWA BARAT',
            regencyId: '182',
            regencyName: 'KABUPATEN BANDUNG',
            districtId: '2401',
            districtName: 'CICALENGKA',
            villageId: '31042',
            villageName: 'CICALENGKA KULON',
            latitude: -6.2372034,
            longitude: 106.8569607,
            position: 'SATLINMAS',
          ),
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        gpsPositionOverride: () async =>
            allowGps ? const LatLng(-6.985412, 107.834219) : null,
        reverseGeocoderOverride: (_) async => (
          province: 'Jawa Barat',
          regency: 'Kabupaten Bandung',
          district: 'Cicalengka',
          village: 'Cicalengka Kulon',
          landmarkAddress: null,
          postalCode: null,
        ),
        regionsUsecaseOverride: GetJagaTanahRegionsUsecase(
          _FakeJagaTanahRepository(),
        ),
      );

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 4 of 6'), findsOneWidget);

      // Try proceeding without fresh GPS -> blocked
      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      expect(find.text('Step 4 of 6'), findsOneWidget);
      expect(
        find.text(
          'Koordinat lokasi wajib diperbarui dari GPS terlebih dahulu.',
        ),
        findsWidgets,
      );

      // Now enable GPS and tap Perbarui dari GPS -> succeeds
      allowGps = true;
      await tester.tap(find.text('Perbarui dari GPS'));
      await _advanceFrames(tester);

      expect(find.textContaining('-6.98541'), findsOneWidget);

      // Dismiss warning snackbar before tapping bottom Lanjut button
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);

      expect(find.text('Step 5 of 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '19. Step 5 locks dropdown for Simpatisan (canUpdatePosition: false) and submits existing position unchanged',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: DataUpdateProfileEntity(
            requiresDataUpdate: true,
            ktpPhotoRequired: false,
            profilePicRequired: false,
            coordinatesRequired: false,
            isCoordinateDummy: false,
            canUpdatePosition: false,
            nik: '3204051708900001',
            name: 'Agus Sunandar',
            birthDate: '1990-08-17',
            gender: 'm',
            religion: 'islam',
            address: 'Jl. Raya Cicalengka No. 12',
            phoneNumber: '081234567890',
            email: 'agus@example.test',
            provinceId: '12',
            provinceName: 'JAWA BARAT',
            regencyId: '182',
            regencyName: 'KABUPATEN BANDUNG',
            districtId: '2401',
            districtName: 'CICALENGKA',
            villageId: '31042',
            villageName: 'CICALENGKA KULON',
            latitude: -6.985412,
            longitude: 107.834219,
            position: 'SIMPATISAN',
          ),
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 5 of 6'), findsOneWidget);
      expect(
        find.textContaining('Jabatan Simpatisan tidak dapat diubah'),
        findsOneWidget,
      );
      expect(find.text('SIMPATISAN'), findsOneWidget);

      // Proceeds directly to Step 6 without editing locked dropdown
      await tester.tap(find.text('Lanjut'));
      await _advanceFrames(tester);
      expect(find.text('Step 6 of 6'), findsOneWidget);

      final checkboxFinder = find.byType(Checkbox);
      await tester.ensureVisible(checkboxFinder);
      await tester.tap(checkboxFinder);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Simpan & Konfirmasi'));
      await tester.pump(const Duration(milliseconds: 50));

      final submitEvents =
          dataUpdateBloc.events.whereType<SubmitDataUpdateEvent>().toList();
      expect(submitEvents, hasLength(1));
      expect(submitEvents.first.params.position, 'SIMPATISAN');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '20. Step 5 safely displays legacy position value outside the 5 standard options',
    (tester) async {
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: DataUpdateProfileEntity(
            requiresDataUpdate: true,
            ktpPhotoRequired: false,
            profilePicRequired: false,
            coordinatesRequired: false,
            canUpdatePosition: true,
            nik: '3204051708900001',
            name: 'Agus Sunandar',
            birthDate: '1990-08-17',
            gender: 'm',
            religion: 'islam',
            address: 'Jl. Raya Cicalengka No. 12',
            phoneNumber: '081234567890',
            email: 'agus@example.test',
            provinceId: '12',
            provinceName: 'JAWA BARAT',
            regencyId: '182',
            regencyName: 'KABUPATEN BANDUNG',
            districtId: '2401',
            districtName: 'CICALENGKA',
            villageId: '31042',
            villageName: 'CICALENGKA KULON',
            latitude: -6.985412,
            longitude: 107.834219,
            position: 'Komandan Regu',
          ),
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
      );

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }

      expect(find.text('Step 5 of 6'), findsOneWidget);
      expect(find.text('Komandan Regu'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    '21. Step 1 shows Edit (crop) button after picking profile photo and updates cropped file',
    (tester) async {
      File? lastCroppedSource;
      dataUpdateBloc = _ControllableDataUpdateBloc(
        const DataUpdateState(
          status: DataUpdateStatus.ready,
          profile: _fullPrefilledProfile,
        ),
      );

      await _pumpScreen(
        tester,
        dataUpdateBloc: dataUpdateBloc,
        authBloc: authBloc,
        trackingBloc: trackingBloc,
        profilePhotoPickerOverride: (_) async => File('profile_raw.jpg'),
        profilePhotoCropperOverride: (source) async {
          lastCroppedSource = source;
          return File('profile_edited.jpg');
        },
      );

      // Before selecting a new local photo, edit icon is hidden
      expect(find.byTooltip('Edit foto profil'), findsNothing);

      final pickButton = find.text('Ganti Foto Profil');
      await tester.ensureVisible(pickButton);
      await tester.tap(pickButton);
      await _advanceFrames(tester);

      await tester.tap(find.text('Pilih dari Galeri'));
      await _advanceFrames(tester);

      expect(find.text('Foto Profil Baru Dipilih'), findsOneWidget);
      final editIcon = find.byTooltip('Edit foto profil');
      expect(editIcon, findsOneWidget);

      await tester.ensureVisible(editIcon);
      await tester.tap(editIcon);
      await _advanceFrames(tester);

      expect(lastCroppedSource?.path, 'profile_raw.jpg');

      // Proceed to Step 6 and verify submitted profilePic is the edited file
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('Lanjut'));
        await _advanceFrames(tester);
      }
      final checkboxFinder = find.byType(Checkbox);
      await tester.ensureVisible(checkboxFinder);
      await tester.tap(checkboxFinder);
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.text('Simpan & Konfirmasi'));
      await tester.pump(const Duration(milliseconds: 50));

      final submitEvents =
          dataUpdateBloc.events.whereType<SubmitDataUpdateEvent>().toList();
      expect(submitEvents, hasLength(1));
      expect(submitEvents.first.params.profilePic?.path, 'profile_edited.jpg');
      expect(tester.takeException(), isNull);
    },
  );
}
