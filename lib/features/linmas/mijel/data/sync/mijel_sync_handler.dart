import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';

class MijelSyncHandler implements OfflineSyncHandler {
  final MijelRemoteDataSource remoteDataSource;

  MijelSyncHandler({required this.remoteDataSource});

  @override
  bool canHandle(OfflineFeatureType type) => type == OfflineFeatureType.mijel;

  @override
  Future<void> sync(OfflineQueueItem item) async {
    final payload = item.payload;
    final photoPath = item.attachments.isNotEmpty
        ? item.attachments.first.localPath
        : null;

    await remoteDataSource.createDeposit(
      locationId: (payload['location_id'] as num).toInt(),
      volumeLiter: (payload['volume_liter'] as num).toDouble(),
      reportDate: payload['report_date'] as String? ?? '',
      notes: payload['notes'] as String?,
      photoPath: photoPath,
      idempotencyKey: item.clientRequestId,
      skipMediaPreparation: true,
    );
  }
}
