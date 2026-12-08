import 'dart:io';
import 'dart:ui' as ui;

import 'package:akar/core/config/web_demo_config.dart';
import 'package:akar/core/constants/app_constants.dart';
import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_colors.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/app_toast.dart';
import 'package:akar/features/auth/domain/entities/auth_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

void showKtaCardDialog(BuildContext context, UserEntity user) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => KtaCardModal(user: user),
  );
}

class KtaCardModal extends StatefulWidget {
  final UserEntity user;

  const KtaCardModal({super.key, required this.user});

  @override
  State<KtaCardModal> createState() => _KtaCardModalState();
}

class _KtaCardModalState extends State<KtaCardModal> {
  final GlobalKey _globalKey = GlobalKey();
  bool _isDownloading = false;

  Future<void> _downloadKta() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 100));

      final boundary =
          _globalKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Render boundary tidak ditemukan.');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Gagal membuat data gambar.');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      if (WebDemoConfig.isEnabled || kIsWeb) {
        if (!mounted) return;
        Navigator.pop(context);

        AppToast.showSuccess(
          context,
          message: 'KTA Digital berhasil disiapkan (Mode Demo Web).',
          duration: const Duration(seconds: 3),
        );
        return;
      }

      final Directory directory = await getApplicationDocumentsDirectory();
      final String sanitizeName = (widget.user.name ?? 'Pengguna')
          .replaceAll(RegExp(r'[^\w\s]'), '')
          .replaceAll(' ', '_');
      final String filePath = '${directory.path}/KTA_$sanitizeName.png';

      final File imgFile = File(filePath);
      await imgFile.writeAsBytes(pngBytes);

      if (!mounted) return;
      Navigator.pop(context);

      AppToast.showSuccess(
        context,
        message: 'KTA Digital berhasil diunduh!\nTersimpan: $filePath',
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      if (!mounted) return;
      AppToast.showError(
        context,
        message: 'Gagal mengunduh KTA: ${e.toString()}',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final String name = (user.name != null && user.name!.trim().isNotEmpty)
        ? user.name!.trim()
        : 'Pengguna ${AppConstants.appName}';
    final String nik = (user.nik != null && user.nik!.trim().isNotEmpty)
        ? user.nik!.trim()
        : '3273000000000000';
    final String phone =
        (user.phoneNumber != null && user.phoneNumber!.trim().isNotEmpty)
        ? user.phoneNumber!.trim()
        : '-';
    final String roleTitle = user.isOfficer
        ? 'SATUAN ASLINMAS'
        : 'WARGA TERDAFTAR';
    final String memberId =
        '${AppConstants.appName}-${(user.id.toString()).padLeft(6, '0')}';

    final colors = context.appColors;
    final initialLetter = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    const ktaBadgeBg = Color(0x33FFFFFF); // media-overlay
    const ktaBadgeBorder = Color(0x66FFFFFF); // media-overlay
    const ktaVerifiedFg = Color(0xFF86EFAC); // media-overlay
    const ktaFooterBg = Color(0x40000000); // media-overlay

    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: colors.borderStrong,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              AkarSvgIcon(
                AkarIconName.idCard,
                style: AkarIconStyle.bold,
                color: colors.primary,
                cutoutColor: colors.background,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kartu Tanda Anggota (KTA)',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: AkarSvgIcon(
                  AkarIconName.close,
                  size: 20,
                  color: colors.textMuted,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 14),

          RepaintBoundary(
            key: _globalKey,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: colors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25), // media-overlay
                  width: 1.5,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: ktaBadgeBg,
                            shape: BoxShape.circle,
                          ),
                          child: const AkarSvgIcon(
                            AkarIconName.shield,
                            style: AkarIconStyle.bold,
                            color: Colors.white, // media-overlay
                            cutoutColor: AppColors.primaryDark,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: TextStyle(
                                  color: Colors.white, // media-overlay
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                'KARTU TANDA ANGGOTA',
                                style: TextStyle(
                                  color: Color(0xFFFFD700), // media-overlay
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ktaBadgeBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: ktaBadgeBorder),
                          ),
                          child: Text(
                            roleTitle,
                            style: const TextStyle(
                              color: Colors.white, // media-overlay
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(
                      color: Colors.white24, // media-overlay
                      height: 1,
                      thickness: 1,
                    ),
                    const SizedBox(height: 14),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 74,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white, // media-overlay
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white, // media-overlay
                              width: 2.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26, // media-overlay
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: user.displayProfilePic != null
                                ? AppNetworkImage(
                                    imageUrl: user.displayProfilePic!,
                                    width: 74,
                                    height: 90,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) {
                                      return Container(
                                        color: colors.primaryLight,
                                        child: Center(
                                          child: Text(
                                            initialLetter,
                                            style: TextStyle(
                                              fontSize: 28,
                                              fontWeight: FontWeight.bold,
                                              color: colors.primary,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : Container(
                                    color: colors.primaryLight,
                                    child: Center(
                                      child: Text(
                                        initialLetter,
                                        style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: colors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white, // media-overlay
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              _buildKtaDetailRow('NIK', nik),
                              _buildKtaDetailRow('ID Anggota', memberId),
                              _buildKtaDetailRow('No. Telp', phone),
                              _buildKtaDetailRow(
                                'Status',
                                'TERVERIFIKASI ✓',
                                textColor: ktaVerifiedFg,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: ktaFooterBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Diterbitkan oleh Sistem ${AppConstants.appName}',
                                  style: TextStyle(
                                    color: Colors.white70, // media-overlay
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'STATUS: ANGGOTA AKTIF',
                                  style: TextStyle(
                                    color: Color(0xFFFFD700), // media-overlay
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white, // media-overlay
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AkarSvgIcon(
                                  AkarIconName.qrCode,
                                  style: AkarIconStyle.bold,
                                  size: 22,
                                  color: Color(0xFF114C30), // media-overlay
                                  cutoutColor: Colors.white, // media-overlay
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'VALID',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF114C30), // media-overlay
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isDownloading ? null : _downloadKta,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 0,
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _isDownloading
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : null,
              label: Text(
                _isDownloading ? 'MENGUNDUH KTA...' : 'UNDUH',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKtaDetailRow(
    String label,
    String value, {
    Color textColor = Colors.white, // media-overlay
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3.0),
      child: Row(
        children: [
          SizedBox(
            width: 65,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70, // media-overlay
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(
              color: Colors.white70, // media-overlay
              fontSize: 11,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: textColor,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
