import 'package:akar/core/config/app_feature_flags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFeatureFlags', () {
    test('demoMode defaults to false when DEMO_MODE is not defined', () {
      expect(AppFeatureFlags.demoMode, isFalse);
      expect(AppFeatureFlags.isMijelDemoEnabled, isFalse);
      expect(AppFeatureFlags.isJagaIncineratorDemoEnabled, isFalse);
    });

    test('resolveModuleDemo prioritizes explicit module override over global flag', () {
      expect(
        AppFeatureFlags.resolveModuleDemo(
          globalDemoMode: false,
          hasOverride: false,
        ),
        isFalse,
      );
      expect(
        AppFeatureFlags.resolveModuleDemo(
          globalDemoMode: true,
          hasOverride: false,
        ),
        isTrue,
      );
      expect(
        AppFeatureFlags.resolveModuleDemo(
          globalDemoMode: true,
          hasOverride: true,
          overrideValue: false,
        ),
        isFalse,
      );
      expect(
        AppFeatureFlags.resolveModuleDemo(
          globalDemoMode: false,
          hasOverride: true,
          overrideValue: true,
        ),
        isTrue,
      );
    });
  });
}
