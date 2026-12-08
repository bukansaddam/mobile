import 'dart:io';

import 'package:akar/core/config/web_demo_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('WebDemoConfig.isEnabled is always false on non-web VM', () {
    expect(WebDemoConfig.isEnabled, isFalse);
    expect(WebDemoConfig.resolveIsEnabled(isWeb: false, envFlag: true), isFalse);
    expect(WebDemoConfig.resolveIsEnabled(isWeb: true, envFlag: false), isFalse);
    expect(WebDemoConfig.resolveIsEnabled(isWeb: true, envFlag: true), isTrue);
  });

  test('web stubs contain zero Firebase keys, project IDs, or EndpointSecurity imports', () {
    final apiStub = File('lib/core/constants/api_constants_web_stub.dart').readAsStringSync();
    final fbStub = File('lib/firebase_options_web_stub.dart').readAsStringSync();
    expect(apiStub, isNot(contains('endpoint_security')));
    expect(apiStub, isNot(contains('EndpointSecurity')));
    expect(apiStub, isNot(contains('/api/')));
    expect(fbStub, isNot(contains('AIzaSy')));
    expect(fbStub, isNot(contains('akar-b8cda')));
  });
}
