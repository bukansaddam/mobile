import 'dart:async';

import 'package:akar/core/di/service_locator.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/core/routes/app_router.dart';
import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:akar/features/bansos/data/datasources/bansos_mock_datasource.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_remote_datasource.dart';
import 'package:akar/features/linmas/member_chat/presentation/state/member_chat_mock_store.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_demo_datasource.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';
import 'package:akar/features/payment/presentation/state/payment_mock_store.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:material_ui/material_ui.dart';

/// Coordinates active demo persona, theme mode, session resets, and allowlisted
/// deep-link navigation for the Web Demo embed runtime.
class WebDemoSessionController extends ChangeNotifier {
  WebDemoSessionController({
    WebDemoRole initialRole = WebDemoRole.masyarakat,
    ThemeMode initialThemeMode = ThemeMode.light,
    String? initialRouteSlug,
    void Function(String path)? navigateCallback,
    void Function(String homePath, String targetPath)? quickJumpCallback,
  }) : _role = initialRole,
       _themeMode = initialThemeMode,
       _pendingRouteSlug = WebDemoLaunchOptions.sanitizeRouteSlug(
         initialRouteSlug,
       ),
       _navigateCallback =
           navigateCallback ?? ((path) => AppRouter.router.go(path)),
       _quickJumpCallback =
           quickJumpCallback ??
           (navigateCallback != null
               ? ((_, targetPath) => navigateCallback(targetPath))
               : _defaultQuickJump) {
    _attachAuthSync();
  }

  static void _defaultQuickJump(String homePath, String targetPath) {
    final router = AppRouter.router;
    router.go(homePath);
    unawaited(router.push(targetPath));
  }

  final void Function(String path) _navigateCallback;
  final void Function(String homePath, String targetPath) _quickJumpCallback;

  StreamSubscription<AuthState>? _authSubscription;
  WebDemoRole _role;
  ThemeMode _themeMode;
  int _sessionGeneration = 0;
  int _inFlightOps = 0;
  String? _pendingRouteSlug;
  Future<void> _operationQueue = Future<void>.value();

  void _attachAuthSync() {
    if (!sl.isRegistered<AuthBloc>()) return;
    final authBloc = sl<AuthBloc>();
    _syncFromAuthState(authBloc.state, notify: false);
    _authSubscription = authBloc.stream.listen(
      (state) => _syncFromAuthState(state, notify: true),
    );
  }

  void _syncFromAuthState(AuthState state, {required bool notify}) {
    if (state is! AuthAuthenticated) return;
    final resolvedRole = state.user.role == 'officer'
        ? WebDemoRole.linmas
        : WebDemoRole.masyarakat;
    if (_role == resolvedRole) return;
    _role = resolvedRole;
    WebDemoSessionStore.instance.switchRole(resolvedRole);
    if (notify) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  /// Currently selected demo persona.
  WebDemoRole get role => _role;

  /// Currently selected theme mode.
  ThemeMode get themeMode => _themeMode;

  /// Monotonically incremented on every role switch or demo reset.
  int get sessionGeneration => _sessionGeneration;

  /// Queued route slug waiting for router readiness, or `null`.
  String? get pendingRouteSlug => _pendingRouteSlug;

  /// Switches the active demo persona to [nextRole], persists the seeded user
  /// and tokens into [AuthLocalDatasource], and refreshes [AuthBloc].
  Future<void> switchRole(WebDemoRole nextRole) {
    return _enqueue(() async {
      _role = nextRole;
      WebDemoSessionStore.instance.switchRole(nextRole);
      await _seedAuthSession(nextRole);
      _navigateToRoleHome(nextRole);
      _sessionGeneration++;
      notifyListeners();
      AppLogger.i('[WEB_DEMO_SESSION] Switched role to ${nextRole.name}');
    });
  }

  /// Updates the active [ThemeMode] and syncs [ThemeBloc] when registered.
  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    if (sl.isRegistered<ThemeBloc>()) {
      sl<ThemeBloc>().add(ChangeThemeModeEvent(mode));
    }
    notifyListeners();
  }

  /// Resets all in-memory demo fixtures, media uploads, offline caches, and
  /// mock stores. If the user is already authenticated, their logged-in session
  /// is preserved (re-seeded for the active persona); otherwise they remain
  /// unauthenticated. Navigates to Splash (`/`).
  Future<void> resetDemo() {
    return _enqueue(() async {
      final activeRole = _role;
      final wasAuthenticated =
          !sl.isRegistered<AuthBloc>() ||
          sl<AuthBloc>().state is AuthAuthenticated;
      final store = WebDemoSessionStore.instance;
      store.reset();
      store.switchRole(activeRole);

      WebDemoMediaRegistry.instance.clear();
      MemberChatMockStore.instance.reset();
      PaymentMockStore.instance.reset();

      if (sl.isRegistered<MijelRemoteDataSource>()) {
        final mijelDs = sl<MijelRemoteDataSource>();
        if (mijelDs is MijelDemoDataSourceImpl) {
          mijelDs.reset();
        }
      }
      if (sl.isRegistered<BansosRemoteDatasource>()) {
        final bansosDs = sl<BansosRemoteDatasource>();
        if (bansosDs is BansosMockDatasource) {
          bansosDs.reset();
        }
      }
      if (sl.isRegistered<JagaIncineratorRemoteDataSource>()) {
        final incDs = sl<JagaIncineratorRemoteDataSource>();
        if (incDs is JagaIncineratorDemoDataSourceImpl) {
          incDs.reset();
        }
      }
      if (sl.isRegistered<JagaBudidayaIkanRemoteDataSource>()) {
        final bdiDs = sl<JagaBudidayaIkanRemoteDataSource>();
        if (bdiDs is JagaBudidayaIkanDemoDataSourceImpl) {
          bdiDs.reset();
        }
      }

      if (sl.isRegistered<OfflineQueueLocalDatasource>()) {
        await sl<OfflineQueueLocalDatasource>().clearAll();
      }
      if (sl.isRegistered<OfflineMasterCacheLocalDatasource>()) {
        await sl<OfflineMasterCacheLocalDatasource>().clearAll();
      }

      if (wasAuthenticated) {
        await _seedAuthSession(activeRole);
      } else if (sl.isRegistered<AuthLocalDatasource>()) {
        await sl<AuthLocalDatasource>().clearSession();
      }
      _navigateToSplash();
      _sessionGeneration++;
      notifyListeners();
      AppLogger.i(
        '[WEB_DEMO_SESSION] Demo reset complete (role=${activeRole.name}, auth=$wasAuthenticated, gen=$_sessionGeneration)',
      );
    });
  }

