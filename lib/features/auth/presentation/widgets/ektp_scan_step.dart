import 'dart:io';
import 'dart:math' as math;

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/entrance_transition.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu pratinjau e-KTP dengan rasio standar `1.586` yang aman ditaruh di
/// dalam `SingleChildScrollView`. Mendukung foto lokal, URL tersimpan, dan
/// animasi pemindaian OCR.
class EktpPreviewCard extends StatefulWidget {
  final File? photo;
  final String? existingPhotoUrl;
  final VoidCallback? onClearPhoto;
  final bool isScanning;

  const EktpPreviewCard({
    super.key,
    this.photo,
    this.existingPhotoUrl,
    this.onClearPhoto,
    this.isScanning = false,
  });

  @override
  State<EktpPreviewCard> createState() => _EktpPreviewCardState();
}

class _EktpPreviewCardState extends State<EktpPreviewCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _laserController;

  bool get _hasExistingUrl =>
      widget.existingPhotoUrl != null &&
      widget.existingPhotoUrl!.trim().isNotEmpty;

  bool get _hasPreviewImage => widget.photo != null || _hasExistingUrl;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLaserAnimation();
  }

  @override
  void didUpdateWidget(covariant EktpPreviewCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning != oldWidget.isScanning ||
        widget.photo?.path != oldWidget.photo?.path ||
        widget.existingPhotoUrl != oldWidget.existingPhotoUrl) {
      _syncLaserAnimation();
    }
  }

  void _syncLaserAnimation() {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.isScanning && _hasPreviewImage && !disableAnimations) {
      if (!_laserController.isAnimating) {
        _laserController.repeat(reverse: true);
      }
    } else if (_laserController.isAnimating || _laserController.value != 0) {
      _laserController.stop();
      _laserController.value = 0;
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final Widget content;
    if (widget.photo != null) {
      content = _EktpPhotoOverlay(
        colors: colors,
        image: AppLocalImage(
          path: widget.photo!.path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: colors.surfaceElevated,
            child: Center(
              child: AkarSvgIcon(
                AkarIconName.brokenImage,
                size: 28,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        showSavedBadge: false,
        isScanning: widget.isScanning,
        laserController: _laserController,
        onClearPhoto: widget.onClearPhoto,
        onTapPreview: () => FullscreenImageViewer.show(
          context,
          imagePathOrUrl: widget.photo!.path,
          title: 'Foto e-KTP',
        ),
      );
    } else if (_hasExistingUrl) {
      final url = widget.existingPhotoUrl!.trim();
      content = _EktpPhotoOverlay(
        colors: colors,
        image: AppNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
        ),
        showSavedBadge: true,
        isScanning: widget.isScanning,
        laserController: _laserController,
        onClearPhoto: widget.onClearPhoto,
        onTapPreview: () => FullscreenImageViewer.show(
          context,
          imagePathOrUrl: url,
          title: 'Foto e-KTP',
        ),
      );
    } else {
      content = _MockEktpCard(colors: colors);
    }

    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
        ),
        child: content,
      ),
    );
  }
}

class _MockEktpCard extends StatelessWidget {
  final AppColorScheme colors;

