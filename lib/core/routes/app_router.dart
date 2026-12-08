import 'dart:async';

import 'package:akar/core/di/injection_container.dart';
import 'package:akar/features/linmas/activation/presentation/pages/activation_detail_screen.dart';
import 'package:akar/features/linmas/analisis/presentation/pages/analisis_screen.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/pages/jaga_indonesia_pintar_page.dart';
import 'package:akar/features/linmas/data_update/presentation/bloc/data_update_bloc/data_update_bloc.dart';
import 'package:akar/features/linmas/data_update/presentation/pages/data_update_screen.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/pages/login_screen.dart';
import 'package:akar/features/auth/presentation/pages/welcome_screen.dart';
import 'package:akar/features/linmas/panic/presentation/pages/panic_screen.dart';
import 'package:akar/features/linmas/presensi/presentation/pages/presensi_screen.dart';
import 'package:akar/features/linmas/ronda_malam/presentation/pages/ronda_screen.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/entities/tokoh_entity.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/entities/institusi_entity.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/entities/organisasi_entity.dart';
import 'package:akar/features/linmas/demografi/presentation/pages/demografi_list_screen.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/pages/add_tokoh_screen.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/pages/add_institusi_screen.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/pages/add_organisasi_screen.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/pages/bank_sampah_list_screen.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/pages/add_bank_sampah_report_screen.dart';
import 'package:akar/features/linmas/mijel/domain/entities/mijel_deposit_entity.dart';
import 'package:akar/features/linmas/mijel/presentation/pages/mijel_form_page.dart';
import 'package:akar/features/linmas/mijel/presentation/pages/mijel_list_page.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_detail_bloc/jaga_budidaya_ikan_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_form_bloc/jaga_budidaya_ikan_form_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_list_bloc/jaga_budidaya_ikan_list_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/pages/jaga_budidaya_ikan_detail_page.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/pages/jaga_budidaya_ikan_form_page.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/pages/jaga_budidaya_ikan_list_page.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/entities/incinerator_report_entity.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_detail_bloc/jaga_incinerator_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_form_bloc/jaga_incinerator_form_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_list_bloc/jaga_incinerator_list_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/pages/jaga_incinerator_detail_page.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/pages/jaga_incinerator_form_page.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/pages/jaga_incinerator_list_page.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_detail_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/create_jaga_tanah_bloc/create_jaga_tanah_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_detail_bloc/jaga_tanah_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_list_bloc/jaga_tanah_list_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/pages/create_jaga_tanah_page.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/pages/jaga_tanah_detail_page.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/pages/jaga_tanah_list_screen.dart';
import 'package:akar/features/linmas/laporan_insidentil/presentation/pages/laporan_insidentil_list_screen.dart';
import 'package:akar/features/linmas/main/presentation/pages/main_screen.dart';
import 'package:akar/features/linmas/member_chat/presentation/pages/member_chat_list_page.dart';
import 'package:akar/features/linmas/member_chat/presentation/pages/member_chat_room_page.dart';
import 'package:akar/features/linmas/member_chat/presentation/pages/new_member_chat_page.dart';
import 'package:akar/features/auth/presentation/pages/register_screen.dart';
import 'package:akar/features/profile/presentation/pages/edit_profile_screen.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/splash/presentation/pages/splash_screen.dart';
import 'package:akar/features/masyarakat/complaint/presentation/models/complaint_item.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/my_complaint_list_bloc/my_complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/complaint_detail_page.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/create_complaint_page.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/my_complaint_history_page.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/bloc/linmas_application_bloc/linmas_application_bloc.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/pages/linmas_application_page.dart';
import 'package:akar/features/masyarakat/main/presentation/pages/main_screen.dart';
import 'package:akar/features/survey/presentation/pages/survey_screen.dart';
import 'package:akar/features/survey/presentation/pages/initial_survey_screen.dart';
import 'package:akar/core/services/disaster_alert_service.dart';
import 'package:akar/core/services/firebase_notification_service.dart';
import 'package:akar/features/masyarakat/notification/presentation/pages/disaster_emergency_call_page.dart';
import 'package:akar/features/notifications/presentation/pages/notification_page.dart';
import 'package:akar/features/vouchers/presentation/pages/voucher_page.dart';
import 'package:akar/features/survey/data/datasources/survey_local_datasource.dart';
import 'package:material_ui/material_ui.dart';
import 'package:akar/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';
import 'package:akar/features/ai_chat/presentation/bloc/ai_chat_event.dart';
import 'package:akar/features/ai_chat/presentation/pages/ai_chat_page.dart';
import 'package:akar/features/permissions/data/services/app_permission_service.dart';
import 'package:akar/features/permissions/presentation/bloc/permission_onboarding_bloc/permission_onboarding_bloc.dart';
import 'package:akar/features/permissions/presentation/pages/permission_setup_screen.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_detail_page.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_list_page.dart';
import 'package:akar/features/bansos/presentation/pages/bansos_report_form_page.dart';
import 'package:akar/features/payment/presentation/models/payment_models.dart';
import 'package:akar/features/payment/presentation/pages/payment_confirm_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_history_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_hub_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_receipt_page.dart';
import 'package:akar/features/payment/presentation/pages/payment_service_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class AppRouter {
  // Common
  static const String splash = 'splash';
  static const String welcome = 'welcome';
  static const String login = 'login';
  static const String register = 'register';
  static const String editProfile = 'editProfile';
  static const String main = 'main';
  static const String survey = 'survey';
  static const String initialSurvey = 'initialSurvey';
  static const String permissionSetup = 'permissionSetup';
  static const String emergencyCall = 'emergencyCall';
  static const String emergencyCallPath = '/emergency-call';
  static const String notifications = 'notifications';
  static const String vouchers = 'vouchers';
  static const String aiChat = 'aiChat';
  static const String paymentHub = 'paymentHub';
  static const String paymentService = 'paymentService';
  static const String paymentConfirm = 'paymentConfirm';
  static const String paymentReceipt = 'paymentReceipt';
  static const String paymentHistory = 'paymentHistory';
  static const String bansos = 'bansos';
  static const String bansosDetail = 'bansosDetail';
  static const String bansosReportForm = 'bansosReportForm';

  // Linmas Routes
  static const String dataUpdate = 'dataUpdate';
  static const String activationDetail = 'activationDetail';
  static const String panic = 'panic';
  static const String presensi = 'presensi';
  static const String rondaMalam = 'rondaMalam';
  static const String demografi = 'demografi';
  static const String tambahTokoh = 'tambahTokoh';
  static const String tambahInstitusi = 'tambahInstitusi';
  static const String tambahOrganisasi = 'tambahOrganisasi';
  static const String bankSampah = 'bankSampah';
  static const String tambahBankSampah = 'tambahBankSampah';
  static const String mijel = 'mijel';
  static const String catatSetoranMijel = 'catatSetoranMijel';
  static const String laporanInsidentil = 'laporanInsidentil';
  static const String tambahLaporanInsidentil = 'tambahLaporanInsidentil';
  static const String jagaTanah = 'jagaTanah';
  static const String tambahJagaTanah = 'tambahJagaTanah';
  static const String jagaTanahDetail = 'jagaTanahDetail';
  static const String memberChatList = 'memberChatList';
  static const String memberChatNew = 'memberChatNew';
  static const String memberChatRoom = 'memberChatRoom';
  static const String analisis = 'analisis';
  static const String jagaIndonesiaPintar = 'jagaIndonesiaPintar';
  static const String jagaIncinerator = 'jagaIncinerator';
  static const String jagaIncineratorForm = 'jagaIncineratorForm';
  static const String jagaIncineratorDetail = 'jagaIncineratorDetail';
  static const String jagaBudidayaIkan = 'jagaBudidayaIkan';
  static const String jagaBudidayaIkanForm = 'jagaBudidayaIkanForm';
  static const String jagaBudidayaIkanDetail = 'jagaBudidayaIkanDetail';

  // Masyarakat Routes
  static const String masyarakatMain = 'masyarakatMain';
  static const String complaintDetail = 'complaintDetail';
  static const String createComplaint = 'createComplaint';
  static const String myComplaints = 'myComplaints';
  static const String linmasApplication = 'linmasApplication';

  // Paths
  static const String splashPath = '/';
  static const String welcomePath = '/welcome';
  static const String loginPath = '/login';
  static const String registerPath = '/register';
  static const String editProfilePath = '/edit-profile';
  static const String mainPath = '/main';
  static const String dataUpdatePath = '/data-update';
  static const String panicPath = '/panic';
  static const String presensiPath = '/presensi';
  static const String rondaMalamPath = '/ronda-malam';
  static const String demografiPath = '/demografi';
  static const String tambahTokohPath = '/tambah-tokoh';
  static const String tambahInstitusiPath = '/tambah-institusi';
  static const String tambahOrganisasiPath = '/tambah-organisasi';
  static const String bankSampahPath = '/bank-sampah';
  static const String tambahBankSampahPath = '/tambah-bank-sampah';
  static const String mijelPath = '/mijel';
  static const String catatSetoranMijelPath = '/mijel/form';
  static const String activationDetailPath = '/activation-detail';
  static const String laporanInsidentilPath = '/laporan-insidentil';
  static const String tambahLaporanInsidentilPath =
      '/tambah-laporan-insidentil';
  static const String jagaTanahPath = '/jaga-tanah';
  static const String tambahJagaTanahPath = '/tambah-jaga-tanah';
  static const String jagaTanahDetailPath = '/jaga-tanah/detail';
  static const String memberChatListPath = '/member-chat';
  static const String memberChatNewPath = '/member-chat/new';
  static const String memberChatRoomPath = '/member-chat/:roomId';
  static const String analisisPath = '/analisis';
  static const String jagaIndonesiaPintarPath = '/jaga-indonesia-pintar';
  static const String jagaIncineratorPath = '/jaga-incinerator';
  static const String jagaIncineratorFormPath = '/jaga-incinerator/form';
  static const String jagaIncineratorDetailPath = '/jaga-incinerator/detail';
  static const String jagaBudidayaIkanPath = '/jaga-budidaya-ikan';
  static const String jagaBudidayaIkanFormPath = '/jaga-budidaya-ikan/form';
  static const String jagaBudidayaIkanDetailPath = '/jaga-budidaya-ikan/detail';

  static const String masyarakatMainPath = '/masyarakat/main';
  static const String complaintDetailPath = '/masyarakat/complaint-detail';
  static const String createComplaintPath = '/masyarakat/create-complaint';
  static const String myComplaintsPath = '/masyarakat/my-complaints';
  static const String linmasApplicationPath = '/masyarakat/linmas-application';
  static const String surveyPath = '/survey';
  static const String initialSurveyPath = '/initial-survey';
  static const String permissionSetupPath = '/permission-setup';
  static const String notificationsPath = '/notifications';
  static const String vouchersPath = '/vouchers';
  static const String aiChatPath = '/ai-chat';
  static const String paymentHubPath = '/pembayaran';
  static const String paymentServicePath = '/pembayaran/layanan/:serviceId';
  static const String paymentConfirmPath = '/pembayaran/konfirmasi';
  static const String paymentReceiptPath = '/pembayaran/struk';
  static const String paymentHistoryPath = '/pembayaran/riwayat';
  static const String bansosPath = '/bansos';
  static const String bansosDetailPath = '/bansos/:programId';
  static const String bansosReportFormPath = '/bansos/:programId/report';

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static String? resolveRedirect({
    required AuthState authState,
    required String location,
    required bool hasAllPermissions,
    required bool hasCompletedSurvey,
  }) {
    if (authState is AuthInitial || authState is AuthChecking) {
      return null;
    }

    final isSplash = location == splashPath;
    final isEmergencyCall = location == emergencyCallPath;
    if (isSplash || isEmergencyCall) {
      return null;
    }

    final isLoggedIn = authState is AuthAuthenticated;
    final isAuthRoute =
        location == welcomePath ||
        location == loginPath ||
        location == registerPath;

    if (!isLoggedIn && !isAuthRoute) {
      return welcomePath;
    }

    if (isLoggedIn) {
      final isMember = authState.user.isMember;

      if (!hasAllPermissions) {
        return location == permissionSetupPath ? null : permissionSetupPath;
      }

      if (!isMember && authState.user.requiresDataUpdate) {
        return location == dataUpdatePath ? null : dataUpdatePath;
      }

      final defaultHome = isMember
          ? masyarakatMainPath
          : hasCompletedSurvey
          ? mainPath
          : initialSurveyPath;

      if (location == dataUpdatePath) {
        return defaultHome;
      }

      if (location == permissionSetupPath) {
        return defaultHome;
      }

      // Pengecekan survey hanya saat login. Jika sudah selesai dan membuka rute survey awal, redirect ke main.
      if (location == initialSurveyPath && hasCompletedSurvey) {
        return mainPath;
      }

      if (isAuthRoute) {
        return defaultHome;
      }

      // Guard: Jika Member mencoba mengakses rute khusus Linmas
      final linmasOnlyPrefixes = [
        '/main',
        dataUpdatePath,
        '/panic',
        '/presensi',
        '/ronda-malam',
        '/demografi',
        '/tambah-tokoh',
        '/tambah-institusi',
        '/tambah-organisasi',
        '/bank-sampah',
        '/tambah-bank-sampah',
        '/laporan-insidentil',
        '/tambah-laporan-insidentil',
        '/jaga-tanah',
        '/tambah-jaga-tanah',
        '/activation-detail',
        '/activation_detail',
        '/survey',
        '/initial-survey',
        vouchersPath,
        memberChatListPath,
        analisisPath,
        jagaIndonesiaPintarPath,
        mijelPath,
        catatSetoranMijelPath,
        jagaIncineratorPath,
        jagaBudidayaIkanPath,
      ];

      final isAttemptingLinmasRoute = linmasOnlyPrefixes.any(
        (prefix) =>
            location == prefix ||
            location.startsWith('$prefix/') ||
            location.startsWith('$prefix?'),
      );

      if (isMember && isAttemptingLinmasRoute) {
        return masyarakatMainPath;
      }

      // Guard: Jika Linmas mencoba mengakses rute utama Masyarakat
      if (!isMember &&
          (location == masyarakatMainPath ||
              location == linmasApplicationPath)) {
        return mainPath;
      }
    }

    return null;
  }

  static Object authRoutingKey(AuthState state) => state is AuthAuthenticated
      ? (
          state.user.id,
          state.user.isMember,
          state.user.hasCompletedInitialQuiz,
          state.user.requiresDataUpdate,
        )
      : state.runtimeType;

  static Stream<Object> _authRefreshStream() {
    final bloc = sl<AuthBloc>();
    var lastKey = authRoutingKey(bloc.state);
    return bloc.stream.map(authRoutingKey).where((key) {
      if (key == lastKey) return false;
      lastKey = key;
      return true;
    });
  }

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: splashPath,
    refreshListenable: sl.isRegistered<AppPermissionService>()
        ? Listenable.merge([
            GoRouterRefreshStream(_authRefreshStream()),
            sl<AppPermissionService>(),
          ])
        : GoRouterRefreshStream(_authRefreshStream()),
    redirect: (context, state) {
      final authState = sl<AuthBloc>().state;
      final currentUser = authState is AuthAuthenticated ? authState.user : null;
      final isOfficer = currentUser?.isOfficer ?? false;
      final hasAllPermissions = sl.isRegistered<AppPermissionService>()
          ? sl<AppPermissionService>().hasAllRequiredPermissionsSync(
              isOfficer: isOfficer,
            )
          : true;
      final hasCompletedSurvey =
          currentUser != null &&
          (currentUser.hasCompletedInitialQuiz ||
              (sl.isRegistered<SurveyLocalDatasource>() &&
                  sl<SurveyLocalDatasource>().isInitialSurveyCompletedSync(
                    currentUser.id,
                  )));

      return resolveRedirect(
        authState: authState,
        location: state.matchedLocation,
        hasAllPermissions: hasAllPermissions,
        hasCompletedSurvey: hasCompletedSurvey,
      );
    },
    routes: [
      // Common
      GoRoute(
        path: splashPath,
        name: splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: welcomePath,
        name: welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: loginPath,
        name: login,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: LoginScreen(role: state.uri.queryParameters['role']),
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(opacity: curved, child: child);
          },
        ),
      ),
      GoRoute(
        path: registerPath,
        name: register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: editProfilePath,
        name: editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: notificationsPath,
        name: notifications,
        builder: (context, state) => const NotificationPage(),
      ),
      GoRoute(
        path: vouchersPath,
        name: vouchers,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final points = extra?['points'] as int? ?? 0;
          final isOfficer = extra?['isOfficer'] as bool? ?? false;
          return VoucherPage(initialPoints: points, isOfficer: isOfficer);
        },
      ),
      GoRoute(
        path: surveyPath,
        name: survey,
        builder: (context, state) => const SurveyScreen(),
      ),
      GoRoute(
        path: initialSurveyPath,
        name: initialSurvey,
        builder: (context, state) => const InitialSurveyScreen(),
      ),
      GoRoute(
        path: permissionSetupPath,
        name: permissionSetup,
        builder: (context, state) => BlocProvider<PermissionOnboardingBloc>(
          create: (_) => sl<PermissionOnboardingBloc>(),
          child: const PermissionSetupScreen(),
        ),
      ),
      GoRoute(
        path: emergencyCallPath,
        name: emergencyCall,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final event =
              state.extra as DisasterAlertEvent? ??
              DisasterAlertEvent(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: 'PANGGILAN DARURAT: SOS',
                type: 'Darurat SOS',
                description: 'Panggilan darurat masuk.',
                location: 'Lokasi Terdeteksi',
                severity: DisasterSeverity.critical,
                timestamp: DateTime.now(),
              );
          return DisasterEmergencyWarningPage(event: event);
        },
      ),

      // Linmas (Officer)
      GoRoute(
        path: dataUpdatePath,
        name: dataUpdate,
        builder: (context, state) => BlocProvider<DataUpdateBloc>(
          create: (_) =>
              sl<DataUpdateBloc>()..add(const LoadDataUpdateProfileEvent()),
          child: const DataUpdateScreen(),
        ),
      ),
      GoRoute(
        path: mainPath,
        name: main,
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: panicPath,
        name: panic,
        builder: (context, state) => const PanicScreen(),
      ),
      GoRoute(
        path: presensiPath,
        name: presensi,
        builder: (context, state) => const PresensiScreen(),
      ),
      GoRoute(
        path: rondaMalamPath,
        name: rondaMalam,
        builder: (context, state) => const RondaScreen(),
      ),
      GoRoute(
        path: demografiPath,
        name: demografi,
        builder: (context, state) => const DemografiListScreen(),
      ),
      GoRoute(
        path: tambahTokohPath,
        name: tambahTokoh,
        builder: (context, state) {
          final extra = state.extra;
          return AddTokohScreen(
            initialTokoh: extra is TokohEntity ? extra : null,
          );
        },
      ),
      GoRoute(
        path: tambahInstitusiPath,
        name: tambahInstitusi,
        builder: (context, state) {
          final extra = state.extra;
          return AddInstitusiScreen(
            initialInstitusi: extra is InstitusiEntity ? extra : null,
          );
        },
      ),
      GoRoute(
        path: tambahOrganisasiPath,
        name: tambahOrganisasi,
        builder: (context, state) {
          final extra = state.extra;
          return AddOrganisasiScreen(
            initialOrganisasi: extra is OrganisasiEntity ? extra : null,
          );
        },
      ),
      GoRoute(
        path: bankSampahPath,
        name: bankSampah,
        builder: (context, state) => const BankSampahListScreen(),
      ),
      GoRoute(
        path: tambahBankSampahPath,
        name: tambahBankSampah,
        builder: (context, state) {
          final initialReport = state.extra is BankSampahReportEntity
              ? state.extra as BankSampahReportEntity
              : null;
          return AddBankSampahReportScreen(initialReport: initialReport);
        },
      ),
      GoRoute(
        path: mijelPath,
        name: mijel,
        builder: (context, state) => const MijelListPage(),
      ),
      GoRoute(
        path: catatSetoranMijelPath,
        name: catatSetoranMijel,
        builder: (context, state) {
          final initialDeposit = state.extra is MijelDepositEntity
              ? state.extra as MijelDepositEntity
              : null;
          return MijelFormPage(initialDeposit: initialDeposit);
        },
      ),
      GoRoute(
        path: jagaIncineratorPath,
        name: jagaIncinerator,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => BlocProvider<JagaIncineratorListBloc>(
          create: (_) =>
              sl<JagaIncineratorListBloc>()
                ..add(const FetchIncineratorReportsEvent()),
          child: const JagaIncineratorListPage(),
        ),
      ),
      GoRoute(
        path: jagaIncineratorFormPath,
        name: jagaIncineratorForm,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final initialReport = state.extra is IncineratorReportEntity
              ? state.extra as IncineratorReportEntity
              : null;
          return BlocProvider<JagaIncineratorFormBloc>(
            create: (_) =>
                sl<JagaIncineratorFormBloc>()
                  ..add(const LoadIncineratorUnitsEvent()),
            child: JagaIncineratorFormPage(initialReport: initialReport),
          );
        },
      ),
      GoRoute(
        path: jagaIncineratorDetailPath,
        name: jagaIncineratorDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final rawExtra = state.extra;
          final reportId = switch (rawExtra) {
            int id => id,
            String s => int.tryParse(s) ?? 0,
            _ => 0,
          };
          return BlocProvider<JagaIncineratorDetailBloc>(
            create: (_) {
              final bloc = sl<JagaIncineratorDetailBloc>();
              if (reportId > 0) {
                bloc.add(FetchIncineratorReportDetailEvent(reportId));
              }
              return bloc;
            },
            child: JagaIncineratorDetailPage(reportId: reportId),
          );
        },
      ),
      GoRoute(
        path: jagaBudidayaIkanPath,
        name: jagaBudidayaIkan,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => BlocProvider<JagaBudidayaIkanListBloc>(
          create: (_) =>
              sl<JagaBudidayaIkanListBloc>()
                ..add(const FetchBudidayaIkanReportsEvent()),
          child: const JagaBudidayaIkanListPage(),
        ),
      ),
      GoRoute(
        path: jagaBudidayaIkanFormPath,
        name: jagaBudidayaIkanForm,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final initialReport = state.extra is BudidayaIkanReportEntity
              ? state.extra as BudidayaIkanReportEntity
              : null;
          return BlocProvider<JagaBudidayaIkanFormBloc>(
            create: (_) =>
                sl<JagaBudidayaIkanFormBloc>()
                  ..add(const LoadBudidayaIkanSitesEvent()),
            child: JagaBudidayaIkanFormPage(initialReport: initialReport),
          );
        },
      ),
      GoRoute(
        path: jagaBudidayaIkanDetailPath,
        name: jagaBudidayaIkanDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final rawExtra = state.extra;
          final reportId = switch (rawExtra) {
            int id => id,
            String s => int.tryParse(s) ?? 0,
            _ => 0,
          };
          return BlocProvider<JagaBudidayaIkanDetailBloc>(
            create: (_) {
              final bloc = sl<JagaBudidayaIkanDetailBloc>();
              if (reportId > 0) {
                bloc.add(FetchBudidayaIkanReportDetailEvent(reportId));
              }
              return bloc;
            },
            child: JagaBudidayaIkanDetailPage(reportId: reportId),
          );
        },
      ),
      GoRoute(
        path: laporanInsidentilPath,
        name: laporanInsidentil,
        builder: (context, state) => BlocProvider(
          create: (_) =>
              sl<MyComplaintListBloc>()
                ..add(const FetchMyComplaintsEvent(isInsidentil: true)),
          child: const LaporanInsidentilListScreen(),
        ),
      ),
      GoRoute(
        path: tambahLaporanInsidentilPath,
        name: tambahLaporanInsidentil,
        pageBuilder: (context, state) {
          final initialItem = state.extra is ComplaintItem
              ? state.extra as ComplaintItem
              : null;
          return CustomTransitionPage(
            key: state.pageKey,
            child: CreateComplaintPage(
              isInsidentil: true,
              initialItem: initialItem,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: jagaTanahPath,
        name: jagaTanah,
        builder: (context, state) => BlocProvider(
          create: (_) =>
              sl<JagaTanahListBloc>()..add(const FetchJagaTanahReportsEvent()),
          child: const JagaTanahListScreen(),
        ),
      ),
      GoRoute(
        path: tambahJagaTanahPath,
        name: tambahJagaTanah,
        pageBuilder: (context, state) {
          final initialDetail = state.extra is JagaTanahDetailEntity
              ? state.extra as JagaTanahDetailEntity
              : null;
          return CustomTransitionPage(
            key: state.pageKey,
            child: BlocProvider(
              create: (_) =>
                  sl<CreateJagaTanahBloc>()
                    ..add(const LoadJagaTanahCategoriesEvent()),
              child: CreateJagaTanahPage(initialDetail: initialDetail),
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: jagaTanahDetailPath,
        name: jagaTanahDetail,
        pageBuilder: (context, state) {
          final extra = state.extra;
          final ComplaintItem? item = extra is ComplaintItem ? extra : null;
          final String reportId = item != null
              ? (item.reportId ?? '')
              : (extra?.toString() ?? '');
          return CustomTransitionPage(
            key: state.pageKey,
            child: BlocProvider(
              create: (_) {
                final bloc = sl<JagaTanahDetailBloc>();
                if (reportId.isNotEmpty) {
                  bloc.add(FetchJagaTanahDetailEvent(reportId));
                }
                return bloc;
              },
              child: JagaTanahDetailPage(reportId: reportId, initialItem: item),
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: activationDetailPath,
        name: activationDetail,
        builder: (context, state) {
          String activityId = '';
          bool autoShowInfo = false;
          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            activityId = map['activityId'] as String? ?? '';
            autoShowInfo = map['autoShowInfo'] as bool? ?? false;
          } else if (state.extra is String) {
            activityId = state.extra as String;
          }
          return ActivationDetailScreen(
            activityId: activityId,
            autoShowInfo: autoShowInfo,
          );
        },
      ),
      GoRoute(
        path: '/activation_detail',
        name: 'activation_detail',
        builder: (context, state) {
          String activityId = '';
          bool autoShowInfo = false;
          if (state.extra is Map<String, dynamic>) {
            final map = state.extra as Map<String, dynamic>;
            activityId = map['activityId'] as String? ?? '';
            autoShowInfo = map['autoShowInfo'] as bool? ?? false;
          } else if (state.extra is String) {
            activityId = state.extra as String;
          }
          return ActivationDetailScreen(
            activityId: activityId,
            autoShowInfo: autoShowInfo,
          );
        },
      ),

      // Masyarakat (Member / Dumas)
      GoRoute(
        path: masyarakatMainPath,
        name: masyarakatMain,
        builder: (context, state) => const MasyarakatMainScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MasyarakatMainScreen(),
      ),
      GoRoute(
        path: myComplaintsPath,
        name: myComplaints,
        builder: (context, state) => BlocProvider<MyComplaintListBloc>(
          create: (_) =>
              sl<MyComplaintListBloc>()..add(const FetchMyComplaintsEvent()),
          child: const MyComplaintHistoryPage(showAppBar: true),
        ),
      ),
      GoRoute(
        path: '/my-complaints',
        builder: (context, state) => BlocProvider<MyComplaintListBloc>(
          create: (_) =>
              sl<MyComplaintListBloc>()..add(const FetchMyComplaintsEvent()),
          child: const MyComplaintHistoryPage(showAppBar: true),
        ),
      ),
      GoRoute(
        path: complaintDetailPath,
        name: complaintDetail,
        pageBuilder: (context, state) {
          final item = state.extra as ComplaintItem;
          final showPoints = state.uri.queryParameters['showPoints'] == '1';
          final isInsidentil = state.uri.queryParameters['isInsidentil'] == '1';
          return CustomTransitionPage(
            key: state.pageKey,
            child: ComplaintDetailPage(
              item: item,
              showPoints: showPoints,
              isInsidentil: isInsidentil,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: '/complaint-detail',
        pageBuilder: (context, state) {
          final item = state.extra as ComplaintItem;
          final showPoints = state.uri.queryParameters['showPoints'] == '1';
          final isInsidentil = state.uri.queryParameters['isInsidentil'] == '1';
          return CustomTransitionPage(
            key: state.pageKey,
            child: ComplaintDetailPage(
              item: item,
              showPoints: showPoints,
              isInsidentil: isInsidentil,
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: createComplaintPath,
        name: createComplaint,
        pageBuilder: (context, state) {
          final initialItem = state.extra is ComplaintItem
              ? state.extra as ComplaintItem
              : null;
          return CustomTransitionPage(
            key: state.pageKey,
            child: CreateComplaintPage(initialItem: initialItem),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: '/create-complaint',
        pageBuilder: (context, state) {
          final initialItem = state.extra is ComplaintItem
              ? state.extra as ComplaintItem
              : null;
          return CustomTransitionPage(
            key: state.pageKey,
            child: CreateComplaintPage(initialItem: initialItem),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: child,
                  );
                },
          );
        },
      ),
      GoRoute(
        path: aiChatPath,
        name: aiChat,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => BlocProvider<AiChatBloc>(
          create: (_) => sl<AiChatBloc>()..add(const LoadAiChatInitialEvent()),
          child: const AiChatPage(),
        ),
      ),
      GoRoute(
        path: paymentHubPath,
        name: paymentHub,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PaymentHubPage(),
      ),
      GoRoute(
        path: paymentServicePath,
        name: paymentService,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => PaymentServicePage(
          serviceId: state.pathParameters['serviceId'] ?? '',
        ),
      ),
      GoRoute(
        path: paymentConfirmPath,
        name: paymentConfirm,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final draft = state.extra is PaymentCheckoutDraft
              ? state.extra as PaymentCheckoutDraft
              : null;
          return PaymentConfirmPage(draft: draft);
        },
      ),
      GoRoute(
        path: paymentReceiptPath,
        name: paymentReceipt,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final transaction = state.extra is PaymentTransaction
              ? state.extra as PaymentTransaction
              : null;
          return PaymentReceiptPage(
            transaction: transaction,
            fromCheckout: state.uri.queryParameters['source'] == 'checkout',
          );
        },
      ),
      GoRoute(
        path: paymentHistoryPath,
        name: paymentHistory,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PaymentHistoryPage(),
      ),
      GoRoute(
        path: bansosPath,
        name: bansos,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const BansosListPage(),
      ),
      GoRoute(
        path: bansosDetailPath,
        name: bansosDetail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final pid = int.tryParse(state.pathParameters['programId'] ?? '') ?? 0;
          return BansosDetailPage(programId: pid);
        },
      ),
      GoRoute(
        path: bansosReportFormPath,
        name: bansosReportForm,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra as BansosReportFormArgs;
          return BansosReportFormPage(
            program: args.program,
            existingReceipt: args.existingReceipt,
            isResubmit: args.isResubmit,
          );
        },
      ),
      GoRoute(
        path: memberChatListPath,
        name: memberChatList,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const MemberChatListPage(),
      ),
      GoRoute(
        path: analisisPath,
        name: analisis,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AnalisisScreen(showAppBar: true),
      ),
      GoRoute(
        path: jagaIndonesiaPintarPath,
        name: jagaIndonesiaPintar,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const JagaIndonesiaPintarPage(),
      ),
      GoRoute(
        path: memberChatNewPath,
        name: memberChatNew,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NewMemberChatPage(),
      ),
      GoRoute(
        path: memberChatRoomPath,
        name: memberChatRoom,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => MemberChatRoomPage(
          roomId: state.pathParameters['roomId'] ?? '',
        ),
      ),
      GoRoute(
        path: linmasApplicationPath,
        name: linmasApplication,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final authState = sl<AuthBloc>().state;
          final userId = authState is AuthAuthenticated
              ? authState.user.id
              : null;
          return BlocProvider<LinmasApplicationBloc>(
            create: (_) =>
                sl<LinmasApplicationBloc>()
                  ..add(FetchLinmasApplicationEvent(userId: userId)),
            child: LinmasApplicationPage(
              notificationService: sl.isRegistered<FirebaseNotificationService>()
                  ? sl<FirebaseNotificationService>()
                  : null,
            ),
          );
        },
      ),
    ],
  );

  // Navigation shortcuts
  static void toHome(BuildContext context) {
    final authState = sl<AuthBloc>().state;
    final isMember = authState is AuthAuthenticated
        ? authState.user.isMember
        : false;
    if (isMember) {
      context.goNamed(masyarakatMain);
    } else {
      context.goNamed(main);
    }
  }

  static Future<void> toAiChat(BuildContext context) {
    return context.pushNamed(aiChat);
  }

  static Future<void> toPaymentHub(BuildContext context) {
    return context.pushNamed(paymentHub);
  }

  static Future<void> toBansos(BuildContext context) {
    return context.pushNamed(bansos);
  }

  static Future<void> toPaymentService(BuildContext context, String serviceId) {
    return context.pushNamed(
      paymentService,
      pathParameters: {'serviceId': serviceId},
    );
  }

  static Future<void> toPaymentConfirm(
    BuildContext context,
    PaymentCheckoutDraft draft,
  ) {
    return context.pushNamed(paymentConfirm, extra: draft);
  }

  static Future<void> toPaymentReceipt(
    BuildContext context,
    PaymentTransaction transaction,
  ) {
    return context.pushNamed(paymentReceipt, extra: transaction);
  }

  static Future<void> toPaymentHistory(BuildContext context) {
    return context.pushNamed(paymentHistory);
  }

  static Future<void> toMemberChatList(BuildContext context) {
    return context.pushNamed(memberChatList);
  }

  static Future<int?> toAnalisis(BuildContext context) {
    return context.pushNamed<int>(analisis);
  }

  static Future<void> toJagaIndonesiaPintar(BuildContext context) {
    return context.pushNamed(jagaIndonesiaPintar);
  }

  static Future<void> toJagaIncinerator(BuildContext context) {
    return context.pushNamed(jagaIncinerator);
  }

  static Future<bool?> toJagaIncineratorForm(
    BuildContext context, {
    IncineratorReportEntity? initialReport,
  }) {
    return context.pushNamed<bool>(jagaIncineratorForm, extra: initialReport);
  }

  static Future<bool?> toJagaIncineratorDetail(
    BuildContext context,
    int reportId,
  ) {
    return context.pushNamed<bool>(jagaIncineratorDetail, extra: reportId);
  }

  static Future<void> toJagaBudidayaIkan(BuildContext context) {
    return context.pushNamed(jagaBudidayaIkan);
  }

  static Future<bool?> toJagaBudidayaIkanForm(
    BuildContext context, {
    BudidayaIkanReportEntity? initialReport,
  }) {
    return context.pushNamed<bool>(jagaBudidayaIkanForm, extra: initialReport);
  }

  static Future<bool?> toJagaBudidayaIkanDetail(
    BuildContext context,
    int reportId,
  ) {
    return context.pushNamed<bool>(jagaBudidayaIkanDetail, extra: reportId);
  }

  static Future<void> toMemberChatNew(BuildContext context) {
    return context.pushNamed(memberChatNew);
  }

  static Future<void> toMemberChatRoom(BuildContext context, String roomId) {
    return context.pushNamed(
      memberChatRoom,
      pathParameters: {'roomId': roomId},
    );
  }

  static void toMyComplaints(BuildContext context) {
    context.pushNamed(myComplaints);
  }

  static Future<bool?> toComplaintDetail(
    BuildContext context,
    ComplaintItem item, {
    bool showPoints = false,
    bool isInsidentil = false,
  }) {
    final queryParameters = <String, String>{
      if (showPoints) 'showPoints': '1',
      if (isInsidentil) 'isInsidentil': '1',
    };
    return context.pushNamed<bool>(
      complaintDetail,
      extra: item,
      queryParameters: queryParameters,
    );
  }

  static Future<bool?> toCreateComplaint(
    BuildContext context, {
    ComplaintItem? initialItem,
  }) {
    return context.pushNamed<bool>(createComplaint, extra: initialItem);
  }

  static Future<bool?> toTambahLaporanInsidentil(
    BuildContext context, {
    ComplaintItem? initialItem,
  }) {
    return context.pushNamed<bool>(
      tambahLaporanInsidentil,
      extra: initialItem,
    );
  }

  static Future<bool?> toTambahJagaTanah(
    BuildContext context, {
    JagaTanahDetailEntity? initialDetail,
  }) {
    return context.pushNamed<bool>(tambahJagaTanah, extra: initialDetail);
  }

  static Future<bool?> toJagaTanahDetail(
    BuildContext context,
    ComplaintItem item,
  ) {
    return context.pushNamed<bool>(jagaTanahDetail, extra: item);
  }

  static Future<void> toEditProfile(BuildContext context) {
    if (GoRouter.of(context).state.matchedLocation == editProfilePath) {
      return Future<void>.value();
    }
    return context.pushNamed(editProfile);
  }

  static Future<void> toLinmasApplication(BuildContext context) {
    if (GoRouter.of(context).state.matchedLocation == linmasApplicationPath) {
      return Future<void>.value();
    }
    return context.pushNamed(linmasApplication);
  }
}
