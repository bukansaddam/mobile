import 'dart:async';

import 'package:akar/app.dart';
import 'package:akar/core/di/injection_container.dart' as di;
import 'package:akar/core/services/background_service_helper.dart';
import 'package:akar/core/services/firebase_notification_service.dart';
import 'package:akar/firebase_options.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppLogger.isProduction) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  await initializeDateFormatting('id_ID', null);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await di.init();

  runApp(const MyApp());

  unawaited(
    di.sl<FirebaseNotificationService>().initialize().catchError((e) {
      AppLogger.e('Error initializing notification service', e);
    }),
  );

  unawaited(
    BackgroundServiceHelper.initializeService().catchError((e) {
      AppLogger.e('Error initializing background service', e);
    }),
  );
}
