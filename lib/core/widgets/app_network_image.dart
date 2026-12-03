import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/utils/app_logger.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable and optimized network image component with persistent caching,
/// memory downsampling, and graceful loading/error states.
class AppNetworkImage extends StatelessWidget {
  static bool _isTrustedApiHost(Uri uri, Uri base) {
    final host = uri.host.toLowerCase();
    final baseHost = base.host.toLowerCase();
    if (host.isEmpty || baseHost.isEmpty) return false;
    return host == baseHost ||
        host == 'www.$baseHost' ||
        host == 'api.$baseHost';
  }

  /// Menyamakan skema `http://` -> `https://` untuk host API yang sama
  /// agar tidak diblokir cleartext Android atau kehilangan header `Authorization`
  /// saat server melakukan redirect 301/302 ke HTTPS.
  static String normalizeApiUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    final uri = Uri.tryParse(trimmed);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri != null &&
        base != null &&
        base.scheme == 'https' &&
        uri.scheme == 'http' &&
        _isTrustedApiHost(uri, base)) {
      return uri.replace(scheme: 'https').toString();
    }
    return trimmed;
  }

  /// Mengembalikan header `Authorization` dari [DioClient] secara otomatis
  /// untuk URL pada host API yang sama (mis. file privat `/api/files/...`),
  /// dan `null` untuk host eksternal agar token tidak bocor ke pihak ketiga.
  static Map<String, String>? resolveApiAuthHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || !_isTrustedApiHost(uri, base)) {
      return null;
    }
    final auth = DioClient.instance.options.headers['Authorization'];
    if (auth is String && auth.isNotEmpty) {
      return {'Authorization': auth, 'Accept': '*/*'};
    }
    return null;
  }
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final int? memCacheWidth;
  final int? memCacheHeight;
  final Map<String, String>? httpHeaders;
  final Widget Function(BuildContext, String)? placeholder;
  final Widget Function(BuildContext, String, dynamic)? errorWidget;
  final IconData errorIcon;
  final Color? backgroundColor;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.memCacheWidth,
    this.memCacheHeight,
    this.httpHeaders,
    this.placeholder,
    this.errorWidget,
    this.errorIcon = Icons.broken_image_outlined,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = normalizeApiUrl(imageUrl);
    if (resolvedUrl.isEmpty ||
        (!resolvedUrl.startsWith('http://') &&
            !resolvedUrl.startsWith('https://'))) {
      return _buildErrorPlaceholder(context, 'invalid_url');
    }

    // Auto-calculate memory cache resolution to prevent decoding huge images into RAM (3x pixel ratio)
    final int? calculatedMemWidth =
        memCacheWidth ??
        (width != null && width! > 0 && width!.isFinite
            ? (width! * 3).toInt().clamp(32, 1200)
            : null);
    final int? calculatedMemHeight =
        memCacheHeight ??
        (height != null && height! > 0 && height!.isFinite
            ? (height! * 3).toInt().clamp(32, 1200)
            : null);

    final effectiveHeaders = httpHeaders ?? resolveApiAuthHeaders(resolvedUrl);

    Widget image = CachedNetworkImage(
      imageUrl: resolvedUrl,
      width: width,
      height: height,
      fit: fit,
      httpHeaders: effectiveHeaders,
      memCacheWidth: calculatedMemWidth,
      memCacheHeight: calculatedMemHeight,
      placeholder:
          placeholder ?? (context, url) => _buildLoadingShimmer(context),
      errorWidget:
          errorWidget ??
          (context, url, error) {
            if (!AppLogger.isProduction) {
              final rawParsed = Uri.tryParse(imageUrl.trim());
              final resolvedParsed = Uri.tryParse(url);
              final safeRaw = rawParsed != null
                  ? '${rawParsed.scheme}://${rawParsed.host}${rawParsed.path}'
                  : 'invalid';
              final safeResolved = resolvedParsed != null
                  ? '${resolvedParsed.scheme}://${resolvedParsed.host}${resolvedParsed.path}'
                  : 'unknown';
              final hasAuth =
                  effectiveHeaders?.containsKey('Authorization') ?? false;
              AppLogger.w(
                '╔════ IMAGE LOAD ERROR ═══════════════════\n'
                '║ Raw URL      : $safeRaw\n'
                '║ Resolved URL : $safeResolved\n'
                '║ Auth Header  : ${hasAuth ? 'attached' : 'none'}\n'
                '║ Error Type   : ${error.runtimeType}\n'
                '║ Detail       : $error\n'
                '╚═════════════════════════════════════════',
              );
            }
            return _buildErrorPlaceholder(context, error);
          },
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Widget _buildLoadingShimmer(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceElevated,
        borderRadius: borderRadius,
      ),
      child: Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(colors.textHint),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorPlaceholder(BuildContext context, dynamic error) {
    final colors = context.appColors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor ?? colors.surfaceVariant,
        borderRadius: borderRadius,
      ),
      child: Center(
        child: Icon(
          errorIcon,
          size: (width != null && height != null)
              ? (width! < height! ? width! * 0.45 : height! * 0.45).clamp(
                  16.0,
                  36.0,
                )
              : 24,
          color: colors.textHint,
        ),
      ),
    );
  }
}
