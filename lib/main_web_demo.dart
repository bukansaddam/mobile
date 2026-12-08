import 'package:akar/app.dart';
import 'package:akar/core/di/service_locator.dart';
import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/web_demo/bridge/web_demo_url_helper.dart';
import 'package:akar/web_demo/di/web_demo_injection_container.dart';
import 'package:akar/web_demo/session/web_demo_launch_options.dart';
import 'package:akar/web_demo/session/web_demo_session_controller.dart';
import 'package:akar/web_demo/shell/web_demo_scroll_behavior.dart';
import 'package:akar/web_demo/shell/web_demo_shell.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  final options = WebDemoLaunchOptions.fromUri(Uri.base);
  if (!options.shouldStartAuthenticated) {
    resetBrowserHashToRoot();
  }

  await initWebDemoDependencies(
    initialRole: options.role,
    startAuthenticated: options.shouldStartAuthenticated,
  );

  if (sl.isRegistered<ThemeBloc>()) {
    sl<ThemeBloc>().add(ChangeThemeModeEvent(options.themeMode));
  }

  final controller = WebDemoSessionController(
    initialRole: options.role,
    initialThemeMode: options.themeMode,
    initialRouteSlug: options.initialRoute,
  );

  runApp(
    WebDemoShell(
      controller: controller,
      options: options,
      child: const MyApp(
        scrollBehavior: WebDemoScrollBehavior(),
        safeAreaPaddingResolver: WebDemoViewportMetrics.maybePaddingOf,
      ),
    ),
  );
}
