import 'package:akar/core/config/app_feature_flags.dart';
import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/utils/report_point_policy.dart';
import 'package:akar/features/notifications/domain/entities/app_notification_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JagaBudidayaIkan Core Integration', () {
    test('ApiConstants decodes all 4 Jaga Budidaya Ikan endpoints', () {
      expect(ApiConstants.budidayaIkanSites, '/api/jaga-budidaya-ikan/sites');
      expect(
        ApiConstants.budidayaIkanReportsMe,
        '/api/jaga-budidaya-ikan/reports/me',
      );
      expect(
        ApiConstants.budidayaIkanReports,
        '/api/jaga-budidaya-ikan/reports',
      );
      expect(
        ApiConstants.budidayaIkanReportDetail(104),
        '/api/jaga-budidaya-ikan/reports/104',
      );
    });

    test('AppFeatureFlags exposes isJagaBudidayaIkanDemoEnabled', () {
      expect(AppFeatureFlags.isJagaBudidayaIkanDemoEnabled, isA<bool>());
    });

    test(
      'OfflineFeatureType.jagaBudidayaIkan round-trips via OfflineQueueItem',
      () {
        final now = DateTime(2026, 12, 8, 9, 30);
        final item = OfflineQueueItem(
          id: 'q-bdi-1',
          clientRequestId: 'uuid-bdi-1',
          featureType: OfflineFeatureType.jagaBudidayaIkan,
          userId: 'officer-1',
          payload: const {'site_name': 'Kolam Lele RW 04'},
          createdAt: now,
          updatedAt: now,
        );

        final decoded = OfflineQueueItem.fromJson(item.toJson());
        expect(decoded.featureType, OfflineFeatureType.jagaBudidayaIkan);
        expect(
          OfflineMasterCacheLocalDatasource.keyBudidayaIkanSites,
          'budidaya_ikan_sites',
        );
      },
    );

    test('ReportPointPolicy resolves jagaBudidayaIkan (+1 Poin)', () {
      final verified = ReportPointPolicy.resolve(
        category: ReportPointCategory.jagaBudidayaIkan,
        statusCode: 'verified',
      );
      expect(verified.state, ReportPointState.earned);
      expect(verified.points, 1);

      final pending = ReportPointPolicy.resolve(
        category: ReportPointCategory.jagaBudidayaIkan,
        statusCode: 'pending',
      );
      expect(pending.state, ReportPointState.pending);
      expect(pending.points, 1);

      final rejected = ReportPointPolicy.resolve(
        category: ReportPointCategory.jagaBudidayaIkan,
        statusCode: 'rejected',
      );
      expect(rejected.state, ReportPointState.notEligible);
      expect(rejected.points, 0);
    });

    test(
      'AppNotificationEntity matches Jaga Budidaya Ikan and excludes isRegularReport',
      () {
        final byActionUrl = AppNotificationEntity(
          id: 'n-1',
          title: 'Laporan Budidaya Diproses',
          body: 'Penyuluh dijadwalkan',
          type: 'status_update',
          kind: 'status_update',
          severity: NotificationSeverity.normal,
          actionUrl: '/jaga-budidaya-ikan/reports/104',
          createdAt: DateTime(2026, 12, 8),
        );
        expect(byActionUrl.isJagaBudidayaIkan, isTrue);
        expect(byActionUrl.isRegularReport, isFalse);

        final bySource = AppNotificationEntity(
          id: 'n-2',
          title: 'Laporan Diverifikasi',
          body: '+1 Poin',
          type: 'jaga_budidaya_ikan_status_update',
          kind: 'jaga_budidaya_ikan_status_update',
          severity: NotificationSeverity.normal,
          reportSource: 'jaga_budidaya_ikan',
          reportId: '104',
          createdAt: DateTime(2026, 12, 8),
        );
        expect(bySource.isJagaBudidayaIkan, isTrue);
        expect(bySource.isRegularReport, isFalse);
      },
    );
  });
}
