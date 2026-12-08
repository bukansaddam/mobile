import 'dart:io';

import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:flutter/foundation.dart';

class FileSecurityException implements Exception {
  final String message;
  const FileSecurityException(this.message);

  @override
  String toString() => message;
}

class FileSecurityUtils {
  FileSecurityUtils._();

  /// Batas ukuran maksimal berkas default: 10 MB
  static const int defaultMaxSizeBytes = 10 * 1024 * 1024;

  /// Batas backend untuk unggahan video.
  static const int defaultMaxVideoSizeBytes = 100 * 1024 * 1024;

  /// Daftar ekstensi gambar yang diizinkan untuk diunggah
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'webp',
    'heic',
  ];

  static const List<String> allowedVideoExtensions = ['mp4', 'mov', 'webm'];

  static bool isVideoPath(String path) =>
      allowedVideoExtensions.contains(_extensionOf(path));

  /// Memvalidasi keamanan berkas sebelum diproses atau diunggah:
  /// 1. Berkas harus ada secara fisik di storage.
  /// 2. Ukuran berkas tidak boleh melebihi [maxSizeBytes].
  /// 3. Ekstensi berkas harus termasuk dalam format gambar yang diizinkan.
  static void validateImageFile(
    File file, {
    int maxSizeBytes = defaultMaxSizeBytes,
  }) {
    if (_isVirtualOrWebPath(file.path)) {
      validateVirtualPath(
        file.path,
        maxSizeBytes: maxSizeBytes,
        isVideo: false,
      );
      return;
    }
    _validateFile(file, maxSizeBytes);
    final extension = _extensionOf(file.path);
    if (!allowedImageExtensions.contains(extension)) {
      throw FileSecurityException(
        'Format berkas .$extension tidak didukung. Harap pilih gambar format JPG, PNG, atau WEBP.',
      );
    }
  }

  static void validateVideoFile(
    File file, {
    int maxSizeBytes = defaultMaxVideoSizeBytes,
  }) {
    if (_isVirtualOrWebPath(file.path)) {
      validateVirtualPath(
        file.path,
        maxSizeBytes: maxSizeBytes,
        isVideo: true,
      );
      return;
    }
    _validateFile(file, maxSizeBytes);
    final extension = _extensionOf(file.path);
    if (!allowedVideoExtensions.contains(extension)) {
      throw FileSecurityException(
        'Format berkas .$extension tidak didukung. Harap pilih video format MP4, MOV, atau WEBM.',
      );
    }
  }

  static bool _isVirtualOrWebPath(String path) {
    return kIsWeb ||
        WebDemoMediaRegistry.instance.isKnownVirtualPath(path) ||
        WebDemoMediaRegistry.instance.isDemoAssetUrl(path);
  }

  /// Memvalidasi berkas virtual di memori (`WebDemoMediaRegistry`) atau
  /// aset demo statis (`demo_assets/...`) tanpa mengakses `dart:io` filesystem.
  static void validateVirtualPath(
    String path, {
    int maxSizeBytes = defaultMaxSizeBytes,
    bool isVideo = false,
  }) {
    final registry = WebDemoMediaRegistry.instance;
    if (registry.isKnownVirtualPath(path)) {
      final fileSize = registry.sizeFor(path) ?? 0;
      _validateFileSize(fileSize, maxSizeBytes);
    } else if (!registry.isDemoAssetUrl(path)) {
      throw const FileSecurityException(
        'Berkas tidak ditemukan pada perangkat.',
      );
    }

    final extension = _extensionOf(path);
    final allowed = isVideo ? allowedVideoExtensions : allowedImageExtensions;
    if (!allowed.contains(extension)) {
      if (isVideo) {
        throw FileSecurityException(
          'Format berkas .$extension tidak didukung. Harap pilih video format MP4, MOV, atau WEBM.',
        );
      }
      throw FileSecurityException(
        'Format berkas .$extension tidak didukung. Harap pilih gambar format JPG, PNG, atau WEBP.',
      );
    }
  }

  static void _validateFile(File file, int maxSizeBytes) {
    if (!file.existsSync()) {
      throw const FileSecurityException(
        'Berkas tidak ditemukan pada perangkat.',
      );
    }

    final fileSize = file.lengthSync();
    _validateFileSize(fileSize, maxSizeBytes);
  }

  static void _validateFileSize(int fileSize, int maxSizeBytes) {
    if (fileSize == 0) {
      throw const FileSecurityException('Berkas kosong (0 bytes).');
    }

    if (fileSize > maxSizeBytes) {
      final maxMb = (maxSizeBytes / (1024 * 1024)).toStringAsFixed(1);
      final currentMb = (fileSize / (1024 * 1024)).toStringAsFixed(1);
      throw FileSecurityException(
        'Ukuran berkas (${currentMb}MB) melebihi batas maksimal yang diizinkan (${maxMb}MB).',
      );
    }
  }

  static String _extensionOf(String path) => path.split('.').last.toLowerCase();

  /// Memeriksa apakah berkas valid tanpa melempar Exception
  static bool isValidImage(
    File file, {
    int maxSizeBytes = defaultMaxSizeBytes,
  }) {
    try {
      validateImageFile(file, maxSizeBytes: maxSizeBytes);
      return true;
    } catch (_) {
      return false;
    }
  }
}
