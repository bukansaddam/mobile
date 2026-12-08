import 'dart:async';

import 'package:akar/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:akar/core/constants/app_constants.dart';
import 'package:akar/core/offline/offline_sync_lifecycle_listener.dart';
import 'package:akar/core/services/background_service_helper.dart';
import 'package:akar/core/services/firebase_notification_service.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/core/di/injection_container.dart' as di;
import 'package:akar/core/routes/app_router.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/bloc/analisis_bloc/analisis_bloc.dart';
import 'package:akar/features/linmas/panic/presentation/bloc/panic_bloc/panic_bloc.dart';
import 'package:akar/features/linmas/presensi/presentation/bloc/presensi_bloc/presensi_bloc.dart';
import 'package:akar/features/linmas/ronda_malam/presentation/bloc/ronda_bloc/ronda_bloc.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/bloc/tokoh_bloc/tokoh_bloc.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/bloc/organisasi_bloc/organisasi_bloc.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/bloc/institusi_bloc/institusi_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/masyarakat/main/presentation/bloc/main_bloc/main_bloc.dart';
import 'package:akar/features/notifications/presentation/bloc/notification_bloc/notification_bloc.dart';
import 'package:akar/features/notifications/presentation/widgets/notification_lifecycle_listener.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_bloc.dart';
import 'package:akar/utils/app_logger.dart';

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

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => di.sl<ThemeBloc>()),
        BlocProvider<AuthBloc>(create: (_) => di.sl<AuthBloc>()),
        BlocProvider<ProfileBloc>(create: (_) => di.sl<ProfileBloc>()),
        BlocProvider<TrackingBloc>(create: (_) => di.sl<TrackingBloc>()),
        BlocProvider<ActivationBloc>(create: (_) => di.sl<ActivationBloc>()),
        BlocProvider<AnalisisBloc>(create: (_) => di.sl<AnalisisBloc>()),
        BlocProvider<PanicBloc>(create: (_) => di.sl<PanicBloc>()),
        BlocProvider<PresensiBloc>(create: (_) => di.sl<PresensiBloc>()),
        BlocProvider<RondaBloc>(create: (_) => di.sl<RondaBloc>()),
        BlocProvider<TokohBloc>(create: (_) => di.sl<TokohBloc>()),
        BlocProvider<OrganisasiBloc>(create: (_) => di.sl<OrganisasiBloc>()),
        BlocProvider<InstitusiBloc>(create: (_) => di.sl<InstitusiBloc>()),
        BlocProvider<BankSampahBloc>(create: (_) => di.sl<BankSampahBloc>()),
        BlocProvider<MijelBloc>(create: (_) => di.sl<MijelBloc>()),
        BlocProvider<MainBloc>(create: (_) => di.sl<MainBloc>()),
        BlocProvider<SurveyBloc>(create: (_) => di.sl<SurveyBloc>()),
        BlocProvider<NotificationBloc>(
          create: (_) => di.sl<NotificationBloc>(),
        ),
        BlocProvider<BansosBloc>(create: (_) => di.sl<BansosBloc>()),
      ],
      child: OfflineSyncLifecycleListener(
        child: NotificationLifecycleListener(
          child: BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp.router(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeState.themeMode,
                routerConfig: AppRouter.router,
                builder: (context, child) {
                  // Jembatan sementara untuk plugin pihak ketiga yang masih memakai package:flutter/material.dart.
                  // ignore: deprecated_member_use
                  return MaterialUiCompatibilityBridge(
                    child: GestureDetector(
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