  const _MockEktpCard({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.infoLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.info.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 22,
                      decoration: BoxDecoration(
                        color: colors.warningLight,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: colors.warningBorder),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'REPUBLIK INDONESIA',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: colors.info,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  'NIK: • • • • • • • • • • • • • • • •',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colors.info,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nama: • • • • • • • • •',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontSize: 9,
                    color: colors.info,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 56,
            height: 72,
            decoration: BoxDecoration(
              color: colors.borderStrong,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: AkarSvgIcon(
                AkarIconName.person,
                size: 28,
                color: colors.surfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EktpPhotoOverlay extends StatelessWidget {
  final AppColorScheme colors;
  final Widget image;
  final bool showSavedBadge;
  final bool isScanning;
  final AnimationController laserController;
  final VoidCallback? onClearPhoto;
  final VoidCallback? onTapPreview;

  const _EktpPhotoOverlay({
    required this.colors,
    required this.image,
    required this.showSavedBadge,
    required this.isScanning,
    required this.laserController,
    required this.onClearPhoto,
    this.onTapPreview,
  });

  @override
  Widget build(BuildContext context) {
    final showClearButton = !isScanning && onClearPhoto != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            onTap: isScanning ? null : onTapPreview,
            child: image,
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: colors.primary, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          if (isScanning) ...[
            Positioned.fill(
              child: ColoredBox(color: colors.scrim),
            ),
            IgnorePointer(
              child: AnimatedBuilder(
                animation: laserController,
                builder: (context, _) {
                  final disableAnimations =
                      MediaQuery.maybeOf(context)?.disableAnimations ?? false;
                  final t = disableAnimations
                      ? 0.5
                      : Curves.easeInOutCubic.transform(laserController.value);
                  return Align(
                    alignment: Alignment(0, -1 + 2 * t),
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            colors.success,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Memindai data e-KTP...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ] else ...[
            if (showSavedBadge)
              Positioned(
                top: 8,
                left: 8,
                right: showClearButton ? 56 : 8,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.successLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.primaryBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AkarSvgIcon(
                          AkarIconName.checkCircle,
                          size: 14,
                          color: colors.primaryDark,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'e-KTP Tersimpan',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (showClearButton)
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  onPressed: onClearPhoto,
                  tooltip: 'Hapus foto',
                  style: IconButton.styleFrom(
                    backgroundColor: colors.surface,
                    foregroundColor: colors.error,
                  ),
                  icon: AkarSvgIcon(
                    AkarIconName.delete,
                    size: 20,
                    color: colors.error,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Langkah 1 pendaftaran: pratinjau foto e-KTP.
///
/// Aksi ambil foto dikendalikan `RegisterScreen`; widget ini hanya menampilkan
/// pratinjau dan tombol hapus.
class EktpScanStep extends StatelessWidget {
  final Animation<double> entrance;
  final File? photo;
  final VoidCallback onClearPhoto;
  final bool isScanning;

  const EktpScanStep({
    super.key,
    required this.entrance,
    required this.photo,
    required this.onClearPhoto,
    this.isScanning = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Lebar mengikuti layar; mengecil bila tinggi terbatas.
                final width = math.min(
                  constraints.maxWidth,
                  constraints.maxHeight * 1.586,
                );
                return Center(
                  child: SizedBox(
                    width: width,
                    child: EntranceTransition(
                      animation: entrance,
                      start: 0,
                      end: 0.5,
                      child: EktpPreviewCard(
                        photo: photo,
                        onClearPhoto: onClearPhoto,
                        isScanning: isScanning,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          EntranceTransition(
            animation: entrance,
            start: 0.15,
            end: 0.65,
            child: _buildTips(colors),
          ),
          const SizedBox(height: 14),
          EntranceTransition(
            animation: entrance,
            start: 0.6,
            end: 1,
            child: Column(
              children: [
                _buildNote(
                  colors,
                  AkarIconName.info,
                  'Foto e-KTP wajib diambil untuk melanjutkan pendaftaran',
                ),
                const SizedBox(height: 6),
                _buildNote(
                  colors,
                  AkarIconName.lock,
                  'Data identitas Anda dienkripsi aman dan tidak dibagikan '
                  'ke pihak ketiga',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTips(AppColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTip(colors, 'Pencahayaan terang & tidak ada pantulan blitz'),
          _buildTip(colors, 'Seluruh 4 sudut e-KTP masuk ke dalam bingkai'),
          _buildTip(colors, 'Huruf NIK & Nama tidak tertutup jari tangan'),
          _buildTip(colors, 'Gunakan fisik e-KTP asli (bukan fotokopi)'),
        ],
      ),
    );
  }

  Widget _buildTip(AppColorScheme colors, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AkarSvgIcon(AkarIconName.check, size: 15, color: colors.success),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.caption.copyWith(
                fontSize: 12,
                color: colors.textSecondary,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNote(AppColorScheme colors, AkarIconName icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AkarSvgIcon(icon, size: 13, color: colors.textHint),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(
              fontSize: 10.5,
              color: colors.textHint,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