  /// Validates [slug] against [WebDemoLaunchOptions.allowedRouteSlugs] and
  /// navigates to the matching route, returning `true` if allowlisted.
  bool navigateToSlug(String slug) {
    final sanitized = WebDemoLaunchOptions.sanitizeRouteSlug(slug);
    final path = WebDemoLaunchOptions.resolvePathForSlug(sanitized);
    if (sanitized == null || path == null) {
      AppLogger.w('[WEB_DEMO_SESSION] Rejected unknown route slug: $slug');
      return false;
    }

    final needsAuthSeed =
        sl.isRegistered<AuthBloc>() &&
        sl<AuthBloc>().state is! AuthAuthenticated;

    if (_inFlightOps > 0 || needsAuthSeed) {
      _enqueue(() async {
        if (sl.isRegistered<AuthBloc>() &&
            sl<AuthBloc>().state is! AuthAuthenticated) {
          final targetRole = _roleForPath(path);
          _role = targetRole;
          WebDemoSessionStore.instance.switchRole(targetRole);
          await _seedAuthSession(targetRole);
          notifyListeners();
        }
        _performNavigate(sanitized, path);
      });
      return true;
    }

    _performNavigate(sanitized, path);
    return true;
  }

  WebDemoRole _roleForPath(String path) {
    if (path.startsWith('/masyarakat/')) {
      return WebDemoRole.masyarakat;
    }
    const sharedPaths = <String>{
      '/pembayaran',
      '/ai-chat',
      '/notifications',
      '/edit-profile',
    };
    if (sharedPaths.contains(path)) {
      return _role;
    }
    return WebDemoRole.linmas;
  }

  void _performNavigate(String sanitized, String path) {
    final homePath = _role == WebDemoRole.linmas ? '/main' : '/masyarakat/main';
    try {
      _quickJumpCallback(homePath, path);
      _pendingRouteSlug = null;
    } catch (e) {
      AppLogger.w(
        '[WEB_DEMO_SESSION] Router not ready for $path, queuing pending slug ($e)',
      );
      _pendingRouteSlug = sanitized;
    }
  }

  void _navigateToSplash() {
    try {
      _navigateCallback(AppRouter.splashPath);
      _pendingRouteSlug = null;
    } catch (e) {
      AppLogger.w(
        '[WEB_DEMO_SESSION] Router not ready for ${AppRouter.splashPath} during reset ($e)',
      );
    }
  }

  void _navigateToRoleHome(WebDemoRole role) {
    final homePath = role == WebDemoRole.linmas ? '/main' : '/masyarakat/main';
    try {
      _navigateCallback(homePath);
      _pendingRouteSlug = null;
    } catch (e) {
      AppLogger.w(
        '[WEB_DEMO_SESSION] Router not ready for $homePath during reset ($e)',
      );
    }
  }

  /// Navigates to [pendingRouteSlug] if one is queued and clears the queue.
  void consumePendingRoute() {
    final slug = _pendingRouteSlug;
    if (slug == null) return;
    _pendingRouteSlug = null;
    navigateToSlug(slug);
  }

  Future<void> _enqueue(Future<void> Function() task) {
    _inFlightOps++;
    final next = _operationQueue.then((_) async {
      try {
        await task();
      } finally {
        _inFlightOps--;
      }
    });
    _operationQueue = next.catchError((Object error, StackTrace stackTrace) {
      AppLogger.e(
        '[WEB_DEMO_SESSION] Session operation failed',
        error,
        stackTrace,
      );
    });
    return next;
  }

  Future<void> _seedAuthSession(WebDemoRole role) async {
    if (!sl.isRegistered<AuthLocalDatasource>()) return;
    final authLocal = sl<AuthLocalDatasource>();
    final user = WebDemoSessionStore.instance.userForRole(role);

    await authLocal.saveUser(user);
    await authLocal.saveToken('demo-access-token-${role.name}');
    await authLocal.saveRefreshToken('demo-refresh-token-${role.name}');

    if (sl.isRegistered<AuthBloc>()) {
      final authBloc = sl<AuthBloc>();
      final settled = authBloc.stream
          .firstWhere(
            (state) => state is! AuthInitial && state is! AuthChecking,
          )
          .timeout(const Duration(seconds: 5));
      authBloc.add(const CheckAuthStatusEvent());
      try {
        await settled;
      } catch (e) {
        AppLogger.w('[WEB_DEMO_SESSION] AuthBloc check timed out ($e)');
      }
    }
  }
}
