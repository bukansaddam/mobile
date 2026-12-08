import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/utils/file_security_utils.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:material_ui/material_ui.dart';

class JagaTanahAttachmentTile extends StatelessWidget {
  final String path;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const JagaTanahAttachmentTile({
    super.key,
    required this.path,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const videoOverlayBg = Color(0xFF1E293B); // media-overlay
    const videoOverlayFg = Color(0xFFFFFFFF); // media-overlay
    final isVideo = FileSecurityUtils.isVideoPath(path);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 86,
            height: 86,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderStrong),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: isVideo
                  ? Container(
                      color: videoOverlayBg,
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
                          const SizedBox(height: 4),
                          Text(
                            'Video',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: videoOverlayFg,
                            ),
                          ),
                        ],
                      ),
                    )
                  : AppLocalImage(
                      path: path,
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      cacheHeight: 300,
                      errorBuilder: (_, _, _) => Center(
                        child: AkarSvgIcon(
                          AkarIconName.brokenImage,
                          color: colors.textSecondary,
                          size: 24,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        Positioned(
          top: -8,
          right: 2,
          child: Semantics(
            button: true,
            label: 'Hapus lampiran',
            child: InkResponse(
              onTap: onRemove,
              radius: 20,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: colors.errorSolid,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: AkarSvgIcon(
                  AkarIconName.close,
                  color: colors.onErrorSolid,
                  size: 14,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
