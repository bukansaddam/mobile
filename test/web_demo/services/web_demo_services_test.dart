import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/offline/offline_queue_item.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/features/permissions/data/services/app_permission_service.dart';
import 'package:akar/features/permissions/domain/entities/app_permission_type.dart';
import 'package:akar/features/permissions/domain/entities/permission_step_status.dart';
import 'package:akar/web_demo/services/demo_location_provider.dart';
import 'package:akar/web_demo/services/web_demo_notification_service.dart';
import 'package:akar/web_demo/services/web_demo_permission_gateway.dart';
import 'package:akar/web_demo/services/web_demo_secure_token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OfflineQueueLocalDatasource (in-memory)', () {
    late OfflineQueueLocalDatasource datasource;

    setUp(() {
      datasource = OfflineQueueLocalDatasource(
        useInMemory: true,
        rootDirectory: () =>
            throw StateError('path_provider must not be called in-memory'),
      );
    });

    test(
      'supports enqueue, getPending, updateItem (mark synced), and remove without path_provider',
      () async {
        final item = await datasource.enqueue(
          userId: 'demo-user-1',
          featureType: OfflineFeatureType.jagaTanah,
          payload: {'title': 'Patok Lahan'},
        );

        expect(item.id, isNotEmpty);
        expect(item.status, OfflineItemStatus.pending);

        final pending = await datasource.getPending('demo-user-1');
        expect(pending, hasLength(1));
        expect(pending.first.id, item.id);
        expect(await datasource.getPendingCount('demo-user-1'), 1);

        final updated = item.copyWith(status: OfflineItemStatus.syncing);
        await datasource.updateItem(updated);

        final afterUpdate = await datasource.getPending('demo-user-1');
        expect(afterUpdate.first.status, OfflineItemStatus.syncing);

        await datasource.remove(item.id);
        expect(await datasource.getPending('demo-user-1'), isEmpty);
      },
    );

    test('supports clearForUser and clearAll in memory', () async {
      await datasource.enqueue(
        userId: 'user-a',
        featureType: OfflineFeatureType.ronda,
        payload: {'note': 'A'},
      );
      await datasource.enqueue(
        userId: 'user-b',
        featureType: OfflineFeatureType.complaint,
        payload: {'note': 'B'},
      );

      await datasource.clearForUser('user-a');
      expect(await datasource.getPending('user-a'), isEmpty);
      expect(await datasource.getPending('user-b'), hasLength(1));

      await datasource.clearAll();
      expect(await datasource.getPending('user-b'), isEmpty);
    });
  });

  group('OfflineMasterCacheLocalDatasource (in-memory)', () {
    late OfflineMasterCacheLocalDatasource datasource;

    setUp(() {
      datasource = OfflineMasterCacheLocalDatasource(
        useInMemory: true,
        rootDirectory: () =>
            throw StateError('path_provider must not be called in-memory'),
      );
    });

    test('supports saveCache, getCache, and clearAll without dart:io', () async {
      final sample = [
        {'id': 1, 'name': 'Sengketa Batas'},
      ];
      await datasource.saveCache(
        OfflineMasterCacheLocalDatasource.keyCategoriesJagaTanah,
        sample,
      );

      final cached = await datasource.getCache(
        OfflineMasterCacheLocalDatasource.keyCategoriesJagaTanah,
      );
      expect(cached, equals(sample));

      await datasource.clearAll();
      expect(
        await datasource.getCache(
          OfflineMasterCacheLocalDatasource.keyCategoriesJagaTanah,
        ),
        isNull,
      );
    });
  });

  group('WebDemoPermissionGateway', () {
    test('grants all AppPermissionType values and satisfies AppPermissionService',
        () async {
      final gateway = WebDemoPermissionGateway();
      for (final type in AppPermissionType.values) {
        expect(
          await gateway.checkStatus(type),
          PermissionStepStatus.granted,
        );
        expect(await gateway.request(type), PermissionStepStatus.granted);
      }
      expect(await gateway.openSettings(), isTrue);

      final service = AppPermissionService(gateway: gateway);
      await service.refreshStatuses(isOfficer: true);
      expect(service.hasAllRequiredPermissionsSync(isOfficer: true), isTrue);

      await service.refreshStatuses(isOfficer: false);
      expect(service.hasAllRequiredPermissionsSync(isOfficer: false), isTrue);
    });
  });

  group('WebDemoSecureTokenStorage', () {
    test('writes, reads, and clears tokens in memory', () async {
      final storage = WebDemoSecureTokenStorage();

      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);

      await storage.writeAccessToken('demo-access');
      await storage.writeRefreshToken('demo-refresh');

      expect(await storage.readAccessToken(), 'demo-access');
      expect(await storage.readRefreshToken(), 'demo-refresh');

      await storage.clearTokens();

      expect(await storage.readAccessToken(), isNull);
      expect(await storage.readRefreshToken(), isNull);
    });
  });

  group('WebDemoNotificationService', () {
    test('constructs and runs no-op methods without Firebase app', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final service = WebDemoNotificationService(prefs: prefs);
      await service.initialize();
      await service.ensureTokenCached();
      expect(await service.requestNotificationPermission(), isFalse);
      await service.subscribeToTopic('news');
      await service.unsubscribeFromTopic('news');
      await service.syncDeviceIdToBackend();
      expect(await service.getToken(), isNull);
      await service.deleteToken();
      await service.showLocalNotification(
        id: 1,
        title: 'Demo',
        body: 'Demo body',
      );
      service.dispose();
    });
  });

  group('DemoLocationProvider', () {
    test('provides Bandung/Jakarta presets and instant reverse geocoding', () {
      expect(DemoLocationProvider.defaultLatLng.latitude, closeTo(-6.9175, 0.1));
      expect(
        DemoLocationProvider.defaultLatLng.longitude,
        closeTo(107.6191, 0.1),
      );
      expect(DemoLocationProvider.demoLocations, isNotEmpty);

      final bandung = DemoLocationProvider.reverseGeocode(-6.9175, 107.6191);
      expect(bandung.province, contains('Jawa Barat'));
      expect(bandung.regency, contains('Bandung'));
      expect(bandung.district, isNotNull);
      expect(bandung.village, isNotNull);

      final jakarta = DemoLocationProvider.reverseGeocode(-6.1754, 106.8272);
      expect(jakarta.province, contains('Jakarta'));
      expect(jakarta.regency, isNotNull);
      expect(jakarta.district, isNotNull);
      expect(jakarta.village, isNotNull);
    });
  });
}
