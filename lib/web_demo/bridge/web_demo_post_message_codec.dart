import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';
import 'package:material_ui/material_ui.dart';

/// Supported inbound `postMessage` command types for the Web Demo bridge.
enum WebDemoBridgeMessageType {
  setRole,
  setTheme,
  navigate,
  reset,
}

/// Validated inbound `postMessage` command parsed from a same-origin host.
@immutable
class WebDemoIncomingMessage {
  const WebDemoIncomingMessage({
    required this.type,
    this.role,
    this.themeMode,
    this.routeSlug,
  });

  final WebDemoBridgeMessageType type;
  final WebDemoRole? role;
  final ThemeMode? themeMode;
  final String? routeSlug;
}

/// Pure-Dart parser and origin validator for incoming `postMessage` payloads.
///
/// Rejects cross-origin events (`origin != expectedOrigin`), empty origins,
/// non-map payloads, unknown command types, and invalid/non-allowlisted values.
WebDemoIncomingMessage? parseIncomingWebDemoMessage({
  required String origin,
  required String expectedOrigin,
  required Object? data,
}) {
  if (origin.isEmpty ||
      expectedOrigin.isEmpty ||
      origin == 'null' ||
      expectedOrigin == 'null' ||
      origin != expectedOrigin) {
    return null;
  }
  if (data is! Map) {
    return null;
  }

  final rawType = data['type'];
  if (rawType is! String) {
    return null;
  }

  switch (rawType) {
    case 'akar-demo:set-role':
      final rawRole = data['role'];
      if (rawRole is! String) return null;
      final normalized = rawRole.trim().toLowerCase();
      if (normalized != 'masyarakat' && normalized != 'linmas') {
        return null;
      }
      return WebDemoIncomingMessage(
        type: WebDemoBridgeMessageType.setRole,
        role: WebDemoLaunchOptions.parseRole(normalized),
      );

    case 'akar-demo:set-theme':
      final rawTheme = data['theme'];
      if (rawTheme is! String) return null;
      final normalized = rawTheme.trim().toLowerCase();
      if (normalized != 'light' && normalized != 'dark') {
        return null;
      }
      return WebDemoIncomingMessage(
        type: WebDemoBridgeMessageType.setTheme,
        themeMode: WebDemoLaunchOptions.parseThemeMode(normalized),
      );

    case 'akar-demo:navigate':
      final rawRoute = data['route'];
      if (rawRoute is! String) return null;
      final sanitized = WebDemoLaunchOptions.sanitizeRouteSlug(rawRoute);
      if (sanitized == null) return null;
      return WebDemoIncomingMessage(
        type: WebDemoBridgeMessageType.navigate,
        routeSlug: sanitized,
      );

    case 'akar-demo:reset':
      return const WebDemoIncomingMessage(
        type: WebDemoBridgeMessageType.reset,
      );

    default:
      return null;
  }
}
