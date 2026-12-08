import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';
import 'package:akar/features/bansos/data/models/bansos_models.dart';
import 'package:akar/features/bansos/data/sync/bansos_sync_handler.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpyBansosRemoteDatasource implements BansosRemoteDatasource {
  Object? errorToThrow;
  String? lastIdempotencyKey;
  String? lastCapturedAt;
  bool? lastSkipMediaPreparation;

  @override
  void cancelPending() {}

  @override
  Future<void> deleteReceipt(int receiptId) async {}

  @override
  Future<BansosProgramModel> getProgramDetail(int programId) async {
    throw UnimplementedError();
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
    throw UnimplementedError();
  }

  @override
  Future<List<BansosGiverOptionModel>> searchGivers({
    required bool isOfficer,
    int? programId,
    String? tier,
    String query = '',
  }) async {
    throw UnimplementedError();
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
    lastIdempotencyKey = idempotencyKey;
    lastCapturedAt = capturedAt;
    lastSkipMediaPreparation = skipMediaPreparation;
    if (errorToThrow != null) throw errorToThrow!;
    return BansosReceiptModel(
      id: 1,
      programId: programId,
      status: 'pending',
      receivedDate: receivedDate,
      giverTier: giverTier,
      giverName: giverName,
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
    throw UnimplementedError();
  }
}

OfflineQueueItem _makeItem() {
  return OfflineQueueItem(
    id: 'q1',
    clientRequestId: 'uuid-v4-1234',
    featureType: OfflineFeatureType.bansos,
    userId: '7',
    status: OfflineItemStatus.pending,
    payload: const {
      'program_id': 101,
      'program_title': 'Paket Sembako Tahap 1',
      'received_date': '2026-12-08',
      'captured_at': '2026-12-08T10:15:00+07:00',
      'giver_tier': 'linmas',
      'giver_id': 128,
      'giver_code': 'AKAR-000128',
      'giver_name': 'Agus Setiawan',
      'notes': 'Lengkap',
    },
    attachments: const [
      OfflineAttachment(
        fieldKey: 'files[]',
        localPath: '/tmp/foto1.webp',
        originalName: 'foto1.webp',
        mimeType: 'image/webp',
        sizeBytes: 1200,
        isVideo: false,
        alreadyStamped: true,
      ),
    ],
    createdAt: DateTime(2026, 12, 8, 10, 15),
    updatedAt: DateTime(2026, 12, 8, 10, 15),
  );
}

void main() {
  test('canHandle matches only OfflineFeatureType.bansos', () {
    final handler = BansosSyncHandler(
      remoteDatasource: _SpyBansosRemoteDatasource(),
    );
    expect(handler.canHandle(OfflineFeatureType.bansos), isTrue);
    expect(handler.canHandle(OfflineFeatureType.activation), isFalse);
  });

  test('sync forwards idempotencyKey, capturedAt, and skipMediaPreparation=true', () async {
    final ds = _SpyBansosRemoteDatasource();
    final handler = BansosSyncHandler(remoteDatasource: ds);

    await handler.sync(_makeItem());

    expect(ds.lastIdempotencyKey, 'uuid-v4-1234');
    expect(ds.lastCapturedAt, '2026-12-08T10:15:00+07:00');
    expect(ds.lastSkipMediaPreparation, isTrue);
  });

  test('sync maps 409 ServerException and ValidationException to ValidationFailure (non-retryable)', () async {
    final ds = _SpyBansosRemoteDatasource();
    final handler = BansosSyncHandler(remoteDatasource: ds);

    ds.errorToThrow = const ServerException('Program ditutup', statusCode: 409);
    expect(
      () => handler.sync(_makeItem()),
      throwsA(isA<ValidationFailure>()),
    );

    ds.errorToThrow = const ValidationException('Data tidak valid');
    expect(
      () => handler.sync(_makeItem()),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('sync rethrows NetworkException for retryable backoff', () async {
    final ds = _SpyBansosRemoteDatasource();
    final handler = BansosSyncHandler(remoteDatasource: ds);

    ds.errorToThrow = const NetworkException('Timeout');
    expect(
      () => handler.sync(_makeItem()),
      throwsA(isA<NetworkException>()),
    );
  });
}
