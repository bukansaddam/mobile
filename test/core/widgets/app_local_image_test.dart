import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// 1x1 transparent PNG
final Uint8List _kSamplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  setUp(() {
    WebDemoMediaRegistry.instance.clear();
  });

  tearDown(() {
    WebDemoMediaRegistry.instance.clear();
  });

  testWidgets('renders Image.memory for registered WebDemoMediaRegistry path', (
    tester,
  ) async {
    final virtualPath = WebDemoMediaRegistry.instance.registerBytes(
      bytes: _kSamplePngBytes,
      filename: 'sample.png',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppLocalImage(path: virtualPath, width: 80, height: 80),
        ),
      ),
    );
    await tester.pump();

    final imageFinder = find.byType(Image);
    expect(imageFinder, findsOneWidget);
    final imageWidget = tester.widget<Image>(imageFinder);
    expect(imageWidget.image, isA<MemoryImage>());
  });

  testWidgets(
    'renders errorBuilder safely for missing path without throwing UnsupportedError',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppLocalImage(
              path: 'webdemo://mem/999/missing.png',
              width: 80,
              height: 80,
              errorBuilder: (_, _, _) => const Text('fallback_error'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('fallback_error'), findsOneWidget);
    },
  );

  group('AppLocalImage.canDisplay', () {
    test('returns true for registered virtual path, demo_assets, and http(s)', () {
      final virtualPath = WebDemoMediaRegistry.instance.registerBytes(
        bytes: _kSamplePngBytes,
        filename: 'valid.png',
      );

      expect(AppLocalImage.canDisplay(virtualPath), isTrue);
      expect(
        AppLocalImage.canDisplay('demo_assets/photos/demo_kegiatan.webp'),
        isTrue,
      );
      expect(
        AppLocalImage.canDisplay('https://example.com/photo.jpg'),
        isTrue,
      );
    });

    test('returns false for missing virtual path or missing local file', () {
      expect(
        AppLocalImage.canDisplay('webdemo://mem/999/missing.png'),
        isFalse,
      );
      expect(
        AppLocalImage.canDisplay('/nonexistent/path/to/image.png'),
        isFalse,
      );
    });

    test('returns true for existing local file on non-web', () async {
      final tempDir = await Directory.systemTemp.createTemp('app_local_img_test');
      try {
        final file = File('${tempDir.path}/sample.png')
          ..writeAsBytesSync(_kSamplePngBytes);
        expect(AppLocalImage.canDisplay(file.path), isTrue);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });
}
