import 'dart:convert';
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
}
