import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Mijel endpoints & Jerrycan SVG icons', () {
    test('ApiConstants decodes all Mijel endpoints accurately', () {
      expect(ApiConstants.mijelMyDeposits, '/api/mijel/my-deposits');
      expect(ApiConstants.mijelLocations, '/api/mijel/locations');
      expect(ApiConstants.mijelDeposits, '/api/mijel/deposits');
      expect(ApiConstants.mijelDepositDetail(41), '/api/mijel/deposits/41');
    });

    test('AkarIconName.jerrycan and 3-style SVG assets exist and are valid', () {
      expect(AkarIconName.jerrycan.fileName, 'jerrycan');

      for (final style in AkarIconStyle.values) {
        final path = AkarSvgIcon.assetPathFor(AkarIconName.jerrycan, style);
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Missing SVG: $path');
        final content = file.readAsStringSync();
        expect(content, contains('viewBox="0 0 24 24"'));
      }
    });
  });
}
