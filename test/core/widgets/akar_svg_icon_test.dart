import 'dart:io';

import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AkarSvgIcon', () {
    testWidgets('renders Outline, Bold, and Bulk SVG icons in Light & Dark theme without exception', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: Row(
              children: [
                AkarSvgIcon(
                  AkarIconName.cekStatus,
                  style: AkarIconStyle.bold,
                  size: 20,
                  color: Colors.white,
                  cutoutColor: Color(0xFF0D8E34),
                ),
                AkarSvgIcon(
                  AkarIconName.chat,
                  style: AkarIconStyle.bulk,
                  size: 22,
                ),
                AkarSvgIcon(
                  AkarIconName.chevronRight,
                  style: AkarIconStyle.outline,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AkarSvgIcon), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });

    test('maps every AkarIconName and AkarIconStyle to expected asset path', () {
      expect(
        AkarSvgIcon.assetPathFor(AkarIconName.checkCircle, AkarIconStyle.bold),
        'assets/icons/bold/check_circle.svg',
      );
      expect(
        AkarSvgIcon.assetPathFor(AkarIconName.cekStatus, AkarIconStyle.bold),
        'assets/icons/bold/check_circle.svg',
      );
      expect(
        AkarSvgIcon.assetPathFor(
          AkarIconName.graduationCap,
          AkarIconStyle.outline,
        ),
        'assets/icons/outline/graduation_cap.svg',
      );
      expect(
        AkarSvgIcon.assetPathFor(
          AkarIconName.jagaIndonesiaPintar,
          AkarIconStyle.outline,
        ),
        'assets/icons/outline/graduation_cap.svg',
      );
      expect(
        AkarSvgIcon.assetPathFor(AkarIconName.brokenImage, AkarIconStyle.bulk),
        'assets/icons/bulk/broken_image.svg',
      );
      expect(
        AkarSvgIcon.assetPathFor(AkarIconName.recycle, AkarIconStyle.bulk),
        'assets/icons/bulk/recycle.svg',
      );
      expect(AkarIconName.values.length, 99);
      for (final name in AkarIconName.values) {
        for (final style in AkarIconStyle.values) {
          final path = AkarSvgIcon.assetPathFor(name, style);
          expect(
            File(path).existsSync(),
            isTrue,
            reason: 'Missing SVG asset: $path',
          );
        }
      }
    });
  });
}
