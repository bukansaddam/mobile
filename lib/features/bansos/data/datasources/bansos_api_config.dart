import 'package:flutter/foundation.dart';

class BansosApiConfig {
  BansosApiConfig._();

  // shortcut: mock bansos hanya untuk pengembangan non-release (DEMO_MODE=true) sebelum /api/bansos/* live, hapus setelah integrasi backend selesai
  static const bool _envMockFlag = bool.fromEnvironment(
    'DEMO_MODE',
    defaultValue: false,
  );

  static bool get useMockData => resolveUseMock(
        isReleaseMode: kReleaseMode,
        envFlag: _envMockFlag,
      );

  static bool resolveUseMock({
    required bool isReleaseMode,
    required bool envFlag,
  }) {
    if (isReleaseMode) return false;
    return envFlag;
  }
}
