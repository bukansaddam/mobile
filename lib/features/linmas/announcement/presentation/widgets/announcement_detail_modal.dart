import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/features/linmas/announcement/domain/entities/announcement_entity.dart';
import 'package:material_ui/material_ui.dart';

Widget _buildImageWidget(
  BuildContext context,
  String imgPath, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  double iconSize = 28,
}) {
  final colors = context.appColors;
  if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
    return AppNetworkImage(
      imageUrl: imgPath,
      width: width,
      height: height,
      fit: fit,
      errorIcon: AkarIconName.campaign,
      backgroundColor: colors.primaryLight,
    );
  }
  if (AppLocalImage.canDisplay(imgPath)) {
    return AppLocalImage(
      path: imgPath,
      width: width,
      height: height,
      cacheWidth: width != null && width > 0 && width.isFinite
          ? (width * 3).toInt()
          : null,
      cacheHeight: height != null && height > 0 && height.isFinite
          ? (height * 3).toInt()
          : null,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => Container(
        width: width,
        height: height,
        color: colors.primaryLight,
        child: Center(
          child: AkarSvgIcon(
            AkarIconName.campaign,
            color: colors.primary,
            size: iconSize,
          ),
        ),
      ),
    );
  }
  return Image.asset(
    imgPath,
    width: width,
    height: height,
    cacheWidth: width != null && width > 0 && width.isFinite
        ? (width * 3).toInt()
        : null,
    cacheHeight: height != null && height > 0 && height.isFinite
        ? (height * 3).toInt()
        : null,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => Container(
      width: width,
      height: height,
      color: colors.primaryLight,
      child: Center(
        child: AkarSvgIcon(
          AkarIconName.campaign,
          size: iconSize,
          color: colors.primary,
        ),
      ),
    ),
  );
}

class AnnouncementDetailModal extends StatefulWidget {
  final AnnouncementEntity item;

  const AnnouncementDetailModal({super.key, required this.item});

  static void show(BuildContext context, AnnouncementEntity item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AnnouncementDetailModal(item: item),
    );
  }

  @override
  State<AnnouncementDetailModal> createState() =>
      _AnnouncementDetailModalState();
}

class _AnnouncementDetailModalState extends State<AnnouncementDetailModal> {
  int _currentImageIndex = 0;
  late final PageController _imagePageController;

  @override
  void initState() {
    super.initState();
    _imagePageController = PageController();
  }

  @override
  void dispose() {
    _imagePageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    const mediaBadgeBg = Colors.black; // media-overlay
    const mediaBadgeFg = Colors.white; // media-overlay
    final item = widget.item;
    final images = item.allImages;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colors.borderStrong,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: AkarSvgIcon(
                  AkarIconName.close,
                  color: colors.textMuted,
                  size: 22,
                ),
                tooltip: 'Tutup',
              ),
            ),
          ),

          const Divider(height: 1),

          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (images.isNotEmpty) ...[
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: PageView.builder(
                              controller: _imagePageController,
                              itemCount: images.length,
                              onPageChanged: (idx) {
                                setState(() {
                                  _currentImageIndex = idx;
                                });
                              },
                              itemBuilder: (context, idx) {
                                final imgPath = images[idx];
                                return GestureDetector(
                                  onTap: () {
                                    FullscreenImageViewer.show(
                                      context,
                                      imagePathOrUrl: imgPath,
                                      images: images,
                                      initialIndex: idx,
                                    );
                                  },
                                  child: _buildImageWidget(
                                    context,
                                    imgPath,
                                    fit: BoxFit.cover,
                                    iconSize: 48,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        if (images.length > 1)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: mediaBadgeBg.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_currentImageIndex + 1}/${images.length}',
                                style: const TextStyle(
                                  color: mediaBadgeFg,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: GestureDetector(
                            onTap: () {
                              FullscreenImageViewer.show(
                                context,
                                imagePathOrUrl: images[_currentImageIndex],
                                images: images,
                                initialIndex: _currentImageIndex,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: mediaBadgeBg.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: const AkarSvgIcon(
                                AkarIconName.fullscreen,
                                color: mediaBadgeFg,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (images.length > 1) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(images.length, (idx) {
                          final isActive = idx == _currentImageIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            width: isActive ? 16 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? colors.primary
                                  : colors.borderStrong,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ],

                    const SizedBox(height: 16),
                  ],

                  Text(
                    item.title,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      AkarSvgIcon(
                        AkarIconName.clock,
                        size: 15,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.date,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.author.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        AkarSvgIcon(
                          AkarIconName.person,
                          size: 15,
                          color: colors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item.author,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  Text(
                    item.content ?? item.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AnnouncementListModal extends StatelessWidget {
  final List<AnnouncementEntity>? announcements;

  const AnnouncementListModal({super.key, this.announcements});

  static void show(
    BuildContext context, {
    List<AnnouncementEntity>? announcements,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AnnouncementListModal(announcements: announcements),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final list = announcements ?? const [];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colors.borderStrong,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: AkarSvgIcon(
                  AkarIconName.campaign,
                  style: AkarIconStyle.bold,
                  color: colors.primary,
                  cutoutColor: colors.primaryLight,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Daftar Pengumuman',
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${list.length}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: AkarSvgIcon(
                  AkarIconName.close,
                  color: colors.textMuted,
                  size: 22,
                ),
                tooltip: 'Tutup',
              ),
            ],
          ),
          const Divider(height: 20),

          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: list.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = list[index];

                return Container(
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () {
                        Navigator.pop(context);
                        AnnouncementDetailModal.show(context, item);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            item.hasImage
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: _buildImageWidget(
                                      context,
                                      item.allImages.first,
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    width: 70,
                                    height: 70,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.primaryLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: AkarSvgIcon(
                                      AkarIconName.campaign,
                                      color: colors.primary,
                                      size: 32,
                                    ),
                                  ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      AkarSvgIcon(
                                        AkarIconName.clock,
                                        size: 11,
                                        color: colors.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item.date,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                      color: colors.textPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.subtitle,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: colors.textSecondary,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
