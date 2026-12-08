import 'dart:typed_data';

/// Categories of built-in static media samples served from `web/demo_assets/`.
enum WebDemoMediaKind {
  general,
  ektp,
  bansos,
  complaint,
  land,
  video,
}

/// In-memory virtual media registry and static `demo_assets/` path resolver
/// for the web demo embed runtime.
///
/// Picked or captured files in browser demo mode are stored in memory under
/// `webdemo://mem/<id>/<filename>` virtual paths so they never touch disk and
/// can be wiped cleanly on demo session reset.
class WebDemoMediaRegistry {
  WebDemoMediaRegistry._();

  static final WebDemoMediaRegistry instance = WebDemoMediaRegistry._();

  static const String _virtualPrefix = 'webdemo://mem/';
  static const String _demoAssetsPrefix = 'demo_assets/';

  final Map<String, Uint8List> _memoryEntries = <String, Uint8List>{};
  int _nextId = 1;

  /// Registers [bytes] in memory and returns a deterministic virtual path
  /// `webdemo://mem/<id>/<filename>`.
  String registerBytes({
    required Uint8List bytes,
    required String filename,
  }) {
    final sanitizedName = filename.trim().isEmpty
        ? 'upload.bin'
        : filename.trim().replaceAll(RegExp(r'^/+'), '');
    final id = _nextId++;
    final virtualPath = '$_virtualPrefix$id/$sanitizedName';
    _memoryEntries[virtualPath] = bytes;
    return virtualPath;
  }

  /// Returns the relative static asset URL under `web/demo_assets/` for [kind].
  String samplePathFor(WebDemoMediaKind kind) {
    return switch (kind) {
      WebDemoMediaKind.general => 'demo_assets/photos/demo_kegiatan.webp',
      WebDemoMediaKind.ektp => 'demo_assets/photos/demo_ektp_sample.webp',
      WebDemoMediaKind.bansos => 'demo_assets/photos/demo_bansos.webp',
      WebDemoMediaKind.complaint => 'demo_assets/photos/demo_aduan.webp',
      WebDemoMediaKind.land => 'demo_assets/photos/demo_lahan.webp',
      WebDemoMediaKind.video => 'demo_assets/videos/demo_report_sample.mp4',
    };
  }

  /// Resolves the raw bytes for a registered virtual [path], or `null` if absent.
  Uint8List? bytesFor(String path) => _memoryEntries[path];

  /// Whether [path] is a currently registered in-memory virtual media path.
  bool isKnownVirtualPath(String path) => _memoryEntries.containsKey(path);

  /// Returns the byte length of a registered virtual [path], or `null` if absent.
  int? sizeFor(String path) => _memoryEntries[path]?.length;

  /// Whether [path] points to a static demo asset served from `demo_assets/`.
  bool isDemoAssetUrl(String path) {
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    return normalized.startsWith(_demoAssetsPrefix);
  }

  /// Clears all in-memory registered media entries and resets the ID counter.
  void clear() {
    _memoryEntries.clear();
    _nextId = 1;
  }
}
