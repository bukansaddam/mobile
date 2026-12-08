import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/bloc/analisis_bloc/analisis_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/pages/analisis_screen.dart';
import 'package:akar/features/linmas/bank_sampah/domain/entities/bank_sampah_report_entity.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/main/presentation/pages/main_screen.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/member_chat/presentation/widgets/member_chat_app_bar_button.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/panic/presentation/bloc/panic_bloc/panic_bloc.dart';
import 'package:akar/features/notifications/presentation/bloc/notification_bloc/notification_bloc.dart';
import 'package:akar/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:akar/features/profile/presentation/pages/linmas_profile_screen.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_bloc.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthBloc extends Fake implements AuthBloc {
  _FakeAuthBloc(this._state);
  final AuthState _state;
  @override
  AuthState get state => _state;
  @override
  Stream<AuthState> get stream => const Stream.empty();
  @override
  void add(AuthEvent event) {}
}

class _FakePanicBloc extends Fake implements PanicBloc {
  @override
  PanicState get state => const PanicInitial();
  @override
  Stream<PanicState> get stream => const Stream.empty();
}

class _FakeSurveyBloc extends Fake implements SurveyBloc {
  @override
  SurveyState get state => const SurveyInitialState();
  @override
  Stream<SurveyState> get stream => const Stream.empty();
}

class _FakeProfileBloc extends Fake implements ProfileBloc {
  @override
  ProfileState get state => ProfileInitial();
  @override
  Stream<ProfileState> get stream => const Stream.empty();
  @override
  void add(ProfileEvent event) {}
}

class _FakeNotificationBloc extends Fake implements NotificationBloc {
  @override
  NotificationState get state => const NotificationState();
  @override
  Stream<NotificationState> get stream => const Stream.empty();
}

class _FakeActivationBloc extends Fake implements ActivationBloc {
  @override
  ActivationState get state => const ActivationState(activities: []);
  @override
  Stream<ActivationState> get stream => const Stream.empty();
  @override
  void add(ActivationEvent event) {}
}

class _FakeAnalisisBloc extends Fake implements AnalisisBloc {
  @override
  AnalisisState get state => const AnalisisState();
  @override
  Stream<AnalisisState> get stream => const Stream.empty();
  @override
  void add(AnalisisEvent event) {}
}

class _FakeBankSampahBloc extends Fake implements BankSampahBloc {
  @override
  BankSampahState get state => BankSampahInitial();
  @override
  Stream<BankSampahState> get stream => const Stream.empty();
  @override
  List<BankSampahReportEntity> get listReports => const [];
}

class _FakeMijelBloc extends Fake implements MijelBloc {
  @override
  MijelState get state => const MijelState();
  @override
  Stream<MijelState> get stream => const Stream.empty();
  @override
  void add(MijelEvent event) {}
}

void main() {
  const linmasUser = UserEntity(
    id: 1,
    name: 'Petugas Linmas',
    role: 'officer',
    needsDataUpdate: false,
    isDataUpdated: true,
    isInitialQuizCompleted: true,
  );

  const memberUser = UserEntity(
    id: 2,
    name: 'Warga',
    role: 'member',
    needsDataUpdate: false,
    isDataUpdated: true,
  );

  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  setUp(() {
    MemberChatMockStore.instance.resetForTest();
  });

  group('Analisis & Chat Navigation Redesign', () {
    test('AppRouter.resolveRedirect enforces Linmas role on /analisis', () {
      expect(
        AppRouter.resolveRedirect(
          authState: const AuthAuthenticated(user: linmasUser, token: 't'),
          location: AppRouter.analisisPath,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        ),
        isNull,
      );

      expect(
        AppRouter.resolveRedirect(
          authState: const AuthAuthenticated(user: memberUser, token: 't'),
          location: AppRouter.analisisPath,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        ),
        AppRouter.masyarakatMainPath,
      );

      expect(
        AppRouter.resolveRedirect(
          authState: const AuthUnauthenticated(),
          location: AppRouter.analisisPath,
          hasAllPermissions: true,
          hasCompletedSurvey: true,
        ),
        AppRouter.welcomePath,
      );
    });

    testWidgets(
      'MainScreen replaces Analisis bottom nav tab with Chat + unread badge and removes AppBar chat button',
      (tester) async {
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(
                value: _FakeAuthBloc(const AuthUnauthenticated()),
              ),
              BlocProvider<PanicBloc>.value(value: _FakePanicBloc()),
              BlocProvider<SurveyBloc>.value(value: _FakeSurveyBloc()),
              BlocProvider<NotificationBloc>.value(
                value: _FakeNotificationBloc(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const MainScreen(showNotificationButton: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MemberChatAppBarButton), findsNothing);
        expect(find.text('Chat'), findsOneWidget);
        expect(find.text('Analisis'), findsNothing);
        expect(find.text('3'), findsOneWidget);
      },
    );

    testWidgets(
      'LinmasProfileScreen opens Analisis Aktivitas and forwards returned tab index to onNavigateToTab',
      (tester) async {
        int? navigatedTab;
        final router = GoRouter(
          initialLocation: '/profile',
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, _) => LinmasProfileScreen(
                onNavigateToTab: (tab) => navigatedTab = tab,
              ),
            ),
            GoRoute(
              path: AppRouter.analisisPath,
              name: AppRouter.analisis,
              builder: (_, _) => const AnalisisScreen(showAppBar: true),
            ),
          ],
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(
                value: _FakeAuthBloc(
                  const AuthAuthenticated(user: linmasUser, token: 't'),
                ),
              ),
              BlocProvider<ProfileBloc>.value(value: _FakeProfileBloc()),
              BlocProvider<ActivationBloc>.value(value: _FakeActivationBloc()),
              BlocProvider<AnalisisBloc>.value(value: _FakeAnalisisBloc()),
              BlocProvider<BankSampahBloc>.value(value: _FakeBankSampahBloc()),
              BlocProvider<MijelBloc>.value(value: _FakeMijelBloc()),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Analisis Aktivitas'));
        await tester.tap(find.text('Analisis Aktivitas'));
        await tester.pumpAndSettle();

        expect(find.text('Analisis'), findsOneWidget);

        await tester.tap(find.text('Daftar Tugas'));
        await tester.pumpAndSettle();

        expect(navigatedTab, 2);
      },
    );
  });
}
