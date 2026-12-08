import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_deposit_model.dart';
import 'package:akar/features/linmas/mijel/data/models/mijel_location_model.dart';
import 'package:akar/features/linmas/mijel/data/sync/mijel_sync_handler.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpyMijelRemoteDataSource implements MijelRemoteDataSource {
  String? capturedIdempotencyKey;
  bool? capturedSkipMediaPreparation;
  int? capturedLocationId;
  double? capturedVolumeLiter;
  String? capturedPhotoPath;

  @override
  Future<MijelDepositModel> createDeposit({
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    String? idempotencyKey,
    bool skipMediaPreparation = false,
  }) async {
    capturedLocationId = locationId;
    capturedVolumeLiter = volumeLiter;
    capturedPhotoPath = photoPath;
    capturedIdempotencyKey = idempotencyKey;
    capturedSkipMediaPreparation = skipMediaPreparation;
    return MijelDepositModel(
      id: 99,
      code: 'MJL-2026-099',
      locationId: locationId,
      locationName: 'Titik Kumpul',
      locationAddress: 'Alamat',
      locationVillage: 'Desa',
      volumeLiter: volumeLiter,
      pricePerLiter: 6000,
      totalValue: volumeLiter * 6000,
      reportDate: reportDate,
      status: 'pending',
      statusLabel: 'Menunggu',
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
    );
  }

  @override
  void cancelPending() {}

  @override
  Future<void> deleteDeposit(int id) async {}

  @override
  Future<MijelLocationsResponseModel> getLocations({
    String? search,
    double? lat,
    double? lng,
  }) async =>
      const MijelLocationsResponseModel();

  @override
  Future<MijelMyDepositsResponseModel> getMyDeposits({
    int page = 1,
    int perPage = 10,
    String sortBy = 'date',
    String sortDirection = 'desc',
    int? locationId,
    String? dateFrom,
    String? dateTo,
  }) async =>
      const MijelMyDepositsResponseModel();

  @override
  Future<MijelDepositModel> updateDeposit({
    required int id,
    required int locationId,
    required double volumeLiter,
    required String reportDate,
    String? notes,
    String? photoPath,
    bool removePhoto = false,
    bool skipMediaPreparation = false,
  }) async =>
      throw UnimplementedError();
}

void main() {
  test('MijelSyncHandler handles OfflineFeatureType.mijel and replays with X-Idempotency-Key', () async {
    final remote = _SpyMijelRemoteDataSource();
    final handler = MijelSyncHandler(remoteDataSource: remote);

    expect(handler.canHandle(OfflineFeatureType.mijel), isTrue);
    expect(handler.canHandle(OfflineFeatureType.bankSampah), isFalse);

    final item = OfflineQueueItem(
      id: 'q1',
      clientRequestId: 'req-uuid-123',
      featureType: OfflineFeatureType.mijel,
      userId: 'user-1',
      payload: {
        'location_id': 4,
        'location_name': 'Titik Kumpul RW 04',
        'volume_liter': 12.5,
        'report_date': '2026-12-08',
        'notes': '2 jerigen',
      },
      attachments: const [
        OfflineAttachment(
          fieldKey: 'photo',
          localPath: '/tmp/mijel.webp',
          originalName: 'mijel.webp',
          mimeType: 'image/webp',
          sizeBytes: 12345,
          isVideo: false,
          alreadyStamped: true,
        ),
      ],
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
    );

    await handler.sync(item);

    expect(remote.capturedLocationId, 4);
    expect(remote.capturedVolumeLiter, 12.5);
    expect(remote.capturedPhotoPath, '/tmp/mijel.webp');
    expect(remote.capturedIdempotencyKey, 'req-uuid-123');
    expect(remote.capturedSkipMediaPreparation, isTrue);
  });
}
