import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:material_ui/material_ui.dart';

/// Parsed and strictly allowlisted launch configuration for the Web Demo embed.
class WebDemoLaunchOptions {
  const WebDemoLaunchOptions({
    this.embed = false,
    this.role = WebDemoRole.masyarakat,
    this.hasExplicitRole = false,
    this.themeMode = ThemeMode.light,
    this.controls = true,
    this.initialRoute,
  });

  /// Whether the app is mounted inside an embedded iframe.
  final bool embed;

  /// Initial active demo persona.
  final WebDemoRole role;

  /// Whether `role` was explicitly passed via URL query parameters.
  final bool hasExplicitRole;

  /// Initial UI theme mode.
  final ThemeMode themeMode;

  /// Whether internal demo controls (role switcher / reset bar) are shown.
  final bool controls;

  /// Allowlisted initial route slug, or `null` when omitted or invalid.
  final String? initialRoute;

  /// Whether the demo should start pre-authenticated (explicit `?role=` or
  /// `?route=` deep links) instead of clearing session and starting from
  /// Splash -> Welcome -> Login on page load / refresh.
  bool get shouldStartAuthenticated => hasExplicitRole || initialRoute != null;

  /// Canonical mapping of allowlisted route slugs to GoRouter paths.
  static const Map<String, String> routeSlugToPath = <String, String>{
    'aduan': '/masyarakat/my-complaints',
    'jaga-tanah': '/jaga-tanah',
    'presensi': '/presensi',
    'ronda': '/ronda-malam',
    'panic': '/panic',
    'bank-sampah': '/bank-sampah',
    'mijel': '/mijel',
    'bansos': '/bansos',
    'jaga-incinerator': '/jaga-incinerator',
    'jaga-budidaya-ikan': '/jaga-budidaya-ikan',
    'demografi': '/demografi',
    'pip': '/jaga-indonesia-pintar',
    'payment': '/pembayaran',
    'ai-chat': '/ai-chat',
    'voucher': '/vouchers',
    'notifikasi': '/notifications',
    'profil': '/edit-profile',
    'aktivasi': '/activation-detail',
    'analisis': '/analisis',
    'member-chat': '/member-chat',
    'survey': '/survey',
    'daftar-linmas': '/masyarakat/linmas-application',
  };

  /// Allowlisted route slugs accepted by `route` query param and `postMessage`.
  static Set<String> get allowedRouteSlugs => routeSlugToPath.keys.toSet();

  /// Resolves the GoRouter path for [initialRoute], or `null` if unset.
  String? get initialPath => resolvePathForSlug(initialRoute);

  /// Parses [uri] query parameters using strict allowlists and safe fallbacks.
  factory WebDemoLaunchOptions.fromUri(Uri uri) {
    final params = uri.queryParameters;

    final embed = _parseBool(params['embed']) ?? false;
    final controls = _parseBool(params['controls']) ?? !embed;
    final rawRole = params['role'];
    final hasExplicitRole = rawRole != null && rawRole.trim().isNotEmpty;
    final role = parseRole(rawRole);
    final themeMode = parseThemeMode(params['theme']);
    final initialRoute = sanitizeRouteSlug(params['route']);

    return WebDemoLaunchOptions(
      embed: embed,
      role: role,
      hasExplicitRole: hasExplicitRole,
      themeMode: themeMode,
      controls: controls,
      initialRoute: initialRoute,
    );
  }

  /// Parses a role string into [WebDemoRole], defaulting to [WebDemoRole.masyarakat].
  static WebDemoRole parseRole(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    return switch (normalized) {
      'linmas' => WebDemoRole.linmas,
      'masyarakat' => WebDemoRole.masyarakat,
      _ => WebDemoRole.masyarakat,
    };
  }

  /// Parses a theme string into [ThemeMode], defaulting to [ThemeMode.light].
  static ThemeMode parseThemeMode(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    return switch (normalized) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  }

  /// Returns a canonical allowlisted slug, or `null` if unknown or unsafe.
  static String? sanitizeRouteSlug(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty || !routeSlugToPath.containsKey(normalized)) {
      return null;
    }
    return normalized;
  }

  /// Resolves the GoRouter path for an allowlisted [slug], or `null` if invalid.
  static String? resolvePathForSlug(String? slug) {
    final sanitized = sanitizeRouteSlug(slug);
    if (sanitized == null) return null;
    return routeSlugToPath[sanitized];
  }

  static bool? _parseBool(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
    return null;
  }
}
