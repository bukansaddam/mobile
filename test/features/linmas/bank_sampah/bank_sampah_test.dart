import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/core/constants/bank_sampah_constants.dart';
import 'package:akar/features/linmas/bank_sampah/data/datasources/bank_sampah_remote_datasource.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_location_model.dart';
import 'package:akar/features/linmas/bank_sampah/data/models/bank_sampah_report_model.dart';
import 'package:akar/features/linmas/bank_sampah/data/repositories/bank_sampah_repository_impl.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/add_bank_sampah_location_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/add_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/delete_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/get_bank_sampah_locations_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/get_bank_sampah_reports_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/update_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/pages/add_bank_sampah_report_screen.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/pages/bank_sampah_list_screen.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/widgets/bank_sampah_detail_sheet.dart';

class _FakeDioAdapter implements HttpClientAdapter {
  _FakeDioAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => onFetch(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

class _FakeAuthBloc extends Fake implements AuthBloc {
  @override
  AuthState get state => const AuthInitial();

  @override
  Stream<AuthState> get stream => const Stream.empty();
}

class FakeBankSampahRemoteDataSource implements BankSampahRemoteDataSource {
  BankSampahMyDepositsResponseModel? response;
  List<BankSampahLocationModel>? mapLocations;
  bool shouldThrow = false;
  Object? customError;

  int updateCallCount = 0;
  int deleteCallCount = 0;
  int? lastUpdatedId;
  File? lastUpdatedPhoto;
  int? lastDeletedId;
  Completer<void>? updateGate;
  Completer<void>? deleteGate;

  @override
  Future<BankSampahMyDepositsResponseModel> getMyDeposits({
    int? page,
    int? perPage,
    String? sortBy,
    String? sortDirection,
    int? bankId,
    String? wasteType,
  }) async {
    if (shouldThrow) {
      throw customError ?? Exception('Server error');
    }
    return response ??
        const BankSampahMyDepositsResponseModel(
          success: true,
          data: [],
          summary: BankSampahSummaryModel(),
        );
  }

  @override
  Future<List<BankSampahLocationModel>> getBankSampahMap() async {
    if (shouldThrow) {
      throw customError ?? Exception('Server error');
    }
    return mapLocations ?? [];
  }

  @override
  Future<BankSampahReportModel> addDeposit({
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    if (shouldThrow) {
      throw customError ?? Exception('Server error');
    }
    return BankSampahReportModel(
      id: '362416',
      bankSampahId: bankId.toString(),
      bankSampahNama: 'Bank Sampah $bankId',
      jenisSampah: wasteType,
      beratKg: weightKg,
      nilaiRupiah: weightKg * 5000,
      catatan: notes ?? '',
      createdAt: DateTime.tryParse(reportDate) ?? DateTime.now(),
    );
  }

  @override
  Future<BankSampahReportModel> updateDeposit({
    required int id,
    required int bankId,
    required String wasteType,
    required double weightKg,
    required String reportDate,
    String? notes,
    File? photo,
    bool skipMediaPreparation = false,
  }) async {
    updateCallCount++;
    lastUpdatedId = id;
    lastUpdatedPhoto = photo;
    if (updateGate != null) {
      await updateGate!.future;
    }
    if (shouldThrow) {
      throw customError ?? Exception('Server error');
    }
    return BankSampahReportModel(
      id: id.toString(),
      bankSampahId: bankId.toString(),
      bankSampahNama: 'BS JALAK GREEN COLLECTION',
      jenisSampah: wasteType,
      beratKg: weightKg,
      nilaiRupiah: weightKg * 5000,
      status: 'pending',
      statusLabel: 'Menunggu Verifikasi',
      catatan: notes ?? '',
      createdAt: DateTime.tryParse(reportDate) ?? DateTime.now(),
    );
  }

  @override
  Future<void> deleteDeposit(int id) async {
    deleteCallCount++;
    lastDeletedId = id;
    if (deleteGate != null) {
      await deleteGate!.future;
    }
    if (shouldThrow) {
      throw customError ?? Exception('Server error');
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBankSampahRemoteDataSource remoteDataSource;
  late BankSampahRepositoryImpl repository;
  late GetBankSampahReportsUsecase getReportsUsecase;
  late AddBankSampahReportUsecase addReportUsecase;
  late UpdateBankSampahReportUsecase updateReportUsecase;
  late DeleteBankSampahReportUsecase deleteReportUsecase;
  late GetBankSampahLocationsUsecase getLocationsUsecase;
  late AddBankSampahLocationUsecase addLocationUsecase;
  late BankSampahBloc bloc;

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  final initialReport = BankSampahReportModel(
    id: '362415',
    bankSampahId: '7690',
    bankSampahNama: 'BS JALAK GREEN COLLECTION',
    jenisSampah: 'Organik',
    beratKg: 10.0,
    nilaiRupiah: 50000.0,
    status: 'pending',
    statusLabel: 'Menunggu Verifikasi',
    catatan: 'Sampah awal',
    createdAt: DateTime(2026, 9, 20),
  );

  const initialLocation = BankSampahLocationModel(
    id: '7690',
    nama: 'BS JALAK GREEN COLLECTION',
    alamat: 'Cipinang Besar Selatan',
    latitude: -6.2297588,
    longitude: 106.8831983,
  );

  setUp(() {
    remoteDataSource = FakeBankSampahRemoteDataSource();
    remoteDataSource.response = BankSampahMyDepositsResponseModel(
      success: true,
      data: [initialReport],
      summary: const BankSampahSummaryModel(
        totalKg: 10.0,
        totalPendapatan: 50000.0,
        totalSetoran: 1,
      ),
    );
    remoteDataSource.mapLocations = [initialLocation];

    repository = BankSampahRepositoryImpl(remoteDataSource: remoteDataSource);

    getReportsUsecase = GetBankSampahReportsUsecase(repository);
    addReportUsecase = AddBankSampahReportUsecase(repository);
    updateReportUsecase = UpdateBankSampahReportUsecase(repository);
    deleteReportUsecase = DeleteBankSampahReportUsecase(repository);
    getLocationsUsecase = GetBankSampahLocationsUsecase(repository);
    addLocationUsecase = AddBankSampahLocationUsecase(repository);

    bloc = BankSampahBloc(
      getReportsUsecase: getReportsUsecase,
      addReportUsecase: addReportUsecase,
      updateReportUsecase: updateReportUsecase,
      deleteReportUsecase: deleteReportUsecase,
      getLocationsUsecase: getLocationsUsecase,
      addLocationUsecase: addLocationUsecase,
    );
  });

  tearDown(() {
    bloc.close();
  });

  group('API Model Parsing Tests', () {
    test('parses live backend JSON response correctly', () {
      final json = {
        "success": true,
        "data": [
          {
            "id": 362415,
            "reportDate": "2026-09-13",
            "time": "09:27",
            "status": "verified",
            "statusLabel": "Terverifikasi",
            "weight": 38.9,
            "weight_kg": 38.9,
            "value": 194500,
            "total_pendapatan": 194500,
            "photo": null,
            "photo_path": null,
            "photo_url": null,
            "photoUrl": null,
            "notes": "Kardus bersih",
            "member": {
              "id": 171948,
              "name": "Siti Rahmawati",
              "villageId": 25695,
              "village": "Tebet Timur",
            },
            "bank": {
              "id": 8692,
              "name": "Bank Sampah Jaya Sungai Gampa",
              "region": "Sungai Gampa",
            },
            "wasteType": {"id": 11, "name": "Organik"},
          },
        ],
        "summary": {
          "total_kg": 38.9,
          "total_pendapatan": 194500,
          "total_setoran": 1,
          "verified_kg": 38.9,
          "verified_pendapatan": 194500,
          "pending_kg": 0,
          "pending_pendapatan": 0,
          "conversion_price_per_kg": 5000,
        },
        "meta": {"total": 1, "current_page": 1, "per_page": 20, "last_page": 1},
        "message": "OK",
      };

      final responseModel = BankSampahMyDepositsResponseModel.fromJson(json);

      expect(responseModel.success, true);
      expect(responseModel.data.length, 1);

      final item = responseModel.data.first;
      expect(item.id, '362415');
      expect(item.bankSampahId, '8692');
      expect(item.bankSampahNama, 'Bank Sampah Jaya Sungai Gampa');
      expect(item.bankSampahRegion, 'Sungai Gampa');
      expect(item.jenisSampah, 'Organik');
      expect(item.beratKg, 38.9);
      expect(item.nilaiRupiah, 194500.0);
      expect(item.status, 'verified');
      expect(item.statusLabel, 'Terverifikasi');
      expect(item.catatan, 'Kardus bersih');
      expect(item.createdAt.year, 2026);
      expect(item.createdAt.month, 9);
      expect(item.createdAt.day, 13);
      expect(item.createdAt.hour, 9);
      expect(item.createdAt.minute, 27);

      final summary = responseModel.summary;
      expect(summary?.totalKg, 38.9);
      expect(summary?.totalPendapatan, 194500);
      expect(summary?.totalSetoran, 1);

      final domain = responseModel.toDomain();
      expect(domain.reports.length, 1);
      expect(
        domain.reports.first.bankSampahNama,
        'Bank Sampah Jaya Sungai Gampa',
      );
      expect(domain.summary?.totalKg, 38.9);
    });

    test('formats relative photo path with /storage/ correctly', () {
      final jsonWithRelativePhoto = {
        "id": 101,
        "reportDate": "2026-09-23",
        "weight": 5.0,
        "photo": "deposits/sample_image.jpg",
        "bank": {"id": 1, "name": "Bank 1"},
        "wasteType": {"name": "Organik"},
      };
      final model = BankSampahReportModel.fromJson(jsonWithRelativePhoto);
      expect(model.fotoUrl, contains('/storage/deposits/sample_image.jpg'));

      final entity = model.toDomain();
      expect(
        entity.displayPhotoUrl,
        contains('/storage/deposits/sample_image.jpg'),
      );
    });

    test('preserves full http/https photo url as is', () {
      final jsonWithFullUrl = {
        "id": 102,
        "reportDate": "2026-09-23",
        "weight": 2.0,
        "photo": "https://cdn.example.com/storage/deposits/pic.jpg",
        "bank": {"id": 1, "name": "Bank 1"},
        "wasteType": {"name": "Anorganik"},
      };
      final model = BankSampahReportModel.fromJson(jsonWithFullUrl);
      expect(model.fotoUrl, 'https://cdn.example.com/storage/deposits/pic.jpg');

      final entity = model.toDomain();
      expect(
        entity.displayPhotoUrl,
        'https://cdn.example.com/storage/deposits/pic.jpg',
      );
    });

    test(
      'parses live map JSON response into BankSampahLocationModel correctly',
      () {
        final json = {
          "id": 7690,
          "name": "BS JALAK GREEN COLLECTION",
          "latitude": -6.2297588,
          "longitude": 106.8831983,
          "villageId": 25779,
          "villageName": "Cipinang Besar Selatan",
          "districtName": "Jatinegara",
          "regencyName": "Kota Administrasi Jakarta Timur",
          "provinceName": "Daerah Khusus Ibukota Jakarta",
          "openTime": "08:00:00",
          "closeTime": "16:00:00",
          "isActive": true,
        };

        final location = BankSampahLocationModel.fromJson(json);
        expect(location.id, '7690');
        expect(location.nama, 'BS JALAK GREEN COLLECTION');
        expect(location.kelurahan, 'Cipinang Besar Selatan');
        expect(
          location.alamat,
          'Cipinang Besar Selatan, Jatinegara, Kota Administrasi Jakarta Timur',
        );
        expect(location.latitude, -6.2297588);
        expect(location.longitude, 106.8831983);
      },
    );

    test('Repository addReport routes to remoteDataSource.addDeposit when bankId is numeric', () async {
      final report = BankSampahReportModel(
        id: '',
        bankSampahId: '7690',
        bankSampahNama: 'BS JALAK GREEN COLLECTION',
        jenisSampah: 'Organik',
        beratKg: 3.5,
        nilaiRupiah: 17500,
        createdAt: DateTime(2026, 9, 23),
      ).toDomain();

      final result = await repository.addReport(report);
      expect(result.isRight, true);
      result.fold((l) => fail('should succeed'), (data) {
        expect(data.bankSampahId, '7690');
        expect(data.beratKg, 3.5);
      });
    });

    test(
      'Repository getLocations routes to remoteDataSource.getBankSampahMap',
      () async {
        final result = await repository.getLocations();
        expect(result.isRight, true);
        result.fold((l) => fail('should succeed'), (data) {
          expect(data.length, 1);
          expect(data.first.id, '7690');
          expect(data.first.nama, 'BS JALAK GREEN COLLECTION');
        });
      },
    );

    test(
      'Repository returns ServerFailure when remote server throws',
      () async {
        remoteDataSource.shouldThrow = true;
        final result = await repository.getReports();
        expect(result.isLeft, true);
      },
    );

    test(
      'Repository deleteReport calls remoteDataSource.deleteDeposit and returns true',
      () async {
        final result = await repository.deleteReport('362415');
        expect(result.isRight, true);
        expect(remoteDataSource.lastDeletedId, 362415);
      },
    );

    test(
      'Repository updateReport routes to remoteDataSource.updateDeposit',
      () async {
        final report = BankSampahReportEntity(
          id: '362415',
          bankSampahId: '7690',
          bankSampahNama: 'BS JALAK GREEN COLLECTION',
          jenisSampah: 'Anorganik',
          beratKg: 7.5,
          nilaiRupiah: 37500,
          status: 'pending',
          statusLabel: 'Menunggu Verifikasi',
          catatan: 'Catatan ubah',
          createdAt: DateTime(2026, 9, 25),
        );

        final result = await repository.updateReport(report);
        expect(result.isRight, true);
        expect(remoteDataSource.lastUpdatedId, 362415);
        result.fold((l) => fail('should succeed'), (data) {
          expect(data.jenisSampah, 'Anorganik');
          expect(data.beratKg, 7.5);
          expect(data.catatan, 'Catatan ubah');
        });
      },
    );
  });

  group('BankSampahRemoteDataSourceImpl Edit & Delete Tests', () {
    test(
      'updateDeposit without photo sends PATCH JSON without photo key',
      () async {
        RequestOptions? capturedRequest;
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          capturedRequest = options;
          return _jsonResponse({
            'success': true,
            'data': {
              'id': 362415,
              'reportDate': '2026-09-25',
              'status': 'pending',
              'statusLabel': 'Menunggu Verifikasi',
              'weight': 12.0,
              'value': 60000,
              'notes': 'Sudah diubah',
              'bank': {'id': 7690, 'name': 'BS JALAK GREEN COLLECTION'},
              'wasteType': {'name': 'Anorganik'},
            },
          });
        });
        final ds = BankSampahRemoteDataSourceImpl(dio: dio);

        final result = await ds.updateDeposit(
          id: 362415,
          bankId: 7690,
          wasteType: 'Anorganik',
          weightKg: 12.0,
          reportDate: '2026-09-25',
          notes: 'Sudah diubah',
        );

        expect(capturedRequest, isNotNull);
        expect(capturedRequest!.method, 'PATCH');
        expect(
          capturedRequest!.path,
          ApiConstants.bankSampahDepositDetail(362415),
        );
        expect(capturedRequest!.data, isA<Map<String, dynamic>>());
        final payload = capturedRequest!.data as Map<String, dynamic>;
        expect(payload['bank_id'], 7690);
        expect(payload['waste_type'], 'Anorganik');
        expect(payload['weight_kg'], 12.0);
        expect(payload['report_date'], '2026-09-25');
        expect(payload['notes'], 'Sudah diubah');
        expect(payload.containsKey('photo'), isFalse);
        expect(result.id, '362415');
        expect(result.beratKg, 12.0);
      },
    );

    test('updateDeposit with photo sends PATCH FormData', () async {
      final tempDir = await Directory.systemTemp.createTemp('bs_patch_photo_');
      addTearDown(() async {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      });
      final tempPhoto = File('${tempDir.path}/sampah.jpg')
        ..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3]);

      RequestOptions? capturedRequest;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _FakeDioAdapter((options) async {
        capturedRequest = options;
        return _jsonResponse({
          'success': true,
          'data': {
            'id': 362415,
            'reportDate': '2026-09-25',
            'status': 'pending',
            'statusLabel': 'Menunggu Verifikasi',
            'weight': 8.5,
            'value': 42500,
            'photo': 'deposits/updated.webp',
            'bank': {'id': 7690, 'name': 'BS JALAK GREEN COLLECTION'},
            'wasteType': {'name': 'Organik'},
          },
        });
      });
      final ds = BankSampahRemoteDataSourceImpl(dio: dio);

      final result = await ds.updateDeposit(
        id: 362415,
        bankId: 7690,
        wasteType: 'Organik',
        weightKg: 8.5,
        reportDate: '2026-09-25',
        notes: 'Foto baru',
        photo: tempPhoto,
      );

      expect(capturedRequest, isNotNull);
      expect(capturedRequest!.method, 'PATCH');
      expect(
        capturedRequest!.path,
        ApiConstants.bankSampahDepositDetail(362415),
      );
      expect(capturedRequest!.data, isA<FormData>());
      final formData = capturedRequest!.data as FormData;
      expect(formData.files.any((f) => f.key == 'photo'), isTrue);
      expect(result.fotoUrl, contains('deposits/updated.webp'));
    });

    test(
      'deleteDeposit sends DELETE and surfaces 403/409 server message',
      () async {
        RequestOptions? capturedRequest;
        var statusCode = 200;
        var responseBody = <String, dynamic>{
          'success': true,
          'message': 'Deleted',
        };

        final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
        dio.httpClientAdapter = _FakeDioAdapter((options) async {
          capturedRequest = options;
          return _jsonResponse(responseBody, statusCode: statusCode);
        });
        final ds = BankSampahRemoteDataSourceImpl(dio: dio);

        await ds.deleteDeposit(362415);
        expect(capturedRequest?.method, 'DELETE');
        expect(
          capturedRequest?.path,
          ApiConstants.bankSampahDepositDetail(362415),
        );

        statusCode = 403;
        responseBody = {
          'success': false,
          'message': 'Anda tidak berhak menghapus setoran ini',
        };
        await expectLater(
          ds.deleteDeposit(362415),
          throwsA(
            isA<UnauthorizedException>().having(
              (e) => e.message,
              'message',
              contains('Anda tidak berhak menghapus setoran ini'),
            ),
          ),
        );

        statusCode = 409;
        responseBody = {
          'success': false,
          'message': 'Setoran sudah diverifikasi dan tidak dapat dihapus',
        };
        await expectLater(
          ds.deleteDeposit(362415),
          throwsA(
            isA<ServerException>().having(
              (e) => e.message,
              'message',
              contains('Setoran sudah diverifikasi dan tidak dapat dihapus'),
            ),
          ),
        );
      },
    );
  });

  group('BankSampahBloc Tests', () {
    test('Initial load fetches server locations and reports', () async {
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<BankSampahState>(
            (state) =>
                state is BankSampahLoaded &&
                bloc.listLocations.isNotEmpty &&
                bloc.listReports.isNotEmpty &&
                bloc.totalLaporanCount > 0 &&
                bloc.totalBeratKg > 0 &&
                bloc.totalNilaiRupiah > 0,
          ),
        ),
      );
    });

    test('Nearest location is identified from server locations', () async {
      await expectLater(
        bloc.stream,
        emitsThrough(
          predicate<BankSampahState>((state) {
            final nearest = bloc.nearestLocation;
            return nearest != null && nearest.id == '7690';
          }),
        ),
      );
    });

    test(
      'Add new report calculates value as berat * 5000 automatically',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is BankSampahLoaded && bloc.listReports.isNotEmpty,
        );

        const berat = 4.5;
        const expectedNilai = berat * BankSampahConstants.hargaPerKg;

        final reportToAdd = BankSampahReportEntity(
          id: '',
          bankSampahId: '7690',
          bankSampahNama: 'BS JALAK GREEN COLLECTION',
          jenisSampah: 'Organik',
          beratKg: berat,
          nilaiRupiah: expectedNilai,
          catatan: 'Testing report',
          createdAt: DateTime.now(),
        );

        bloc.add(CreateBankSampahReportEvent(reportToAdd));

        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<BankSampahState>(
              (state) =>
                  state is BankSampahActionSuccess &&
                  state.report?.beratKg == berat &&
                  state.report?.nilaiRupiah == expectedNilai,
            ),
          ),
        );
      },
    );

    test(
      'UpdateBankSampahReportEvent emits loading -> success -> refreshed state and ignores duplicate submit while loading',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is BankSampahLoaded && bloc.listReports.isNotEmpty,
        );

        final updatedReport = BankSampahReportModel(
          id: '362415',
          bankSampahId: '7690',
          bankSampahNama: 'BS JALAK GREEN COLLECTION',
          jenisSampah: 'Anorganik',
          beratKg: 15.0,
          nilaiRupiah: 75000.0,
          status: 'pending',
          statusLabel: 'Menunggu Verifikasi',
          catatan: 'Sudah diupdate',
          createdAt: DateTime(2026, 9, 25),
        );
        remoteDataSource.response = BankSampahMyDepositsResponseModel(
          success: true,
          data: [updatedReport],
          summary: const BankSampahSummaryModel(
            totalKg: 15.0,
            totalPendapatan: 75000.0,
            totalSetoran: 1,
          ),
        );

        final gate = Completer<void>();
        remoteDataSource.updateGate = gate;

        final emitted = <BankSampahState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        final entityToUpdate = updatedReport.toDomain();
        bloc.add(UpdateBankSampahReportEvent(entityToUpdate));
        bloc.add(UpdateBankSampahReportEvent(entityToUpdate));
        await pumpEventQueue();
        bloc.add(UpdateBankSampahReportEvent(entityToUpdate));
        await pumpEventQueue();

        expect(remoteDataSource.updateCallCount, 1);

        gate.complete();
        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<BankSampahState>(
              (s) => s is BankSampahLoaded && bloc.totalBeratKg == 15.0,
            ),
          ),
        );
        await pumpEventQueue();

        expect(remoteDataSource.updateCallCount, 1);
        expect(emitted.whereType<BankSampahActionSuccess>().length, 1);
        expect(emitted.any((s) => s is BankSampahActionLoading), isTrue);
        expect(emitted.any((s) => s is BankSampahActionSuccess), isTrue);
        expect(bloc.totalNilaiRupiah, 75000.0);

        remoteDataSource.updateGate = null;
        bloc.add(UpdateBankSampahReportEvent(entityToUpdate));
        await expectLater(
          bloc.stream,
          emitsThrough(isA<BankSampahActionSuccess>()),
        );
        expect(remoteDataSource.updateCallCount, 2);
      },
    );

    test(
      'DeleteBankSampahReportEvent refreshes reports & summary and ignores duplicate submit while loading',
      () async {
        await bloc.stream.firstWhere(
          (s) => s is BankSampahLoaded && bloc.listReports.isNotEmpty,
        );

        remoteDataSource.response = const BankSampahMyDepositsResponseModel(
          success: true,
          data: [],
          summary: BankSampahSummaryModel(
            totalKg: 0.0,
            totalPendapatan: 0.0,
            totalSetoran: 0,
          ),
        );

        final gate = Completer<void>();
        remoteDataSource.deleteGate = gate;

        final emitted = <BankSampahState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        bloc.add(const DeleteBankSampahReportEvent('362415'));
        bloc.add(const DeleteBankSampahReportEvent('362415'));
        await pumpEventQueue();
        bloc.add(const DeleteBankSampahReportEvent('362415'));
        await pumpEventQueue();

        expect(remoteDataSource.deleteCallCount, 1);

        gate.complete();
        await expectLater(
          bloc.stream,
          emitsThrough(
            predicate<BankSampahState>(
              (s) => s is BankSampahLoaded && bloc.listReports.isEmpty,
            ),
          ),
        );
        await pumpEventQueue();

        expect(remoteDataSource.deleteCallCount, 1);
        expect(emitted.whereType<BankSampahActionSuccess>().length, 1);
        expect(emitted.any((s) => s is BankSampahActionLoading), isTrue);
        expect(emitted.any((s) => s is BankSampahActionSuccess), isTrue);
        expect(bloc.totalLaporanCount, 0);
        expect(bloc.totalBeratKg, 0.0);
        expect(bloc.totalNilaiRupiah, 0.0);

        remoteDataSource.deleteGate = null;
        bloc.add(const DeleteBankSampahReportEvent('362415'));
        await expectLater(
          bloc.stream,
          emitsThrough(isA<BankSampahActionSuccess>()),
        );
        expect(remoteDataSource.deleteCallCount, 2);
      },
    );
  });

  group('BankSampah Widget Tests', () {
    testWidgets(
      'BankSampahDetailSheet shows Ubah & Hapus for pending and hides for verified/rejected',
      (tester) async {
        var editTapped = false;
        var deleteTapped = false;

        final pendingReport = BankSampahReportEntity(
          id: '362415',
          bankSampahId: '7690',
          bankSampahNama: 'BS JALAK GREEN COLLECTION',
          jenisSampah: 'Organik',
          beratKg: 10.0,
          nilaiRupiah: 50000.0,
          status: 'pending',
          statusLabel: 'Menunggu Verifikasi',
          catatan: 'Setoran pending',
          createdAt: DateTime(2026, 9, 20, 9, 30),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: BankSampahDetailSheet(
                report: pendingReport,
                onEdit: () => editTapped = true,
                onDelete: () => deleteTapped = true,
              ),
            ),
          ),
        );

        expect(find.text('Ubah'), findsOneWidget);
        expect(find.text('Hapus'), findsOneWidget);

        await tester.tap(find.text('Ubah'));
        await tester.pump();
        expect(editTapped, isTrue);

        await tester.tap(find.text('Hapus'));
        await tester.pump();
        expect(deleteTapped, isTrue);

        final verifiedReport = pendingReport.copyWith(
          status: 'verified',
          statusLabel: 'Terverifikasi',
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: BankSampahDetailSheet(
                report: verifiedReport,
                onEdit: () {},
                onDelete: () {},
              ),
            ),
          ),
        );

        expect(find.text('Ubah'), findsNothing);
        expect(find.text('Hapus'), findsNothing);

        final rejectedReport = pendingReport.copyWith(
          status: 'rejected',
          statusLabel: 'Ditolak',
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: BankSampahDetailSheet(
                report: rejectedReport,
                onEdit: () {},
                onDelete: () {},
              ),
            ),
          ),
        );

        expect(find.text('Ubah'), findsNothing);
        expect(find.text('Hapus'), findsNothing);
      },
    );

    testWidgets(
      'AddBankSampahReportScreen edit mode prefills fields and submits without picking new photo',
      (tester) async {
        final tempDir = Directory.systemTemp.createTempSync('bs_edit_test_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });
        // Minimal 1x1 transparent PNG bytes for Image.file preview in widget test.
        final tempPhoto = File('${tempDir.path}/existing.png')
          ..writeAsBytesSync(const <int>[
            0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
            0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
            0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
            0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
            0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
            0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
            0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
            0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
            0x42, 0x60, 0x82,
          ]);

        final reportToEdit = BankSampahReportEntity(
          id: '362415',
          bankSampahId: '7690',
          bankSampahNama: 'BS JALAK GREEN COLLECTION',
          jenisSampah: 'Anorganik',
          beratKg: 12.5,
          nilaiRupiah: 62500.0,
          status: 'pending',
          statusLabel: 'Menunggu Verifikasi',
          fotoPath: tempPhoto.path,
          catatan: 'Botol bersih',
          createdAt: DateTime(2026, 9, 20),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<BankSampahBloc>.value(value: bloc),
              BlocProvider<AuthBloc>.value(value: _FakeAuthBloc()),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: AddBankSampahReportScreen(initialReport: reportToEdit),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Ubah Laporan Sampah'), findsOneWidget);
        expect(find.text('Simpan Perubahan'), findsOneWidget);
        expect(find.text('BS JALAK GREEN COLLECTION'), findsOneWidget);
        expect(find.text('12.5'), findsOneWidget);
        expect(find.text('Botol bersih'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is AkarSvgIcon && w.name == AkarIconName.refresh,
          ),
          findsOneWidget,
        );

        final successFuture = bloc.stream.firstWhere(
          (s) => s is BankSampahActionSuccess,
        );
        await tester.tap(find.text('Simpan Perubahan'));
        await tester.pump();
        await tester.runAsync(() => successFuture);
        await tester.pump();

        expect(remoteDataSource.updateCallCount, 1);
        expect(remoteDataSource.lastUpdatedId, 362415);
        expect(remoteDataSource.lastUpdatedPhoto, isNull);
      },
    );

    testWidgets(
      'BankSampahListScreen suppresses background SnackBar while child route is active and shows it when current',
      (tester) async {
        if (bloc.state is! BankSampahLoaded) {
          await tester.runAsync(
            () => bloc.stream.firstWhere(
              (s) => s is BankSampahLoaded && bloc.listReports.isNotEmpty,
            ),
          );
        }

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<BankSampahBloc>.value(value: bloc),
              BlocProvider<AuthBloc>.value(value: _FakeAuthBloc()),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const BankSampahListScreen(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        final navigator = Navigator.of(
          tester.element(find.byType(BankSampahListScreen)),
        );
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: Center(child: Text('Child Form Screen')),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Child Form Screen'), findsOneWidget);

        // Background success while child route is active -> no SnackBar.
        final successFuture = bloc.stream.firstWhere(
          (s) => s is BankSampahActionSuccess,
        );
        bloc.add(UpdateBankSampahReportEvent(initialReport.toDomain()));
        await tester.runAsync(() => successFuture);
        await tester.pump();
        expect(find.byType(SnackBar), findsNothing);

        // Background failure while child route is active -> no SnackBar.
        remoteDataSource.shouldThrow = true;
        final failFuture = bloc.stream.firstWhere(
          (s) => s is BankSampahActionFailure,
        );
        bloc.add(UpdateBankSampahReportEvent(initialReport.toDomain()));
        await tester.runAsync(() => failFuture);
        await tester.pump();
        expect(find.byType(SnackBar), findsNothing);

        // Pop child route -> BankSampahListScreen is current again.
        navigator.pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        remoteDataSource.shouldThrow = false;
        final currentSuccessFuture = bloc.stream.firstWhere(
          (s) => s is BankSampahActionSuccess,
        );
        bloc.add(const DeleteBankSampahReportEvent('362415'));
        await tester.runAsync(() => currentSuccessFuture);
        await tester.pump();
        expect(find.byType(SnackBar), findsWidgets);
        expect(find.text('Laporan berhasil dihapus'), findsWidgets);

        ScaffoldMessenger.of(
          tester.element(find.byType(BankSampahListScreen)),
        ).clearSnackBars();
        await tester.pump();
        expect(find.byType(SnackBar), findsNothing);

        remoteDataSource.shouldThrow = true;
        final currentFailFuture = bloc.stream.firstWhere(
          (s) => s is BankSampahActionFailure,
        );
        bloc.add(const DeleteBankSampahReportEvent('362415'));
        await tester.runAsync(() => currentFailFuture);
        await tester.pump();
        expect(find.byType(SnackBar), findsWidgets);
      },
    );
  });
}
