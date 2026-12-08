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

  static const bool _hasJagaIncineratorDemoOverride = bool.hasEnvironment(
    'JAGA_INCINERATOR_DEMO_MODE',
  );
  static const bool _jagaIncineratorDemoOverride = bool.fromEnvironment(
    'JAGA_INCINERATOR_DEMO_MODE',
  );

  static bool get isJagaIncineratorDemoEnabled => resolveModuleDemo(
    hasOverride: _hasJagaIncineratorDemoOverride,
    overrideValue: _jagaIncineratorDemoOverride,
  );

  static const bool _hasJagaBudidayaIkanDemoOverride = bool.hasEnvironment(
    'JAGA_BUDIDAYA_IKAN_DEMO_MODE',
  );
  static const bool _jagaBudidayaIkanDemoOverride = bool.fromEnvironment(
    'JAGA_BUDIDAYA_IKAN_DEMO_MODE',
  );

  static bool get isJagaBudidayaIkanDemoEnabled => resolveModuleDemo(
    hasOverride: _hasJagaBudidayaIkanDemoOverride,
    overrideValue: _jagaBudidayaIkanDemoOverride,
  );

  static bool resolveModuleDemo({
    bool globalDemoMode = demoMode,
    bool hasOverride = false,
    bool overrideValue = false,
  }) {
    return hasOverride ? overrideValue : globalDemoMode;
  }
}
