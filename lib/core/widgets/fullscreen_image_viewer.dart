import 'dart:io';

import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/web_demo/media/web_demo_media_registry.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

const _mediaWhite = Colors.white; // media-overlay
const _mediaPillBg = Color(0x99000000); // media-overlay
const _mediaHintBg = Color(0x80000000); // media-overlay

class FullscreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final String? title;
  final Map<String, String>? httpHeaders;

  const FullscreenImageViewer({
    super.key,
    required this.images,
    this.initialIndex = 0,
    this.title,
    this.httpHeaders,
  });

  static Future<void> show(
    BuildContext context, {
    required String imagePathOrUrl,
    List<String>? images,
    int initialIndex = 0,
    String? title,
    Map<String, String>? httpHeaders,
  }) {
    final imageList = images ?? [imagePathOrUrl];
    final startIndex = images != null && images.contains(imagePathOrUrl)
        ? images.indexOf(imagePathOrUrl)
        : initialIndex;

    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullscreenImageViewer(
          images: imageList,
          initialIndex: startIndex,
          title: title,
          httpHeaders: httpHeaders,
        ),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  State<FullscreenImageViewer> createState() => _FullscreenImageViewerState();
}

class _FullscreenImageViewerState extends State<FullscreenImageViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.images.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildSingleImage(String imagePathOrUrl) {
    if (imagePathOrUrl.isEmpty) {
      return const Center(
        child: AkarSvgIcon(
          AkarIconName.brokenImage,
          style: AkarIconStyle.bulk,
          color: Colors.white54, // media-overlay
          size: 64,
        ),
      );
    }

    if (imagePathOrUrl.startsWith('http://') ||
        imagePathOrUrl.startsWith('https://')) {
      final resolvedUrl = AppNetworkImage.normalizeApiUrl(imagePathOrUrl);
      return CachedNetworkImage(
        imageUrl: resolvedUrl,
        httpHeaders:
            widget.httpHeaders ??
            AppNetworkImage.resolveApiAuthHeaders(resolvedUrl),
        fit: BoxFit.contain,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator(color: _mediaWhite)),
        errorWidget: (context, url, error) => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AkarSvgIcon(
                AkarIconName.brokenImage,
                style: AkarIconStyle.bulk,
                color: Colors.white54, // media-overlay
                size: 64,
              ),
              SizedBox(height: 12),
              Text(
                'Gagal memuat gambar',
                style: TextStyle(
                  color: Colors.white70, // media-overlay
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    } else if (imagePathOrUrl.startsWith('assets/')) {
      return Image.asset(
        imagePathOrUrl,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => const Center(
          child: AkarSvgIcon(
            AkarIconName.brokenImage,
            style: AkarIconStyle.bulk,
            color: Colors.white54, // media-overlay
            size: 64,
          ),
        ),
      );
    } else {
      final isVirtualOrWeb =
          kIsWeb ||
          WebDemoMediaRegistry.instance.isKnownVirtualPath(imagePathOrUrl) ||
          WebDemoMediaRegistry.instance.isDemoAssetUrl(imagePathOrUrl);
      if (isVirtualOrWeb || File(imagePathOrUrl).existsSync()) {
        return AppLocalImage(
          path: imagePathOrUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => const Center(
            child: AkarSvgIcon(
              AkarIconName.brokenImage,
              style: AkarIconStyle.bulk,
              color: Colors.white54, // media-overlay
              size: 64,
            ),
          ),
        );
      } else {
        return Image.asset(
          imagePathOrUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return CachedNetworkImage(
              imageUrl: imagePathOrUrl,
              httpHeaders: widget.httpHeaders,
              fit: BoxFit.contain,
              placeholder: (context, url) => const Center(
                child: CircularProgressIndicator(color: _mediaWhite),
              ),
              errorWidget: (context, url, error) => const Center(
                child: AkarSvgIcon(
                  AkarIconName.brokenImage,
                  style: AkarIconStyle.bulk,
                  color: Colors.white54, // media-overlay
                  size: 64,
                ),
              ),
            );
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.images.length;

    return Scaffold(
      backgroundColor: Colors.black, // media-overlay
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: PageView.builder(
                controller: _pageController,
                itemCount: total,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Center(
                      child: _buildSingleImage(widget.images[index]),
                    ),
                  );
                },
              ),
            ),

            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: _mediaPillBg,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const AkarSvgIcon(
                        AkarIconName.close,
                        style: AkarIconStyle.outline,
                        color: Colors.white, // media-overlay
                        size: 24,
                      ),
                      tooltip: 'Tutup',
                    ),
                  ),
                  if (widget.title != null && widget.title!.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _mediaPillBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        total > 1
                            ? '${widget.title} (${_currentIndex + 1}/$total)'
                            : widget.title!,
                        style: const TextStyle(
                          color: Colors.white, // media-overlay
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (total > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _mediaPillBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_currentIndex + 1} / $total',
                        style: const TextStyle(
                          color: Colors.white, // media-overlay
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(width: 44),
                ],
              ),
            ),

            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  if (total > 1) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(total, (idx) {
                        final isActive = idx == _currentIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors
                                      .white // media-overlay
                                : Colors.white38, // media-overlay
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _mediaHintBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      total > 1
                          ? 'Geser ◄ ► untuk melihat foto • Cubit untuk zoom'
                          : 'Cubit / Zoom untuk memperbesar foto',
                      style: const TextStyle(
                        color: Colors.white70, // media-overlay
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
