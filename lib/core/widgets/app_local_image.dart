import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Cross-platform local/virtual image widget.
///
/// Resolves in-memory [WebDemoMediaRegistry] bytes (`webdemo://mem/...`),
/// static `demo_assets/...` or remote `http(s)://` URLs via [Image.network],
/// and native filesystem paths via [Image.file] on non-web platforms.
class AppLocalImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final int? cacheWidth;
  final int? cacheHeight;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;

  const AppLocalImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit,
    this.cacheWidth,
    this.cacheHeight,
    this.errorBuilder,
  });

  /// Checks whether [path] can be rendered safely on the current platform
  /// without calling `dart:io` filesystem APIs on Web or for virtual paths.
  static bool canDisplay(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return false;
    if (WebDemoMediaRegistry.instance.isKnownVirtualPath(trimmed)) return true;
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        WebDemoMediaRegistry.instance.isDemoAssetUrl(trimmed)) {
      return true;
    }
    if (trimmed.startsWith('webdemo://') || kIsWeb) {
      return false;
    }
    return File(trimmed).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final memoryBytes = WebDemoMediaRegistry.instance.bytesFor(path);
    if (memoryBytes != null) {
      return Image.memory(
        memoryBytes,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        errorBuilder: errorBuilder ?? _defaultErrorBuilder,
      );
    }

    final isRemoteOrDemoAsset =
        path.startsWith('http://') ||
        path.startsWith('https://') ||
        WebDemoMediaRegistry.instance.isDemoAssetUrl(path);
    if (isRemoteOrDemoAsset) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        errorBuilder: errorBuilder ?? _defaultErrorBuilder,
      );
    }

    if (kIsWeb || path.startsWith('webdemo://')) {
      final missingError = StateError('Media path tidak tersedia: $path');
      return (errorBuilder ?? _defaultErrorBuilder)(
        context,
        missingError,
        null,
      );
    }

    return Image.file(
      File(path),
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      errorBuilder: errorBuilder ?? _defaultErrorBuilder,
    );
  }

  Widget _defaultErrorBuilder(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
  ) {
    final colors = context.appColors;
    return SizedBox(
      width: width,
      height: height,
      child: ColoredBox(
        color: colors.surfaceElevated,
        child: Center(
          child: AkarSvgIcon(
            AkarIconName.brokenImage,
            style: AkarIconStyle.bulk,
            size: 24,
            color: colors.textMuted,
          ),
        ),
      ),
    );
  }
}
