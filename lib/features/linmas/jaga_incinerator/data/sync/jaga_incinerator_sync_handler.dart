import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';

class JagaIncineratorSyncHandler implements OfflineSyncHandler {
  final JagaIncineratorRemoteDataSource remoteDataSource;

  JagaIncineratorSyncHandler({required this.remoteDataSource});

  @override
  bool canHandle(OfflineFeatureType type) =>
      type == OfflineFeatureType.jagaIncinerator;

  @override
  Future<void> sync(OfflineQueueItem item) async {
    final payload = item.payload;
    final rawTags = payload['issue_tags'];
    final issueTags = rawTags is List
        ? rawTags
              .map((e) => IncineratorIssueTag.fromApi(e?.toString()))
              .whereType<IncineratorIssueTag>()
              .toList()
        : const <IncineratorIssueTag>[];

    final params = IncineratorReportSubmissionParams(
      unitId: (payload['unit_id'] as num?)?.toInt(),
      unitName: payload['unit_name'] as String? ?? 'Unit Incinerator',
      customUnitName: payload['custom_unit_name'] as String?,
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
      conditionStatus: IncineratorConditionStatus.fromApi(
        payload['condition_status'] as String?,
      ),
      urgencyLevel: IncineratorUrgencyLevel.fromApi(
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
