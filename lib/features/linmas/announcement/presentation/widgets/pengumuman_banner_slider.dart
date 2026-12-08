import 'dart:async';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/features/linmas/announcement/domain/entities/announcement_entity.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_bloc.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_event.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_state.dart';
import 'package:akar/features/linmas/announcement/presentation/widgets/announcement_detail_modal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Widget _buildBannerImage(BuildContext context, String path) {
  final fallbackColor = context.appColors.primaryGradient.colors.last;
  if (path.startsWith('http://') || path.startsWith('https://')) {
    return AppNetworkImage(
      imageUrl: path,
      fit: BoxFit.cover,
      errorWidget: (context, url, error) => Container(color: fallbackColor),
    );
  }
  if (AppLocalImage.canDisplay(path)) {
    return AppLocalImage(
      path: path,
      fit: BoxFit.cover,
      cacheHeight: 510,
      errorBuilder: (context, error, stackTrace) =>
          Container(color: fallbackColor),
    );
  }
  return Image.asset(
    path,
    fit: BoxFit.cover,
    cacheHeight: 510,
    errorBuilder: (context, error, stackTrace) =>
        Container(color: fallbackColor),
  );
}

class PengumumanBannerSlider extends StatefulWidget {
  final List<AnnouncementEntity>? items;
  final Duration autoPlayDuration;
  final double height;

  const PengumumanBannerSlider({
    super.key,
    this.items,
    this.autoPlayDuration = const Duration(seconds: 5),
    this.height = 170.0,
  });

  @override
  State<PengumumanBannerSlider> createState() => _PengumumanBannerSliderState();
}

class _PengumumanBannerSliderState extends State<PengumumanBannerSlider> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    if (widget.items == null) {
      context.read<AnnouncementBloc>().add(const FetchBannerAnnouncements());
    }
  }

  void _startAutoPlay(int itemCount) {
    _timer?.cancel();
    if (itemCount <= 1) return;

    _timer = Timer.periodic(widget.autoPlayDuration, (timer) {
      if (!mounted) return;
      final nextPage = (_currentPage + 1) % itemCount;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTap(AnnouncementEntity item) {
    AnnouncementDetailModal.show(context, item);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items != null) {
      return _buildSlider(widget.items!);
    }

    return BlocConsumer<AnnouncementBloc, AnnouncementState>(
      listenWhen: (previous, current) =>
          previous.bannerAnnouncements != current.bannerAnnouncements,
      listener: (context, state) {
        _startAutoPlay(state.bannerAnnouncements.length);
      },
      builder: (context, state) {
        final colors = context.appColors;
        if (state.bannerStatus == AnnouncementStatus.loading &&
            state.bannerAnnouncements.isEmpty) {
          return Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: colors.border,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colors.primary,
                ),
              ),
            ),
          );
        }

        final bannerItems = state.bannerAnnouncements.isNotEmpty
            ? state.bannerAnnouncements
            : state.announcements.where((e) => e.isPinned).toList();

        if (bannerItems.isEmpty) return const SizedBox.shrink();

        return _buildSlider(bannerItems);
      },
    );
  }

  Widget _buildSlider(List<AnnouncementEntity> items) {
    final colors = context.appColors;
    const overlayWhite = Colors.white; // media-overlay
    const overlayWhiteMuted = Colors.white70; // media-overlay
    const overlayBlack = Colors.black; // media-overlay
    const overlayShadow = Colors.black87; // media-overlay
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            itemCount: items.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              final item = items[index];

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.0),
                child: GestureDetector(
                  onTap: () => _onItemTap(item),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          item.hasImage
                              ? _buildBannerImage(context, item.allImages.first)
                              : Container(
                                  decoration: BoxDecoration(
                                    gradient: colors.primaryGradient,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerRight,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        right: 20.0,
                                      ),
                                      child: AkarSvgIcon(
                                        AkarIconName.campaign,
                                        style: AkarIconStyle.bulk,
                                        size: 100,
                                        color: overlayWhite.withValues(
                                          alpha: 0.15,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    overlayBlack.withValues(alpha: 0.15),
                                    overlayBlack.withValues(alpha: 0.4),
                                    overlayBlack.withValues(alpha: 0.85),
                                  ],
                                  stops: const [0.0, 0.4, 1.0],
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            bottom: 12,
                            left: 14,
                            right: 14,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (item.date.isNotEmpty)
                                  Row(
                                    children: [
                                      const AkarSvgIcon(
                                        AkarIconName.clock,
                                        size: 11,
                                        color: overlayWhiteMuted,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item.date,
                                        style: const TextStyle(
                                          color: overlayWhiteMuted,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 3),
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: overlayWhite,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: overlayShadow,
                                        blurRadius: 6,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                                if (item.subtitle.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    item.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: overlayWhite.withValues(
                                        alpha: 0.9,
                                      ),
                                      fontSize: 11.5,
                                      shadows: const [
                                        Shadow(
                                          color: overlayShadow,
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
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

        if (items.length > 1)
          Column(
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(items.length, (idx) {
                  final isActive = idx == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive ? colors.primary : colors.borderStrong,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          )
        else
          const SizedBox(height: 8),
      ],
    );
  }
}
