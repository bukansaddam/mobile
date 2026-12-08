import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/models/budidaya_ikan_report_model.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/models/budidaya_ikan_site_model.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/sync/jaga_budidaya_ikan_sync_handler.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBudidayaIkanRemoteDataSource
    implements JagaBudidayaIkanRemoteDataSource {
  BudidayaIkanReportSubmissionParams? capturedParams;
  bool? capturedSkipMedia;

  @override
  Future<BudidayaIkanReportModel> createReport(
    BudidayaIkanReportSubmissionParams params, {
    bool skipMediaPreparation = false,
  }) async {
    capturedParams = params;
    capturedSkipMedia = skipMediaPreparation;
    return BudidayaIkanReportModel(
      id: 99,
      ticketNumber: 'BDI-2026-099',
      siteId: params.siteId,
      siteName: params.siteName,
      isUnregisteredSite: params.isUnregisteredSite,
      address: params.address,
      latitude: params.latitude,
      longitude: params.longitude,
      fishType: params.fishType.apiValue,
      cultivationStage: params.cultivationStage.apiValue,
      conditionStatus: params.conditionStatus.apiValue,
      urgencyLevel: params.urgencyLevel?.apiValue,
      issueTags: params.issueTags.map((e) => e.apiValue).toList(),
      title: params.title,
      description: params.description,
      statusCode: 'pending',
      statusLabel: 'Menunggu Verifikasi',
      createdAt: DateTime(2026, 12, 8),
      updatedAt: DateTime(2026, 12, 8),
    );
  }

  @override
  void cancelPending() {}

  @override
  Future<void> deleteReport(int id) async {}

  @override
  Future<BudidayaIkanMyReportsResponseModel> getMyReports({
    int page = 1,
    int perPage = 10,
    String? status,
    String? condition,
    String? fishType,
    String? districtId,
    String? search,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<BudidayaIkanReportModel> getReportDetail(int id) {
    throw UnimplementedError();
  }

  @override
  Future<List<BudidayaIkanSiteModel>> getSites({
    String? search,
    String? provinceId,
    String? regencyId,
    String? districtId,
    double? lat,
    double? lng,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<BudidayaIkanReportModel> updateReport({
    required int id,
    required BudidayaIkanReportSubmissionParams params,
    bool skipMediaPreparation = false,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  group('JagaBudidayaIkanSyncHandler', () {
    test('canHandle only jagaBudidayaIkan', () {
      final handler = JagaBudidayaIkanSyncHandler(
        remoteDataSource: _FakeBudidayaIkanRemoteDataSource(),
      );
      expect(handler.canHandle(OfflineFeatureType.jagaBudidayaIkan), isTrue);
      expect(handler.canHandle(OfflineFeatureType.jagaIncinerator), isFalse);
    });

    test('sync replays fish_type, cultivation_stage, hybrid fields, and idempotencyKey', () async {
      final fake = _FakeBudidayaIkanRemoteDataSource();
      final handler = JagaBudidayaIkanSyncHandler(remoteDataSource: fake);
      final now = DateTime(2026, 12, 8, 10, 0);

      final item = OfflineQueueItem(
        id: 'q-1',
        clientRequestId: 'idem-offline-123',
        featureType: OfflineFeatureType.jagaBudidayaIkan,
        userId: 'officer-1',
        payload: const {
          'site_id': null,
          'site_name': 'Kolam Sinar Harapan',
          'custom_site_name': 'Kolam Sinar Harapan',
          'province_id': '32',
          'regency_id': '3273',
          'district_id': '327328',
          'village_id': '3273281001',
          'address': 'Jl. A.H. Nasution KM 11',
          'latitude': -6.9311,
          'longitude': 107.7168,
          'fish_type': 'nila',
          'cultivation_stage': 'harvest',
          'condition_status': 'critical',
          'urgency_level': 'high',
          'issue_tags': ['water_quality', 'aerator_power'],
          'title': 'Aerator mati mendadak',
          'description': 'Pompa aerator mati sejak subuh dan air mulai keruh.',
        },
        attachments: const [
          OfflineAttachment(
            fieldKey: 'attachments[]',
            localPath: '/tmp/foto1.webp',
            originalName: 'foto1.webp',
            mimeType: 'image/webp',
            sizeBytes: 12000,
            isVideo: false,
            alreadyStamped: true,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      );

      await handler.sync(item);

      expect(fake.capturedSkipMedia, isTrue);
      expect(fake.capturedParams, isNotNull);
      expect(fake.capturedParams!.idempotencyKey, 'idem-offline-123');
      expect(fake.capturedParams!.isUnregisteredSite, isTrue);
      expect(fake.capturedParams!.customSiteName, 'Kolam Sinar Harapan');
      expect(fake.capturedParams!.fishType, BudidayaIkanFishType.nila);
      expect(fake.capturedParams!.cultivationStage, BudidayaIkanStage.harvest);
      expect(
        fake.capturedParams!.conditionStatus,
        BudidayaIkanConditionStatus.critical,
      );
      expect(fake.capturedParams!.urgencyLevel, BudidayaIkanUrgencyLevel.high);
      expect(fake.capturedParams!.issueTags, [
        BudidayaIkanIssueTag.waterQuality,
        BudidayaIkanIssueTag.aeratorPower,
      ]);
      expect(fake.capturedParams!.attachmentPaths, ['/tmp/foto1.webp']);
    });
  });
}
