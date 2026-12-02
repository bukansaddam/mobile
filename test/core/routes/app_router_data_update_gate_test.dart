import 'dart:async';

import 'package:akar/core/di/injection_container.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/auth/presentation/pages/login_screen.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';
import 'package:akar/features/permissions/data/services/app_permission_service.dart';
import 'package:akar/features/permissions/domain/entities/app_permission_type.dart';
import 'package:akar/features/permissions/domain/entities/permission_step_status.dart';
import 'package:akar/features/permissions/domain/services/permission_gateway.dart';
import 'package:akar/features/permissions/presentation/bloc/permission_onboarding_bloc/permission_onboarding_bloc.dart';
import 'package:akar/features/permissions/presentation/pages/permission_setup_screen.dart';
import 'package:akar/features/splash/presentation/pages/splash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class _FakePermissionGateway implements PermissionGateway {
  final Map<AppPermissionType, PermissionStepStatus> checkStatuses = {};
  final Map<AppPermissionType, PermissionStepStatus> requestResults = {};

  @override
  Future<PermissionStepStatus> checkStatus(AppPermissionType type) async {
    return checkStatuses[type] ?? PermissionStepStatus.denied;
  }

  @override
  Future<PermissionStepStatus> request(AppPermissionType type) async {
    final result = requestResults[type] ?? PermissionStepStatus.denied;
    checkStatuses[type] = result;
    return result;
  }

  @override
  Future<bool> openSettings() async => true;
}

class _ControllableAuthBloc extends Fake implements AuthBloc {
  _ControllableAuthBloc(this._state);

  AuthState _state;
  final _controller = StreamController<AuthState>.broadcast();

  @override
  AuthState get state => _state;

  @override
  Stream<AuthState> get stream => _controller.stream;

  @override
  bool get isClosed => _controller.isClosed;

  void emitState(AuthState nextState) {
    _state = nextState;
    _controller.add(nextState);
  }

  @override
  void add(AuthEvent event) {}

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

class _RecordingTrackingBloc extends Fake implements TrackingBloc {
  final TrackingState _state = const TrackingState();
  final _controller = StreamController<TrackingState>.broadcast();
  final List<TrackingEvent> events = [];

  @override
  TrackingState get state => _state;

  @override
  Stream<TrackingState> get stream => _controller.stream;

  @override
  bool get isClosed => _controller.isClosed;

  @override
  void add(TrackingEvent event) {
    events.add(event);
  }

