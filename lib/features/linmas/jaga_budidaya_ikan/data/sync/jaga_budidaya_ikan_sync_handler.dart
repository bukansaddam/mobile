import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';

class JagaBudidayaIkanSyncHandler implements OfflineSyncHandler {
  final JagaBudidayaIkanRemoteDataSource remoteDataSource;

  JagaBudidayaIkanSyncHandler({required this.remoteDataSource});

  @override
  bool canHandle(OfflineFeatureType type) =>
      type == OfflineFeatureType.jagaBudidayaIkan;

  @override
  Future<void> sync(OfflineQueueItem item) async {
    final payload = item.payload;
    final rawTags = payload['issue_tags'];
    final issueTags = rawTags is List
        ? rawTags
              .map((e) => BudidayaIkanIssueTag.fromApi(e?.toString()))
              .whereType<BudidayaIkanIssueTag>()
              .toList()
        : const <BudidayaIkanIssueTag>[];

    final params = BudidayaIkanReportSubmissionParams(
      siteId: (payload['site_id'] as num?)?.toInt(),
      siteName: payload['site_name'] as String? ?? 'Lokasi Budidaya Ikan',
      customSiteName: payload['custom_site_name'] as String?,
      provinceId: payload['province_id'] as String?,
      provinceName: payload['province_name'] as String?,
      regencyId: payload['regency_id'] as String?,
      regencyName: payload['regency_name'] as String?,
      districtId: payload['district_id'] as String?,
      districtName: payload['district_name'] as String?,
      villageId: payload['village_id'] as String?,
      villageName: payload['village_name'] as String?,
      address: payload['address'] as String? ?? '',
      latitude: (payload['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (payload['longitude'] as num?)?.toDouble() ?? 0.0,
      fishType:
          BudidayaIkanFishType.fromApi(payload['fish_type'] as String?) ??
          BudidayaIkanFishType.other,
      cultivationStage:
          BudidayaIkanStage.fromApi(payload['cultivation_stage'] as String?) ??
          BudidayaIkanStage.growOut,
      conditionStatus: BudidayaIkanConditionStatus.fromApi(
        payload['condition_status'] as String?,
      ),
      urgencyLevel: BudidayaIkanUrgencyLevel.fromApi(
        payload['urgency_level'] as String?,
      ),
      issueTags: issueTags,
      title: payload['title'] as String? ?? '',
      description: payload['description'] as String? ?? '',
      attachmentPaths: item.attachments.map((a) => a.localPath).toList(),
      idempotencyKey: item.clientRequestId,
    );

    await remoteDataSource.createReport(params, skipMediaPreparation: true);
  }
}
