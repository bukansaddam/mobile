import 'dart:io';
import 'dart:typed_data';

import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    WebDemoMediaRegistry.instance.clear();
  });

  tearDown(() {
    WebDemoMediaRegistry.instance.clear();
  });

  test('accepts registered virtual image path within size limit', () {
    final path = WebDemoMediaRegistry.instance.registerBytes(
      bytes: Uint8List.fromList([1, 2, 3, 4]),
      filename: 'photo.webp',
    );

    expect(
      () => FileSecurityUtils.validateVirtualPath(
        path,
        maxSizeBytes: 1024,
        isVideo: false,
      ),
      returnsNormally,
    );
    expect(
      () => FileSecurityUtils.validateImageFile(File(path), maxSizeBytes: 1024),
      returnsNormally,
    );
  });

  test('accepts demo_assets image and video paths with allowed extensions', () {
    expect(
      () => FileSecurityUtils.validateVirtualPath(
        'demo_assets/photos/demo_ektp_sample.webp',
        maxSizeBytes: 1024,
        isVideo: false,
      ),
      returnsNormally,
    );
    expect(
      () => FileSecurityUtils.validateVirtualPath(
        'demo_assets/videos/demo_report_sample.mp4',
        maxSizeBytes: 1024,
        isVideo: true,
      ),
      returnsNormally,
    );
  });

  test('rejects disallowed extension like .exe', () {
    final path = WebDemoMediaRegistry.instance.registerBytes(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'payload.exe',
    );

    expect(
      () => FileSecurityUtils.validateVirtualPath(
        path,
        maxSizeBytes: 1024,
        isVideo: false,
      ),
      throwsA(isA<FileSecurityException>()),
    );
  });

  test('rejects registered virtual file exceeding maxSizeBytes', () {
    final path = WebDemoMediaRegistry.instance.registerBytes(
      bytes: Uint8List(20),
      filename: 'large.jpg',
    );

    expect(
      () => FileSecurityUtils.validateVirtualPath(
        path,
        maxSizeBytes: 10,
        isVideo: false,
      ),
      throwsA(isA<FileSecurityException>()),
    );
  });

  test('rejects empty virtual file (0 bytes) and unknown virtual path', () {
    final emptyPath = WebDemoMediaRegistry.instance.registerBytes(
      bytes: Uint8List(0),
      filename: 'empty.png',
    );

    expect(
      () => FileSecurityUtils.validateVirtualPath(
        emptyPath,
        maxSizeBytes: 1024,
        isVideo: false,
      ),
      throwsA(isA<FileSecurityException>()),
    );
    expect(
      () => FileSecurityUtils.validateVirtualPath(
        'webdemo://mem/999/unknown.png',
        maxSizeBytes: 1024,
        isVideo: false,
      ),
      throwsA(isA<FileSecurityException>()),
    );
  });
}
