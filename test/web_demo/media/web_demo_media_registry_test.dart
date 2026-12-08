import 'dart:io';
import 'dart:typed_data';

import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => WebDemoMediaRegistry.instance.clear());

  test('registers and resolves in-memory picked bytes and clears on reset', () {
    final bytes = Uint8List.fromList([1, 2, 3, 4]);
    final vpath = WebDemoMediaRegistry.instance.registerBytes(
      bytes: bytes,
      filename: 'bukti.jpg',
    );
    expect(vpath, startsWith('webdemo://mem/'));
    expect(vpath, endsWith('/bukti.jpg'));
    expect(WebDemoMediaRegistry.instance.bytesFor(vpath), equals(bytes));
    expect(WebDemoMediaRegistry.instance.sizeFor(vpath), equals(4));
    expect(WebDemoMediaRegistry.instance.isKnownVirtualPath(vpath), isTrue);
    expect(
      WebDemoMediaRegistry.instance.isKnownVirtualPath('webdemo://mem/999/nope.jpg'),
      isFalse,
    );

    WebDemoMediaRegistry.instance.clear();
    expect(WebDemoMediaRegistry.instance.bytesFor(vpath), isNull);
    expect(WebDemoMediaRegistry.instance.sizeFor(vpath), isNull);
    expect(WebDemoMediaRegistry.instance.isKnownVirtualPath(vpath), isFalse);
  });

  test('sample paths point to relative demo_assets/ and pubspec.yaml excludes web/demo_assets', () {
    expect(
      WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.general),
      equals('demo_assets/photos/demo_kegiatan.webp'),
    );
    expect(
      WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.bansos),
      equals('demo_assets/photos/demo_bansos.webp'),
    );
    expect(
      WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.complaint),
      equals('demo_assets/photos/demo_aduan.webp'),
    );
    expect(
      WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.land),
      equals('demo_assets/photos/demo_lahan.webp'),
    );
    expect(
      WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.ektp),
      startsWith('demo_assets/photos/'),
    );
    expect(
      WebDemoMediaRegistry.instance.samplePathFor(WebDemoMediaKind.video),
      endsWith('.mp4'),
    );
    expect(
      WebDemoMediaRegistry.instance.isDemoAssetUrl('demo_assets/photos/demo_kegiatan.webp'),
      isTrue,
    );
    expect(
      WebDemoMediaRegistry.instance.isDemoAssetUrl('/demo_assets/videos/demo_report_sample.mp4'),
      isTrue,
    );
    expect(
      WebDemoMediaRegistry.instance.isDemoAssetUrl('https://example.com/photo.jpg'),
      isFalse,
    );

    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, isNot(contains('demo_assets')));
    expect(pubspec, isNot(contains('web_demo')));
  });
}
