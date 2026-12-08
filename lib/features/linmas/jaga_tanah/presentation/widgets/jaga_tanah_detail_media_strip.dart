import 'dart:io';

import 'package:akar/core/constants/api_constants.dart';
import 'package:akar/core/network/dio_client.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/core/widgets/fullscreen_video_viewer.dart';
import 'package:akar/features/masyarakat/complaint/domain/entities/complaint_report_entity.dart';
import 'package:material_ui/material_ui.dart';

class JagaTanahDetailMediaStrip extends StatelessWidget {
  final List<ComplaintAttachmentEntity> attachments;
  final String? headerLabel;

  const JagaTanahDetailMediaStrip({
    super.key,
    required this.attachments,
    this.headerLabel,
  });

  static Map<String, String>? apiAuthHeaders(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConstants.baseUrl);
    if (uri == null || base == null || uri.host != base.host) return null;
    final auth = DioClient.instance.options.headers['Authorization'];
    return auth is String && auth.isNotEmpty ? {'Authorization': auth} : null;
  }

  static bool isVideoAttachment(ComplaintAttachmentEntity item) =>
      item.isVideo || FileSecurityUtils.isVideoPath(item.url);

  static bool isNetworkUrl(String url) =>
      url.startsWith('http://') || url.startsWith('https://');

  static Widget buildThumbnail(
    BuildContext context, {
    required ComplaintAttachmentEntity attachment,
    required List<ComplaintAttachmentEntity> allAttachments,
    double size = 88,
  }) {
    final colors = context.appColors;
    const videoOverlayBg = Color(0xFF1E293B); // media-overlay
    const videoOverlayFg = Color(0xFFFFFFFF); // media-overlay
    const fullscreenScrim = Color(0x8C000000); // media-overlay
    final photoUrls = allAttachments
        .where((item) => !isVideoAttachment(item))
        .map((item) => item.url)
        .toList();
    final isVideo = isVideoAttachment(attachment);
    final url = attachment.url;
    final headers = apiAuthHeaders(url);

    return GestureDetector(
      onTap: () {
        if (isVideo) {
          FullscreenVideoViewer.show(
            context,
            pathOrUrl: url,
            title: 'Video Laporan Jaga Tanah',
            httpHeaders: headers,
          );
          return;
        }
        FullscreenImageViewer.show(
          context,
          imagePathOrUrl: url,
          images: photoUrls,
          initialIndex: photoUrls.indexOf(url),
          title: 'Foto Laporan Jaga Tanah',
          httpHeaders: headers,
        );
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.borderStrong),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isVideo)
                Container(
                  color: videoOverlayBg,
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AkarSvgIcon(
                          AkarIconName.play,
                          style: AkarIconStyle.bold,
                          color: videoOverlayFg,
                          cutoutColor: videoOverlayBg,
                          size: 28,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Video',
                          maxLines: 1,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: videoOverlayFg,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (isNetworkUrl(url))
                AppNetworkImage(
                  imageUrl: url,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  httpHeaders: headers,
                  errorIcon: AkarIconName.brokenImage,
                )
              else if (File(url).existsSync())
                AppLocalImage(
                  path: url,
                  fit: BoxFit.cover,
                  cacheWidth: 264,
                  cacheHeight: 264,
                  errorBuilder: (_, _, _) => Center(
                    child: AkarSvgIcon(
                      AkarIconName.brokenImage,
                      color: colors.textSecondary,
                      size: 24,
                    ),
                  ),
                )
              else
                ColoredBox(
                  color: colors.surfaceElevated,
                  child: Center(
                    child: AkarSvgIcon(
                      AkarIconName.gallery,
                      color: colors.textSecondary,
                      size: 24,
                    ),
                  ),
                ),
              Positioned(
                right: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: fullscreenScrim,
                    shape: BoxShape.circle,
                  ),
                  child: const AkarSvgIcon(
                    AkarIconName.fullscreen,
                    color: videoOverlayFg,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                headerLabel ?? 'Lampiran Foto / Video',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${attachments.length} media',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: attachments.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) => buildThumbnail(
              context,
              attachment: attachments[index],
              allAttachments: attachments,
            ),
          ),
        ),
      ],
    );
  }
}
