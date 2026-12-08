import 'package:flutter/foundation.dart';

/// Configuration flag for the compile-time isolated interactive web demo.
class WebDemoConfig {
  WebDemoConfig._();

  static const bool _envWebDemo = bool.fromEnvironment(
    'WEB_DEMO',
    defaultValue: false,
  );

  /// Returns `true` only when running on Web AND built with
  /// `--dart-define=WEB_DEMO=true`. Always evaluates to `false` on non-web.
  static bool get isEnabled =>
      resolveIsEnabled(isWeb: kIsWeb, envFlag: _envWebDemo);

  /// Pure helper for unit testing the web-demo enablement condition.
  static bool resolveIsEnabled({required bool isWeb, required bool envFlag}) {
    return isWeb && envFlag;
  }
}
