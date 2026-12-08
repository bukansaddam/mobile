import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:akar/core/constants/app_constants.dart';
import 'package:akar/core/di/service_locator.dart';
import 'package:akar/core/offline/offline_sync_lifecycle_listener.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/theme/bloc/theme_bloc.dart';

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

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.scrollBehavior,
    this.safeAreaPaddingResolver,
  });

  final ScrollBehavior? scrollBehavior;
  final EdgeInsets? Function(BuildContext context)? safeAreaPaddingResolver;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>.value(value: sl<ThemeBloc>()),
        BlocProvider<AuthBloc>.value(value: sl<AuthBloc>()),
        BlocProvider<ProfileBloc>(create: (_) => sl<ProfileBloc>()),
        BlocProvider<TrackingBloc>.value(value: sl<TrackingBloc>()),
        BlocProvider<ActivationBloc>(create: (_) => sl<ActivationBloc>()),
        BlocProvider<AnalisisBloc>(create: (_) => sl<AnalisisBloc>()),
        BlocProvider<PanicBloc>(create: (_) => sl<PanicBloc>()),
        BlocProvider<PresensiBloc>(create: (_) => sl<PresensiBloc>()),
        BlocProvider<RondaBloc>(create: (_) => sl<RondaBloc>()),
        BlocProvider<TokohBloc>(create: (_) => sl<TokohBloc>()),
        BlocProvider<OrganisasiBloc>(create: (_) => sl<OrganisasiBloc>()),
        BlocProvider<InstitusiBloc>(create: (_) => sl<InstitusiBloc>()),
        BlocProvider<BankSampahBloc>(create: (_) => sl<BankSampahBloc>()),
        BlocProvider<MijelBloc>(create: (_) => sl<MijelBloc>()),
        BlocProvider<MainBloc>(create: (_) => sl<MainBloc>()),
        BlocProvider<SurveyBloc>(create: (_) => sl<SurveyBloc>()),
        BlocProvider<NotificationBloc>(
          create: (_) => sl<NotificationBloc>(),
        ),
        BlocProvider<BansosBloc>(create: (_) => sl<BansosBloc>()),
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
                scrollBehavior: scrollBehavior,
                routerConfig: AppRouter.router,
                builder: (context, child) {
                  // Jembatan sementara untuk plugin pihak ketiga yang masih memakai package:flutter/material.dart.
                  // ignore: deprecated_member_use
                  Widget content = MaterialUiCompatibilityBridge(
                    child: GestureDetector(
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      child: child ?? const SizedBox.shrink(),
                    ),
                  );
                  final simulatedPadding = safeAreaPaddingResolver?.call(
                    context,
                  );
                  if (simulatedPadding != null) {
                    final mq = MediaQuery.of(context);
                    content = MediaQuery(
                      data: mq.copyWith(
                        padding: simulatedPadding,
                        viewPadding: simulatedPadding,
                      ),
                      child: content,
                    );
                  }
                  return content;
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
