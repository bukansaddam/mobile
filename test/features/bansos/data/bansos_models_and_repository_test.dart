import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/features/bansos/data/datasources/bansos_api_config.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';
import 'package:akar/features/bansos/data/models/bansos_models.dart';
import 'package:akar/features/bansos/data/repositories/bansos_repository_impl.dart';
import 'package:akar/features/bansos/domain/entities/bansos_entities.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBansosRemoteDatasource implements BansosRemoteDatasource {
  int searchGiversCallCount = 0;
  List<BansosGiverOptionModel> giversResult = const [];
  Object? errorToThrow;
  List<String> lastSubmittedPaths = const [];
  List<String> lastUpdatedNewPaths = const [];
  List<int> lastRemovedAttachmentIds = const [];

  @override
  void cancelPending() {}

  @override
  Future<void> deleteReceipt(int receiptId) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<BansosProgramModel> getProgramDetail(int programId) async {
    if (errorToThrow != null) throw errorToThrow!;
    return const BansosProgramModel(
      id: 1,
      title: 'Sembako',
      category: 'Sembako',
      description: 'Desc',
      organizer: 'Kel. Sukajadi',
      region: 'Kel. Sukajadi',
      status: 'active',
      myReceiptStatus: 'not_reported',
    );
  }

  @override
  Future<BansosPaginatedProgramsModel> getPrograms({
    int page = 1,
    int perPage = 15,
    String? search,
    String? reportStatus,
    String? programStatus,
    String sortBy = 'latest',
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return const BansosPaginatedProgramsModel(
      items: [],
      currentPage: 1,
      lastPage: 1,
      total: 0,
    );
  }

  @override
  Future<List<BansosGiverOptionModel>> searchGivers({
    required bool isOfficer,
    int? programId,
    String? tier,
    String query = '',
  }) async {
    searchGiversCallCount++;
    if (errorToThrow != null) throw errorToThrow!;
    return giversResult;
  }

  @override
  Future<BansosReceiptModel> submitReceipt({
    required int programId,
    required List<String> attachmentPaths,
    required String receivedDate,
    required String capturedAt,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    lastSubmittedPaths = attachmentPaths;
    if (errorToThrow != null) throw errorToThrow!;
    return BansosReceiptModel(
      id: 10,
      programId: programId,
      status: 'pending',
      receivedDate: receivedDate,
      giverTier: giverTier,
      giverId: giverId,
      giverCode: giverCode,
      giverName: giverName,
      notes: notes,
    );
  }

  @override
  Future<BansosReceiptModel> updateReceipt({
    required int receiptId,
    List<String> newAttachmentPaths = const [],
    List<int> removedAttachmentIds = const [],
    required String receivedDate,
    required String giverTier,
    int? giverId,
    String? giverCode,
    required String giverName,
    String? notes,
    double? latitude,
    double? longitude,
    bool skipMediaPreparation = false,
  }) async {
    lastUpdatedNewPaths = newAttachmentPaths;
    lastRemovedAttachmentIds = removedAttachmentIds;
    if (errorToThrow != null) throw errorToThrow!;
    return BansosReceiptModel(
      id: receiptId,
      programId: 1,
      status: 'pending',
      receivedDate: receivedDate,
      giverTier: giverTier,
      giverId: giverId,
      giverCode: giverCode,
      giverName: giverName,
      notes: notes,
    );
  }
}

class _SpyMasterCache extends OfflineMasterCacheLocalDatasource {
  final Map<String, dynamic> store = {};
  int saveCalls = 0;
  int getCalls = 0;

  _SpyMasterCache() : super(dio: Dio());

  @override
  Future<void> saveCache(String key, dynamic data) async {
    saveCalls++;
    store[key] = data;
  }

  @override
  Future<dynamic> getCache(String key) async {
    getCalls++;
    return store[key];
  }
}

void main() {
  group('BansosApiConfig', () {
    test('never enables mock mode in release builds', () {
      expect(
        BansosApiConfig.resolveUseMock(isReleaseMode: true, envFlag: true),
        isFalse,
      );
      expect(
        BansosApiConfig.resolveUseMock(isReleaseMode: false, envFlag: true),
        isTrue,
      );
      expect(
        BansosApiConfig.resolveUseMock(isReleaseMode: false, envFlag: false),
        isFalse,
      );
    });
  });

  group('BansosModels defensive parsing', () {
    test('parses program with nested my_report and attachments safely', () {
      final model = BansosProgramModel.fromJson({
        'id': '101',
        'title': 'Paket Sembako',
        'category': 'Sembako',
        'status': 'closed',
        'my_receipt_status': 'rejected',
        'my_report': {
          'id': 55,
          'program_id': 101,
          'status': 'rejected',
          'rejection_reason': 'Foto buram',
          'received_date': '2026-12-06',
          'giver_tier': 'linmas',
          'giver_id': 128,
          'giver_code': 'AKAR-000128',
          'giver_name': 'Agus Setiawan',
          'attachments': [
            {
              'id': 9,
              'file_name': 'foto.webp',
              'mime_type': 'image/webp',
              'size': 1024,
              'file_url': '/storage/foto.webp',
            },
          ],
        },
      });

      final entity = model.toEntity();
      expect(entity.id, 101);
      expect(entity.status, BansosProgramStatus.closed);
      expect(entity.myReceiptStatus, BansosReceiptStatus.rejected);
      expect(entity.myReport?.rejectionReason, 'Foto buram');
      expect(entity.myReport?.attachments.length, 1);
      expect(entity.myReport?.attachments.first.isVideo, isFalse);
    });
  });

  group('BansosRepositoryImpl PII scoping & error mapping', () {
    late _FakeBansosRemoteDatasource remote;
    late _SpyMasterCache cache;
    late BansosRepositoryImpl repo;

    setUp(() {
      remote = _FakeBansosRemoteDatasource();
      cache = _SpyMasterCache();
      repo = BansosRepositoryImpl(remoteDatasource: remote, cacheDatasource: cache);
    });

    test('member searchGivers skips short non-KTA query and never caches PII', () async {
      final res = await repo.searchGivers(
        isOfficer: false,
        programId: 1,
        query: 'ab',
      );
      expect(res.isRight, isTrue);
      expect(res.right, isEmpty);
      expect(remote.searchGiversCallCount, 0);
      expect(cache.saveCalls, 0);
      expect(cache.getCalls, 0);
    });

    test('member searchGivers allows KTA digits/code and never writes cache', () async {
      remote.giversResult = const [
        BansosGiverOptionModel(
          id: 128,
          code: 'AKAR-000128',
          name: 'Agus Setiawan',
          tier: 'linmas',
          region: 'Kel. Sukajadi',
        ),
      ];
      final res = await repo.searchGivers(
        isOfficer: false,
        programId: 1,
        query: '128',
      );
      expect(res.isRight, isTrue);
      expect(res.right.single.code, 'AKAR-000128');
      expect(cache.saveCalls, 0);
    });

    test('officer searchGivers caches org tiers and falls back on NetworkException', () async {
      remote.giversResult = const [
        BansosGiverOptionModel(
          id: 10,
          code: 'DPC-BDG',
          name: 'DPC Kota Bandung',
          tier: 'dpc',
          region: 'Kota Bandung',
        ),
      ];
      final online = await repo.searchGivers(
        isOfficer: true,
        tier: BansosGiverTier.dpc,
        query: '',
      );
      expect(online.isRight, isTrue);
      expect(cache.saveCalls, 1);

      remote.errorToThrow = const NetworkException('Offline');
      final offline = await repo.searchGivers(
        isOfficer: true,
        tier: BansosGiverTier.dpc,
        query: 'Bandung',
      );
      expect(offline.isRight, isTrue);
      expect(offline.right.single.name, 'DPC Kota Bandung');
    });

    test('officer other tier bypasses API and returns empty list', () async {
      final res = await repo.searchGivers(
        isOfficer: true,
        tier: BansosGiverTier.other,
        query: 'Yayasan',
      );
      expect(res.isRight, isTrue);
      expect(res.right, isEmpty);
      expect(remote.searchGiversCallCount, 0);
    });

    test('maps ValidationException, ServerException(409), and NetworkException', () async {
      remote.errorToThrow = const ValidationException(
        'Validasi gagal',
        errors: {
          'giver_name': ['Nama pemberi wajib diisi'],
        },
      );
      final vRes = await repo.submitReceipt(
        programId: 1,
        attachmentPaths: const ['/tmp/a.jpg'],
        receivedDate: '2026-12-08',
        capturedAt: '2026-12-08T10:00:00+07:00',
        giverTier: BansosGiverTier.linmas,
        giverName: '',
      );
      expect(vRes.left, isA<ValidationFailure>());
      expect((vRes.left as ValidationFailure).fieldErrors['giver_name'], isNotEmpty);

      remote.errorToThrow = const ServerException('Program ditutup', statusCode: 409);
      final cRes = await repo.deleteReceipt(5);
      expect(cRes.left, isA<ServerFailure>());
      expect(cRes.left.statusCode, 409);

      remote.errorToThrow = const NetworkException('No connection');
      final nRes = await repo.deleteReceipt(5);
      expect(nRes.left, isA<NetworkFailure>());
    });

    test('updateReceipt forwards only local new paths and removed IDs', () async {
      final tempFile = File('${Directory.systemTemp.path}/bansos_test_upd.jpg')
        ..writeAsBytesSync([1, 2, 3]);
      addTearDown(() {
        if (tempFile.existsSync()) tempFile.deleteSync();
      });

      final res = await repo.updateReceipt(
        receiptId: 22,
        newAttachmentPaths: [tempFile.path],
        removedAttachmentIds: const [7],
        receivedDate: '2026-12-08',
        giverTier: BansosGiverTier.dpc,
        giverName: 'DPC Kota Bandung',
      );
      expect(res.isRight, isTrue);
      expect(remote.lastUpdatedNewPaths, [tempFile.path]);
      expect(remote.lastRemovedAttachmentIds, [7]);
    });
  });

  group('BansosRemoteDatasourceImpl DioException mapping', () {
    test('throws NetworkException on connectionError', () async {
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpAdapter(
        (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'Socket error',
        ),
      );
      final ds = BansosRemoteDatasourceImpl(dio: dio);

      expect(
        () => ds.getPrograms(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('throws ValidationException with fieldErrors on 422', () async {
      final dio = Dio();
      dio.httpClientAdapter = _StubHttpAdapter(
        (options) async => ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'message': 'Validasi gagal',
            'errors': {
              'giver_name': ['Nama pemberi wajib diisi'],
            },
          }),
          422,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        ),
      );
      final ds = BansosRemoteDatasourceImpl(dio: dio);

      await expectLater(
        ds.submitReceipt(
          programId: 1,
          attachmentPaths: const [],
          receivedDate: '2026-12-08',
          capturedAt: '2026-12-08T10:00:00+07:00',
          giverTier: 'linmas',
          giverName: '',
        ),
        throwsA(
          isA<ValidationException>().having(
            (e) => e.errors?['giver_name'],
            'giver_name errors',
            ['Nama pemberi wajib diisi'],
          ),
        ),
      );
    });
  });
}

class _StubHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _StubHttpAdapter(this.handler);

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);
}