  @override
  Future<void> close() async {
    await _controller.close();
  }
}

void main() {
  const officerNeedingUpdate = UserEntity(
    id: 20,
    name: 'Linmas Wajib Update',
    role: 'officer',
    needsDataUpdate: true,
    isDataUpdated: false,
    isInitialQuizCompleted: true,
  );

  const officerUpdated = UserEntity(
    id: 20,
    name: 'Linmas Sudah Update',
    role: 'officer',
    needsDataUpdate: false,
    isDataUpdated: true,
    isInitialQuizCompleted: true,
  );

  const memberNeedingUpdate = UserEntity(
    id: 10,
    name: 'Warga',
    role: 'member',
    needsDataUpdate: true,
    isDataUpdated: false,
  );

  const authOfficerNeedingUpdate = AuthAuthenticated(
    user: officerNeedingUpdate,
    token: 'officer-token',
  );

  const authOfficerUpdated = AuthAuthenticated(
    user: officerUpdated,
    token: 'officer-token',
  );

  const authMemberNeedingUpdate = AuthAuthenticated(
    user: memberNeedingUpdate,
    token: 'member-token',
  );

  group('AppRouter.resolveRedirect data-update gate', () {
    test(
      '1. Officer with needsDataUpdate=true & hasAllPermissions=false redirects to /permission-setup',
      () {
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerNeedingUpdate,
            location: AppRouter.mainPath,
            hasAllPermissions: false,
            hasCompletedSurvey: true,
          ),
          AppRouter.permissionSetupPath,
        );
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerNeedingUpdate,
            location: AppRouter.dataUpdatePath,
            hasAllPermissions: false,
            hasCompletedSurvey: true,
          ),
          AppRouter.permissionSetupPath,
        );
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerNeedingUpdate,
            location: AppRouter.permissionSetupPath,
            hasAllPermissions: false,
            hasCompletedSurvey: true,
          ),
          isNull,
        );
      },
    );

    test(
      '2. Officer with needsDataUpdate=true & hasAllPermissions=true attempting protected or auth routes hard-redirects to /data-update',
      () {
        for (final path in [
          AppRouter.mainPath,
          AppRouter.panicPath,
          AppRouter.initialSurveyPath,
          AppRouter.notificationsPath,
          AppRouter.loginPath,
          AppRouter.permissionSetupPath,
        ]) {
          expect(
            AppRouter.resolveRedirect(
              authState: authOfficerNeedingUpdate,
              location: path,
              hasAllPermissions: true,
              hasCompletedSurvey: true,
            ),
            AppRouter.dataUpdatePath,
            reason: 'Expected $path to hard-redirect to /data-update',
          );
        }
      },
    );

    test(
      '3. Officer with needsDataUpdate=true at /data-update returns null (loop-free)',
      () {
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerNeedingUpdate,
            location: AppRouter.dataUpdatePath,
            hasAllPermissions: true,
            hasCompletedSurvey: true,
          ),
          isNull,
        );
      },
    );

    test(
      '4. Officer with needsDataUpdate=true at /emergency-call returns null (emergency bypass intact)',
      () {
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerNeedingUpdate,
            location: AppRouter.emergencyCallPath,
            hasAllPermissions: true,
            hasCompletedSurvey: true,
          ),
          isNull,
        );
      },
    );

    test(
      '5. Officer with needsDataUpdate=false at /data-update redirects to /initial-survey (survey=false) or /main (survey=true)',
      () {
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerUpdated,
            location: AppRouter.dataUpdatePath,
            hasAllPermissions: true,
            hasCompletedSurvey: false,
          ),
          AppRouter.initialSurveyPath,
        );
        expect(
          AppRouter.resolveRedirect(
            authState: authOfficerUpdated,
            location: AppRouter.dataUpdatePath,
            hasAllPermissions: true,
            hasCompletedSurvey: true,
          ),
          AppRouter.mainPath,
        );
      },
    );

    test(
      '6. Member with needsDataUpdate=true at /masyarakat/main returns null (member unaffected)',
      () {
        expect(
          AppRouter.resolveRedirect(
            authState: authMemberNeedingUpdate,
            location: AppRouter.masyarakatMainPath,
            hasAllPermissions: true,
            hasCompletedSurvey: false,
          ),
          isNull,
        );
      },
    );

    test(
      '7. Member attempting /data-update redirects to /masyarakat/main',
      () {
        expect(
          AppRouter.resolveRedirect(
            authState: authMemberNeedingUpdate,
            location: AppRouter.dataUpdatePath,
            hasAllPermissions: true,
            hasCompletedSurvey: false,
          ),
          AppRouter.masyarakatMainPath,
        );
      },
    );

    test(
      '8. authRoutingKey changes when user.requiresDataUpdate flips true -> false',
      () {
        expect(
          AppRouter.authRoutingKey(authOfficerNeedingUpdate),
          isNot(equals(AppRouter.authRoutingKey(authOfficerUpdated))),
        );
      },
    );
  });

  group('Tracking lifecycle guard when requiresDataUpdate is true', () {
    late _FakePermissionGateway gateway;
    late AppPermissionService permissionService;
    late _ControllableAuthBloc authBloc;
    late _RecordingTrackingBloc trackingBloc;

    setUp(() async {
      if (sl.isRegistered<AppPermissionService>()) {
        sl.unregister<AppPermissionService>();
      }
      gateway = _FakePermissionGateway();
      permissionService = AppPermissionService(gateway: gateway);
      sl.registerSingleton<AppPermissionService>(permissionService);
      trackingBloc = _RecordingTrackingBloc();
    });

    tearDown(() async {
      if (sl.isRegistered<AppPermissionService>()) {
        sl.unregister<AppPermissionService>();
      }
      await authBloc.close();
      await trackingBloc.close();
      permissionService.dispose();
    });

    testWidgets(
      'PermissionSetupScreen does not dispatch StartTrackingEvent when officer requiresDataUpdate=true and routes to /data-update',
      (tester) async {
        gateway.checkStatuses.addAll({
          AppPermissionType.locationWhenInUse: PermissionStepStatus.granted,
          AppPermissionType.locationAlways: PermissionStepStatus.granted,
          AppPermissionType.camera: PermissionStepStatus.granted,
          AppPermissionType.microphone: PermissionStepStatus.granted,
          AppPermissionType.notification: PermissionStepStatus.denied,
        });
        gateway.requestResults[AppPermissionType.notification] =
            PermissionStepStatus.granted;

        final permissionBloc = PermissionOnboardingBloc(
          permissionService: permissionService,
        );
        addTearDown(permissionBloc.close);

        authBloc = _ControllableAuthBloc(authOfficerNeedingUpdate);

        final router = GoRouter(
          initialLocation: AppRouter.permissionSetupPath,
          refreshListenable: permissionService,
          redirect: (context, state) => AppRouter.resolveRedirect(
            authState: authBloc.state,
            location: state.matchedLocation,
            hasAllPermissions: permissionService.hasAllRequiredPermissionsSync(
              isOfficer: true,
            ),
            hasCompletedSurvey: true,
          ),
          routes: [
            GoRoute(
              path: AppRouter.permissionSetupPath,
              name: AppRouter.permissionSetup,
              builder: (context, state) => const PermissionSetupScreen(),
            ),
            GoRoute(
              path: AppRouter.dataUpdatePath,
              name: AppRouter.dataUpdate,
              builder: (context, state) =>
                  const Scaffold(body: Text('Data Update Destination')),
            ),
            GoRoute(
              path: AppRouter.mainPath,
              name: AppRouter.main,
              builder: (context, state) =>
                  const Scaffold(body: Text('Main Destination')),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<PermissionOnboardingBloc>.value(
                value: permissionBloc,
              ),
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<TrackingBloc>.value(value: trackingBloc),
            ],
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.text('Izinkan'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(trackingBloc.events.whereType<StartTrackingEvent>(), isEmpty);
        expect(find.text('Data Update Destination'), findsOneWidget);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          equals(AppRouter.dataUpdatePath),
        );
      },
    );

    testWidgets(
      'LoginScreen dispatches StopTrackingEvent (not StartTrackingEvent) and navigates to /data-update when officer requiresDataUpdate=true',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(600, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        for (final step in permissionService.stepsForRole(isOfficer: true)) {
          gateway.checkStatuses[step.type] = PermissionStepStatus.granted;
        }
        await permissionService.refreshStatuses(isOfficer: true);

        authBloc = _ControllableAuthBloc(const AuthUnauthenticated());
        final router = GoRouter(
          initialLocation: '${AppRouter.loginPath}?role=linmas',
          routes: [
            GoRoute(
              path: AppRouter.loginPath,
              name: AppRouter.login,
              builder: (context, state) =>
                  LoginScreen(role: state.uri.queryParameters['role']),
            ),
            GoRoute(
              path: AppRouter.dataUpdatePath,
              name: AppRouter.dataUpdate,
              builder: (context, state) =>
                  const Scaffold(body: Text('Data Update Destination')),
            ),
            GoRoute(
              path: AppRouter.mainPath,
              name: AppRouter.main,
              builder: (context, state) =>
                  const Scaffold(body: Text('Main Destination')),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<TrackingBloc>.value(value: trackingBloc),
            ],
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        authBloc.emitState(authOfficerNeedingUpdate);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Data Update Destination'), findsOneWidget);
        expect(trackingBloc.events.whereType<StartTrackingEvent>(), isEmpty);
        expect(
          trackingBloc.events.whereType<StopTrackingEvent>(),
          hasLength(1),
        );
      },
    );

    testWidgets(
      'SplashScreen dispatches StopTrackingEvent (not StartTrackingEvent) and navigates to /data-update when officer requiresDataUpdate=true',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 780));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        for (final step in permissionService.stepsForRole(isOfficer: true)) {
          gateway.checkStatuses[step.type] = PermissionStepStatus.granted;
        }
        await permissionService.refreshStatuses(isOfficer: true);

        authBloc = _ControllableAuthBloc(authOfficerNeedingUpdate);
        final router = GoRouter(
          initialLocation: AppRouter.splashPath,
          routes: [
            GoRoute(
              path: AppRouter.splashPath,
              name: AppRouter.splash,
              builder: (context, state) => const SplashScreen(),
            ),
            GoRoute(
              path: AppRouter.dataUpdatePath,
              name: AppRouter.dataUpdate,
              builder: (context, state) =>
                  const Scaffold(body: Text('Data Update Destination')),
            ),
            GoRoute(
              path: AppRouter.mainPath,
              name: AppRouter.main,
              builder: (context, state) =>
                  const Scaffold(body: Text('Main Destination')),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<TrackingBloc>.value(value: trackingBloc),
            ],
            child: MaterialApp.router(
              theme: AppTheme.lightTheme,
              routerConfig: router,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
            ),
          ),
        );

        await tester.pump(const Duration(seconds: 3));
        await tester.pump();

        expect(find.text('Data Update Destination'), findsOneWidget);
        expect(trackingBloc.events.whereType<StartTrackingEvent>(), isEmpty);
        expect(
          trackingBloc.events.whereType<StopTrackingEvent>(),
          hasLength(1),
        );
      },
    );
  });
}
