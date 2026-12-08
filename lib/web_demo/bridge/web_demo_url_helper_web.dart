import 'package:web/web.dart' as web;

/// Strips any `#/...` hash fragment from the browser URL before GoRouter
/// initializes so a browser refresh always starts cleanly at Splash (`/`).
void resetBrowserHashToRoot() {
  final location = web.window.location;
  if (location.hash.isEmpty) return;
  web.window.history.replaceState(
    null,
    '',
    '${location.pathname}${location.search}',
  );
}
