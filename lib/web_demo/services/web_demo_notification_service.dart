import 'package:akar/core/services/firebase_notification_service.dart';
import 'package:akar/core/utils/app_logger.dart';
import 'package:material_ui/material_ui.dart';

/// No-op notification service for the Web Demo environment.
/// Prevents FirebaseMessaging / FlutterLocalNotifications calls on Web.
class WebDemoNotificationService extends FirebaseNotificationService {
  WebDemoNotificationService({
    required super.prefs,
    super.dio,
    super.disasterAlertService,
  });

  @override
  Future<void> initialize() async {
    AppLogger.i('[WEB_DEMO] Notification service initialized (no-op)');
  }

  @override
  Future<void> ensureTokenCached() async {}

  @override
  Future<bool> requestNotificationPermission() async => false;

  @override
  Future<void> syncDeviceIdToBackend({
    String? deviceIdOverride,
    bool force = false,
  }) async {}

  @override
  Future<void> subscribeToTopic(String topic) async {}

  @override
  Future<void> unsubscribeFromTopic(String topic) async {}

  @override
  Future<String?> getToken({
    Duration timeout = const Duration(seconds: 3),
  }) async => null;

  @override
  Future<void> deleteToken() async {}

  @override
  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? data,
    bool isEmergency = false,
  }) async {}

  @override
  Future<bool> isOverlayPermissionGranted() async => false;

  @override
  Future<bool> requestOverlayPermission() async => false;

  @override
  Future<bool> checkAndPromptOverlayPermission(
    BuildContext context, {
    bool forcePrompt = false,
  }) async => false;
}
