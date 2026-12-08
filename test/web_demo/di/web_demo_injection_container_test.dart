import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/bloc/analisis_bloc/analisis_bloc.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/dashboard/presentation/bloc/member_dashboard_bloc.dart';
import 'package:akar/features/linmas/data_update/presentation/bloc/data_update_bloc/data_update_bloc.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/bloc/institusi_bloc/institusi_bloc.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/bloc/organisasi_bloc/organisasi_bloc.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/bloc/tokoh_bloc/tokoh_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_detail_bloc/jaga_budidaya_ikan_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_form_bloc/jaga_budidaya_ikan_form_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_list_bloc/jaga_budidaya_ikan_list_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_detail_bloc/jaga_incinerator_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_form_bloc/jaga_incinerator_form_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_list_bloc/jaga_incinerator_list_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/create_jaga_tanah_bloc/create_jaga_tanah_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_detail_bloc/jaga_tanah_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_list_bloc/jaga_tanah_list_bloc.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/panic/presentation/bloc/panic_bloc/panic_bloc.dart';
import 'package:akar/features/linmas/presensi/presentation/bloc/presensi_bloc/presensi_bloc.dart';
import 'package:akar/features/linmas/ronda_malam/presentation/bloc/ronda_bloc/ronda_bloc.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/complaint_detail_bloc/complaint_detail_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/complaint_list_bloc/complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/create_complaint_bloc/create_complaint_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/location_picker_bloc/location_picker_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/my_complaint_list_bloc/my_complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/bloc/linmas_application_bloc/linmas_application_bloc.dart';
import 'package:akar/features/masyarakat/main/presentation/bloc/main_bloc/main_bloc.dart';
import 'package:akar/features/notifications/presentation/bloc/notification_bloc/notification_bloc.dart';
import 'package:akar/features/permissions/presentation/bloc/permission_onboarding_bloc/permission_onboarding_bloc.dart';
import 'package:akar/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_bloc.dart';
import 'package:akar/features/vouchers/presentation/bloc/redeem_voucher_bloc/redeem_voucher_bloc.dart';
import 'package:akar/features/vouchers/presentation/bloc/voucher_list_bloc/voucher_list_bloc.dart';
import 'package:akar/web_demo/di/web_demo_injection_container.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('WebDemoInjectionContainer', () {
    test(
      'does not import injection_container.dart, dio_client.dart, api_constants.dart, or *_remote_datasource_impl',
      () {
        final file = File(
          'lib/web_demo/di/web_demo_injection_container.dart',
        );
        expect(file.existsSync(), isTrue);
        final source = file.readAsStringSync();

        expect(source, isNot(contains('injection_container.dart')));
        expect(source, isNot(contains('dio_client.dart')));
        expect(source, isNot(contains('api_constants.dart')));
        expect(source, isNot(contains('_remote_datasource_impl')));
        expect(source, isNot(contains('BansosRemoteDatasourceImpl')));
        expect(source, isNot(contains('JagaIncineratorRemoteDataSourceImpl')));
        expect(
          source,
          isNot(contains('JagaBudidayaIkanRemoteDataSourceImpl')),
        );
      },
    );

    test(
      'initWebDemoDependencies registers and resolves all root and feature BLoCs',
      () async {
        await initWebDemoDependencies();

        // 17 root BLoCs from MyApp
        expect(webDemoSl<ThemeBloc>(), isA<ThemeBloc>());
        expect(webDemoSl<AuthBloc>(), isA<AuthBloc>());
        expect(webDemoSl<ProfileBloc>(), isA<ProfileBloc>());
        expect(webDemoSl<TrackingBloc>(), isA<TrackingBloc>());
        expect(webDemoSl<ActivationBloc>(), isA<ActivationBloc>());
        expect(webDemoSl<AnalisisBloc>(), isA<AnalisisBloc>());
        expect(webDemoSl<PanicBloc>(), isA<PanicBloc>());
        expect(webDemoSl<PresensiBloc>(), isA<PresensiBloc>());
        expect(webDemoSl<RondaBloc>(), isA<RondaBloc>());
        expect(webDemoSl<TokohBloc>(), isA<TokohBloc>());
        expect(webDemoSl<OrganisasiBloc>(), isA<OrganisasiBloc>());
        expect(webDemoSl<InstitusiBloc>(), isA<InstitusiBloc>());
        expect(webDemoSl<BankSampahBloc>(), isA<BankSampahBloc>());
        expect(webDemoSl<MijelBloc>(), isA<MijelBloc>());
        expect(webDemoSl<MainBloc>(), isA<MainBloc>());
        expect(webDemoSl<SurveyBloc>(), isA<SurveyBloc>());
        expect(webDemoSl<NotificationBloc>(), isA<NotificationBloc>());
        expect(webDemoSl<BansosBloc>(), isA<BansosBloc>());
        expect(
          webDemoSl<JagaIncineratorListBloc>(),
          isA<JagaIncineratorListBloc>(),
        );
        expect(
          webDemoSl<JagaIncineratorFormBloc>(),
          isA<JagaIncineratorFormBloc>(),
        );
        expect(
          webDemoSl<JagaIncineratorDetailBloc>(),
          isA<JagaIncineratorDetailBloc>(),
        );
        expect(
          webDemoSl<JagaBudidayaIkanListBloc>(),
          isA<JagaBudidayaIkanListBloc>(),
        );
        expect(
          webDemoSl<JagaBudidayaIkanFormBloc>(),
          isA<JagaBudidayaIkanFormBloc>(),
        );
        expect(
          webDemoSl<JagaBudidayaIkanDetailBloc>(),
          isA<JagaBudidayaIkanDetailBloc>(),
        );

        // Critical feature BLoCs
        expect(
          webDemoSl<PermissionOnboardingBloc>(),
          isA<PermissionOnboardingBloc>(),
        );
        expect(webDemoSl<DataUpdateBloc>(), isA<DataUpdateBloc>());
        expect(webDemoSl<MemberDashboardBloc>(), isA<MemberDashboardBloc>());
        expect(webDemoSl<AnnouncementBloc>(), isA<AnnouncementBloc>());
        expect(webDemoSl<CreateComplaintBloc>(), isA<CreateComplaintBloc>());
        expect(webDemoSl<MyComplaintListBloc>(), isA<MyComplaintListBloc>());
        expect(webDemoSl<ComplaintDetailBloc>(), isA<ComplaintDetailBloc>());
        expect(webDemoSl<ComplaintListBloc>(), isA<ComplaintListBloc>());
        expect(webDemoSl<JagaTanahListBloc>(), isA<JagaTanahListBloc>());
        expect(webDemoSl<CreateJagaTanahBloc>(), isA<CreateJagaTanahBloc>());
        expect(webDemoSl<JagaTanahDetailBloc>(), isA<JagaTanahDetailBloc>());
        expect(webDemoSl<PipAssistanceBloc>(), isA<PipAssistanceBloc>());
        expect(webDemoSl<PipComplaintBloc>(), isA<PipComplaintBloc>());
        expect(webDemoSl<LocationPickerBloc>(), isA<LocationPickerBloc>());
        expect(webDemoSl<VoucherListBloc>(), isA<VoucherListBloc>());
        expect(webDemoSl<RedeemVoucherBloc>(), isA<RedeemVoucherBloc>());
        expect(webDemoSl<AiChatBloc>(), isA<AiChatBloc>());
        expect(
          webDemoSl<LinmasApplicationBloc>(),
          isA<LinmasApplicationBloc>(),
        );
      },
    );
  });

  group('WebDemoLaunchOptions', () {
    test(
      'sanitizes hostile and unknown query parameters with safe fallbacks',
      () {
        final options = WebDemoLaunchOptions.fromUri(
          Uri.parse(
            'https://x.com/mobile/?role=root&route=javascript:alert(1)&theme=neon&embed=maybe',
          ),
        );

        expect(options.role, WebDemoRole.masyarakat);
        expect(options.themeMode, ThemeMode.light);
        expect(options.embed, isFalse);
        expect(options.controls, isTrue);
        expect(options.initialRoute, isNull);
      },
    );

    test('parses valid embed, role, theme, controls, and route parameters', () {
      final embedDefaultControls = WebDemoLaunchOptions.fromUri(
        Uri.parse(
          'https://x.com/mobile/?embed=true&role=linmas&theme=dark&route=mijel',
        ),
      );
      expect(embedDefaultControls.embed, isTrue);
      expect(embedDefaultControls.controls, isFalse);
      expect(embedDefaultControls.role, WebDemoRole.linmas);
      expect(embedDefaultControls.themeMode, ThemeMode.dark);
      expect(embedDefaultControls.initialRoute, 'mijel');

      final embedExplicitControls = WebDemoLaunchOptions.fromUri(
        Uri.parse('https://x.com/mobile/?embed=true&controls=true'),
      );
      expect(embedExplicitControls.embed, isTrue);
      expect(embedExplicitControls.controls, isTrue);
    });
  });

  group('WebDemoSessionController', () {
    test(
      'handles rapid switchRole -> switchRole -> resetDemo cleanly without race errors',
      () async {
        await initWebDemoDependencies();
        final navigatedPaths = <String>[];
        final controller = WebDemoSessionController(
          navigateCallback: navigatedPaths.add,
        );

        final initialGen = controller.sessionGeneration;

        // Fire rapid transitions without awaiting between them
        final f1 = controller.switchRole(WebDemoRole.linmas);
        final f2 = controller.switchRole(WebDemoRole.masyarakat);
        final f3 = controller.resetDemo();

        await Future.wait([f1, f2, f3]);

        expect(controller.role, WebDemoRole.masyarakat);
        expect(controller.sessionGeneration, greaterThan(initialGen + 2));

        final cachedUser = await webDemoSl<AuthLocalDatasource>().getUser();
        expect(cachedUser, isNotNull);
        expect(cachedUser!.role, 'member');
        expect(cachedUser.name, 'Rina Wulandari');

        // Route navigation allowlist check
        navigatedPaths.clear();
        expect(controller.navigateToSlug('mijel'), isTrue);
        expect(navigatedPaths, ['/mijel']);
        expect(controller.navigateToSlug('javascript:alert(1)'), isFalse);
        expect(navigatedPaths, ['/mijel']);

        controller.dispose();
      },
    );

    test(
      'setThemeMode updates singleton ThemeBloc state and ThemeBloc resolves as singleton',
      () async {
        await initWebDemoDependencies();
        final blocA = webDemoSl<ThemeBloc>();
        final blocB = webDemoSl<ThemeBloc>();
        expect(identical(blocA, blocB), isTrue);

        final controller = WebDemoSessionController();
        controller.setThemeMode(ThemeMode.dark);
        await Future<void>.delayed(Duration.zero);

        expect(controller.themeMode, ThemeMode.dark);
        expect(blocA.state.themeMode, ThemeMode.dark);

        controller.dispose();
      },
    );

    test(
      'resetDemo followed rapidly by switchRole still clears media/store and lands on new role',
      () async {
        await initWebDemoDependencies();
        final controller = WebDemoSessionController();

        final virtualPath = WebDemoMediaRegistry.instance.registerBytes(
          bytes: Uint8List.fromList([1, 2, 3]),
          filename: 'evidence.jpg',
        );
        expect(WebDemoMediaRegistry.instance.isKnownVirtualPath(virtualPath), isTrue);

        final f1 = controller.resetDemo();
        final f2 = controller.switchRole(WebDemoRole.linmas);
        await Future.wait([f1, f2]);

        expect(WebDemoMediaRegistry.instance.isKnownVirtualPath(virtualPath), isFalse);
        expect(controller.role, WebDemoRole.linmas);
        expect(WebDemoSessionStore.instance.activeRole, WebDemoRole.linmas);

        final cachedUser = await webDemoSl<AuthLocalDatasource>().getUser();
        expect(cachedUser, isNotNull);
        expect(cachedUser!.role, 'officer');

        controller.dispose();
      },
    );

    test(
      'AnnouncementBloc resolves audience from activeRole and resetDemo navigates to splash',
      () async {
        final navigatedPaths = <String>[];
        await initWebDemoDependencies();
        final controller = WebDemoSessionController(
          navigateCallback: navigatedPaths.add,
        );

        await controller.switchRole(WebDemoRole.linmas);
        final linmasAnnouncementBloc = webDemoSl<AnnouncementBloc>();
        expect(linmasAnnouncementBloc.audience, 'officers');
        await linmasAnnouncementBloc.close();

        await controller.resetDemo();
        expect(navigatedPaths.last, '/');

        final roleFuture = controller.switchRole(WebDemoRole.masyarakat);
        expect(controller.navigateToSlug('aduan'), isTrue);
        await roleFuture;
        await Future<void>.delayed(Duration.zero);
        expect(navigatedPaths.last, '/masyarakat/my-complaints');

        final citizenAnnouncementBloc = webDemoSl<AnnouncementBloc>();
        expect(citizenAnnouncementBloc.audience, 'public');
        await citizenAnnouncementBloc.close();

        await controller.resetDemo();
        expect(navigatedPaths.last, '/');

        controller.dispose();
      },
    );

    test(
      'initWebDemoDependencies(startAuthenticated: false) starts unauthenticated, syncs role on login, and preserves session on resetDemo',
      () async {
        // First simulate a prior logged-in session left in localStorage.
        await initWebDemoDependencies(
          initialRole: WebDemoRole.linmas,
          startAuthenticated: true,
        );
        expect(webDemoSl<AuthBloc>().state, isA<AuthAuthenticated>());

        // Page refresh: startAuthenticated: false clears session -> AuthUnauthenticated.
        await initWebDemoDependencies(startAuthenticated: false);
        expect(webDemoSl<AuthBloc>().state, isA<AuthUnauthenticated>());

        final navigatedPaths = <String>[];
        final controller = WebDemoSessionController(
          navigateCallback: navigatedPaths.add,
        );

        // Reset before logging in keeps user unauthenticated and goes to Splash.
        await controller.resetDemo();
        expect(webDemoSl<AuthBloc>().state, isA<AuthUnauthenticated>());
        expect(navigatedPaths.last, '/');

        // User logs in as Linmas via LoginScreen -> AuthBloc authenticates & controller syncs role.
        final authBloc = webDemoSl<AuthBloc>();
        final loggedIn = authBloc.stream.firstWhere(
          (state) => state is AuthAuthenticated,
        );
        authBloc.add(
          const LoginEvent(
            username: 'budi.linmas',
            password: 'demo1234',
            expectOfficer: true,
          ),
        );
        await loggedIn;
        await Future<void>.delayed(Duration.zero);

        expect(controller.role, WebDemoRole.linmas);

        // Reset Demo after login keeps the logged-in session and navigates to Splash.
        await controller.resetDemo();
        expect(webDemoSl<AuthBloc>().state, isA<AuthAuthenticated>());
        expect(
          (webDemoSl<AuthBloc>().state as AuthAuthenticated).user.role,
          'officer',
        );
        expect(navigatedPaths.last, '/');

        controller.dispose();
      },
    );

    test(
      'WebDemoLaunchOptions.shouldStartAuthenticated is false on normal load/refresh and true on explicit role/route',
      () {
        final normalLoad = WebDemoLaunchOptions.fromUri(
          Uri.parse('http://127.0.0.1:8788/mobile/'),
        );
        expect(normalLoad.shouldStartAuthenticated, isFalse);

        final hashRefresh = WebDemoLaunchOptions.fromUri(
          Uri.parse('http://127.0.0.1:8788/mobile/#/main'),
        );
        expect(hashRefresh.shouldStartAuthenticated, isFalse);

        final explicitRole = WebDemoLaunchOptions.fromUri(
          Uri.parse('http://127.0.0.1:8788/mobile/?role=linmas'),
        );
        expect(explicitRole.shouldStartAuthenticated, isTrue);
        expect(explicitRole.role, WebDemoRole.linmas);

        final explicitRoute = WebDemoLaunchOptions.fromUri(
          Uri.parse('http://127.0.0.1:8788/mobile/?route=aduan'),
        );
        expect(explicitRoute.shouldStartAuthenticated, isTrue);
      },
    );

    test(
      'navigateToSlug pushes target on top of active role home so Back button can pop',
      () async {
        final jumps = <(String, String)>[];
        await initWebDemoDependencies(initialRole: WebDemoRole.masyarakat);
        final controller = WebDemoSessionController(
          initialRole: WebDemoRole.masyarakat,
          navigateCallback: (_) {},
          quickJumpCallback: (home, target) => jumps.add((home, target)),
        );

        expect(controller.navigateToSlug('aduan'), isTrue);
        expect(jumps.last, ('/masyarakat/main', '/masyarakat/my-complaints'));

        await controller.switchRole(WebDemoRole.linmas);
        expect(controller.navigateToSlug('presensi'), isTrue);
        expect(jumps.last, ('/main', '/presensi'));

        controller.dispose();
      },
    );
  });
}
