import 'dart:typed_data';

import 'package:akar/core/theme/app_theme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // 1x1 transparent PNG
  final Uint8List validPngBytes = Uint8List.fromList(<int>[
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
    0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
    0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
    0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
    0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
    0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
    0x42, 0x60, 0x82,
  ]);

  tearDown(() {
    WebDemoMediaRegistry.instance.clear();
  });

  group('AppNetworkImage', () {
    testWidgets('delegates demo_assets/ path to AppLocalImage', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AppNetworkImage(
              imageUrl: 'demo_assets/photos/demo_kegiatan.webp',
              width: 80,
              height: 80,
            ),
          ),
        ),
      );

      expect(find.byType(AppLocalImage), findsOneWidget);
    });

    testWidgets('delegates registered webdemo://mem/ path to AppLocalImage', (
      tester,
    ) async {
      final virtualPath = WebDemoMediaRegistry.instance.registerBytes(
        bytes: validPngBytes,
        filename: 'avatar.png',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: AppNetworkImage(
              imageUrl: virtualPath,
              width: 64,
              height: 64,
            ),
          ),
        ),
      );

      expect(find.byType(AppLocalImage), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets('renders error placeholder for empty or invalid non-HTTP URL', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const Scaffold(
            body: AppNetworkImage(
              imageUrl: 'not-a-valid-path',
              width: 64,
              height: 64,
            ),
          ),
        ),
      );

      expect(find.byType(AppLocalImage), findsNothing);
      expect(find.byType(AkarSvgIcon), findsOneWidget);
    });
  });
}
