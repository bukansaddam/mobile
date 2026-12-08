/// Konfigurasi feature flag aplikasi berbasis `--dart-define` / `.env`.
class AppFeatureFlags {
  AppFeatureFlags._();

  /// Flag global untuk mengaktifkan mode demo di seluruh modul yang mendukung.
  static const bool demoMode = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );

  static const bool _hasMijelDemoOverride = bool.hasEnvironment(
    'MIJEL_DEMO_MODE',
  );
  static const bool _mijelDemoOverride = bool.fromEnvironment(
    'MIJEL_DEMO_MODE',
  );

  static bool get isMijelDemoEnabled => resolveModuleDemo(
    hasOverride: _hasMijelDemoOverride,
    overrideValue: _mijelDemoOverride,
  );

  static bool resolveModuleDemo({
    bool globalDemoMode = demoMode,
    bool hasOverride = false,
    bool overrideValue = false,
  }) {
    return hasOverride ? overrideValue : globalDemoMode;
  }
}
