import 'package:akar/core/errors/exceptions.dart';
import 'package:akar/core/errors/failures.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';

class BansosSyncHandler implements OfflineSyncHandler {
  final BansosRemoteDatasource remoteDatasource;

  BansosSyncHandler({required this.remoteDatasource});

  @override
  bool canHandle(OfflineFeatureType type) => type == OfflineFeatureType.bansos;

  @override
  Future<void> sync(OfflineQueueItem item) async {
    final payload = item.payload;
    final programId = (payload['program_id'] as num?)?.toInt() ?? 0;
    final attachmentPaths = item.attachments
        .map((att) => att.localPath)
        .where((p) => p.trim().isNotEmpty)
        .toList();

    try {
      await remoteDatasource.submitReceipt(
        programId: programId,
        attachmentPaths: attachmentPaths,
        receivedDate: payload['received_date'] as String? ?? '',
        capturedAt:
            payload['captured_at'] as String? ??
            item.createdAt.toIso8601String(),
        giverTier: payload['giver_tier'] as String? ?? 'linmas',
        giverId: (payload['giver_id'] as num?)?.toInt(),
        giverCode: payload['giver_code'] as String?,
        giverName: payload['giver_name'] as String? ?? '',
        notes: payload['notes'] as String?,
        latitude: (payload['latitude'] as num?)?.toDouble(),
        longitude: (payload['longitude'] as num?)?.toDouble(),
        idempotencyKey: item.clientRequestId,
        skipMediaPreparation: true,
      );
    } on ValidationException catch (e) {
      throw ValidationFailure(
        e.message,
        fieldErrors: e.errors ?? const {},
      );
    } on ServerException catch (e) {
      if (e.statusCode == 409 || e.statusCode == 422 || e.statusCode == 400) {
        throw ValidationFailure(e.message);
      }
      rethrow;
    }
  }
}
