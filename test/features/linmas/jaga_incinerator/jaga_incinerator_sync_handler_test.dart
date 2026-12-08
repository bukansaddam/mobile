import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_report_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/models/incinerator_unit_model.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/sync/jaga_incinerator_sync_handler.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:flutter_test/flutter_test.dart';

class _SpyRemoteDataSource implements JagaIncineratorRemoteDataSource {
  IncineratorReportSubmissionParams? capturedParams;
  bool? capturedSkipMediaPrep;

  @override
  Future<IncineratorReportModel> createReport(
    IncineratorReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  }) async {
    capturedParams = params;
    capturedSkipMediaPrep = skipMediaPreparation;
    final now = DateTime.now();
    return IncineratorReportModel(
      id: 999,
      ticketNumber: 'INC-2026-999',
      unitId: params.unitId,
      unitName: params.unitName,
      isUnregisteredUnit: params.isUnregisteredUnit,
      address: params.address,
      latitude: params.latitude,
      longitude: params.longitude,
      conditionStatus: params.conditionStatus.apiValue,
      title: params.title,
      description: params.description,
      statusCode: 'pending',
      statusLabel: 'Menunggu Verifikasi',
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  void cancelPending() {}

  @override
  Future<void> deleteReport(int id) async {}

  @override
  Future<IncineratorMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? districtId,
    String? search,
  }) => throw UnimplementedError();

  @override
  Future<IncineratorReportModel> getReportDetail(int id) =>
      throw UnimplementedError();

  @override
  Future<List<IncineratorUnitModel>> getUnits({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) => throw UnimplementedError();

  @override
  Future<IncineratorReportModel> updateReport({
    required int id,
    required IncineratorReportSubmissionParams params,
    bool skipMediaPreparation = false,
  }) => throw UnimplementedError();
}

void main() {
  test('JagaIncineratorSyncHandler handles only OfflineFeatureType.jagaIncinerator and replays payload', () async {
    final ds = _SpyRemoteDataSource();
    final handler = JagaIncineratorSyncHandler(remoteDataSource: ds);

    expect(handler.canHandle(OfflineFeatureType.jagaIncinerator), isTrue);
    expect(handler.canHandle(OfflineFeatureType.mijel), isFalse);

    final item = OfflineQueueItem(
      id: 'q-1',
      clientRequestId: 'idem-sync-123',
      featureType: OfflineFeatureType.jagaIncinerator,
      userId: '10',
      payload: {
        'unit_id': 2,
        'unit_name': 'Incinerator Pasar Baru',
        'address': 'Jl. Pasar Baru',
        'latitude': -6.91,
        'longitude': 107.60,
        'condition_status': 'broken',
        'urgency_level': 'high',
        'issue_tags': ['burn_chamber', 'waste_pileup'],
        'title': 'Ruang bakar rusak',
        'description': 'Engsel ruang bakar patah saat pengecekan.',
      },
      attachments: const [
        OfflineAttachment(
          fieldKey: 'attachments[]',
          localPath: '/tmp/offline_foto.webp',
          originalName: 'offline_foto.webp',
          mimeType: 'image/webp',
          sizeBytes: 1024,
          isVideo: false,
        ),
      ],
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
    );

    await handler.sync(item);

    expect(ds.capturedSkipMediaPrep, isTrue);
    expect(ds.capturedParams?.idempotencyKey, equals('idem-sync-123'));
    expect(ds.capturedParams?.unitId, equals(2));
    expect(
      ds.capturedParams?.conditionStatus,
      equals(IncineratorConditionStatus.broken),
    );
    expect(
      ds.capturedParams?.urgencyLevel,
      equals(IncineratorUrgencyLevel.high),
    );
    expect(
      ds.capturedParams?.issueTags,
      equals([IncineratorIssueTag.burnChamber, IncineratorIssueTag.wastePileup]),
    );
    expect(
      ds.capturedParams?.attachmentPaths,
      equals(['/tmp/offline_foto.webp']),
    );
  });
}
