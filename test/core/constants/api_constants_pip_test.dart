import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ApiConstants Base URL & PIP Endpoints', () {
    test('resolveBaseUrl trims trailing slashes and prefers non-empty override', () {
      expect(
        ApiConstants.resolveBaseUrl(
          fallback: 'https://akaraslinmas.id',
          override: 'http://192.168.110.23:5180///',
        ),
        'http://192.168.110.23:5180',
      );
      expect(
        ApiConstants.resolveBaseUrl(
          fallback: 'https://akaraslinmas.id',
          override: '   ',
        ),
        'https://akaraslinmas.id',
      );
    });

    test('PIP endpoints decode to canonical /api/pip/* paths', () {
      expect(ApiConstants.pipMe, '/api/pip/me');
      expect(ApiConstants.pipStudent, '/api/pip/student');
      expect(ApiConstants.pipComplaints, '/api/pip/complaints');
      expect(ApiConstants.pipComplaintDetail(24), '/api/pip/complaints/24');
    });

    test('AppNetworkImage preserves http scheme for local base URL', () {
      ApiConstants.setBaseUrlOverrideForTest('http://192.168.110.23:5180');
      addTearDown(() => ApiConstants.setBaseUrlOverrideForTest(null));

      const localFileUrl =
          'http://192.168.110.23:5180/api/pip/files/108/foto_anak.webp';
      expect(AppNetworkImage.normalizeApiUrl(localFileUrl), localFileUrl);
    });
  });
}
