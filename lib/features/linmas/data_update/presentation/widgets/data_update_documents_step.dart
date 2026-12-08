import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:akar/features/auth/presentation/widgets/ektp_scan_step.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_field_label.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 1 wizard pengkinian data: foto e-KTP (dengan pratinjau OCR) dan foto profil.
class DataUpdateDocumentsStep extends StatelessWidget {
  final File? ktpPhoto;
  final String? existingKtpPhotoUrl;
  final bool ktpPhotoRequired;
  final bool isScanningKtp;
  final bool hasOcrResult;
  final String? ktpErrorText;
  final VoidCallback onPickKtpPhoto;
  final VoidCallback? onClearKtpPhoto;
  final File? profilePic;
  final String? existingProfilePicUrl;
  final bool profilePicRequired;
  final String? profilePicErrorText;
  final VoidCallback onPickProfilePic;
  final VoidCallback? onEditProfilePic;
  final VoidCallback? onClearProfilePic;

  const DataUpdateDocumentsStep({
    super.key,
    required this.ktpPhoto,
    required this.existingKtpPhotoUrl,
    required this.ktpPhotoRequired,
    required this.isScanningKtp,
    required this.hasOcrResult,
    required this.ktpErrorText,
    required this.onPickKtpPhoto,
    required this.onClearKtpPhoto,
    required this.profilePic,
    required this.existingProfilePicUrl,
    required this.profilePicRequired,
    required this.profilePicErrorText,
    required this.onPickProfilePic,
    this.onEditProfilePic,
    required this.onClearProfilePic,
  });

  bool get _hasExistingKtp =>
      existingKtpPhotoUrl != null && existingKtpPhotoUrl!.trim().isNotEmpty;

  bool get _hasExistingProfile =>
      existingProfilePicUrl != null && existingProfilePicUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasKtp = ktpPhoto != null || _hasExistingKtp;
    final hasProfile = profilePic != null || _hasExistingProfile;

    return SingleChildScrollView(
      key: const ValueKey('data_update_step_documents'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: JagaTanahFieldLabel(
                  label: 'Foto e-KTP',
                  isRequired: ktpPhotoRequired && !hasKtp,
                ),
              ),
              if (hasOcrResult && !isScanningKtp)
                Flexible(child: _OcrVerifiedChip(colors: colors)),
            ],
          ),
          const SizedBox(height: 8),
          EktpPreviewCard(
            photo: ktpPhoto,
            existingPhotoUrl: existingKtpPhotoUrl,
            onClearPhoto: ktpPhoto != null ? onClearKtpPhoto : null,
            isScanning: isScanningKtp,
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: OutlinedButton.icon(
              onPressed: isScanningKtp ? null : onPickKtpPhoto,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primaryDark,
                side: BorderSide(color: colors.borderStrong),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: AkarSvgIcon(
                AkarIconName.idCard,
                size: 20,
                color: colors.primaryDark,
              ),
              label: Text(
                hasKtp ? 'Ganti Foto e-KTP' : 'Ambil Foto e-KTP',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(fontSize: 13),
              ),
            ),
          ),
          if (ktpErrorText != null) ...[
            const SizedBox(height: 8),
            _InlineDocumentError(message: ktpErrorText!),
          ],
          const SizedBox(height: 22),
          JagaTanahFieldLabel(
            label: 'Foto Profil',
            isRequired: profilePicRequired && !hasProfile,
          ),
          const SizedBox(height: 8),
          _ProfilePhotoCard(
            profilePic: profilePic,
            existingProfilePicUrl: existingProfilePicUrl,
            hasError: profilePicErrorText != null,
            onPickProfilePic: onPickProfilePic,
            onEditProfilePic: profilePic != null ? onEditProfilePic : null,
            onClearProfilePic: profilePic != null ? onClearProfilePic : null,
          ),
          if (profilePicErrorText != null) ...[
            const SizedBox(height: 8),
            _InlineDocumentError(message: profilePicErrorText!),
          ],
          const SizedBox(height: 16),
          _DocumentGuidanceBanner(colors: colors),
        ],
      ),
    );
  }
}

class _OcrVerifiedChip extends StatelessWidget {
  final AppColorScheme colors;

  const _OcrVerifiedChip({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'Terpindai OCR',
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
    );
  }
}

class _ProfilePhotoCard extends StatelessWidget {
  final File? profilePic;
  final String? existingProfilePicUrl;
  final bool hasError;
  final VoidCallback onPickProfilePic;
  final VoidCallback? onEditProfilePic;
  final VoidCallback? onClearProfilePic;

  const _ProfilePhotoCard({
    required this.profilePic,
    required this.existingProfilePicUrl,
    required this.hasError,
    required this.onPickProfilePic,
    required this.onEditProfilePic,
    required this.onClearProfilePic,
  });

  bool get _hasExistingUrl =>
      existingProfilePicUrl != null &&
      existingProfilePicUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasAnyPhoto = profilePic != null || _hasExistingUrl;
    final statusTitle = profilePic != null
        ? 'Foto Profil Baru Dipilih'
        : (_hasExistingUrl
              ? 'Foto Profil Tersimpan'
              : 'Belum Ada Foto Profil');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: hasError ? colors.error : colors.border,
          width: hasError ? 1.4 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _ProfileThumbnail(
            profilePic: profilePic,
            existingProfilePicUrl: existingProfilePicUrl,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pastikan wajah terlihat jelas tanpa masker atau kacamata hitam.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: OutlinedButton.icon(
                        onPressed: onPickProfilePic,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.primaryDark,
                          side: BorderSide(color: colors.borderStrong),
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: AkarSvgIcon(
                          AkarIconName.camera,
                          size: 18,
                          color: colors.primaryDark,
                        ),
                        label: Text(
                          hasAnyPhoto
                              ? 'Ganti Foto Profil'
                              : 'Pilih Foto Profil',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.button.copyWith(fontSize: 12.5),
                        ),
                      ),
                    ),
                    if (onEditProfilePic != null)
                      IconButton(
                        onPressed: onEditProfilePic,
                        tooltip: 'Edit foto profil',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: colors.primaryLight,
                          foregroundColor: colors.primaryDark,
                        ),
                        icon: AkarSvgIcon(
                          AkarIconName.edit,
                          size: 20,
                          color: colors.primaryDark,
                        ),
                      ),
                    if (onClearProfilePic != null)
                      IconButton(
                        onPressed: onClearProfilePic,
                        tooltip: 'Hapus foto profil',
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: colors.errorLight,
                          foregroundColor: colors.error,
                        ),
                        icon: AkarSvgIcon(
                          AkarIconName.delete,
                          size: 20,
                          color: colors.error,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileThumbnail extends StatelessWidget {
  final File? profilePic;
  final String? existingProfilePicUrl;

  const _ProfileThumbnail({
    required this.profilePic,
    required this.existingProfilePicUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasUrl =
        existingProfilePicUrl != null &&
        existingProfilePicUrl!.trim().isNotEmpty;
    final previewPathOrUrl =
        profilePic?.path ?? (hasUrl ? existingProfilePicUrl!.trim() : null);

    return GestureDetector(
      onTap: previewPathOrUrl != null
          ? () => FullscreenImageViewer.show(
              context,
              imagePathOrUrl: previewPathOrUrl,
              title: 'Foto Profil',
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 76,
          height: 76,
          child: profilePic != null
              ? AppLocalImage(
                  path: profilePic!.path,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: colors.surfaceElevated,
                    child: Center(
                      child: AkarSvgIcon(
                        AkarIconName.brokenImage,
                        color: colors.textSecondary,
                        size: 24,
                      ),
                    ),
                  ),
                )
              : hasUrl
              ? AppNetworkImage(
                  imageUrl: existingProfilePicUrl!.trim(),
                  width: 76,
                  height: 76,
                  fit: BoxFit.cover,
                  errorIcon: AkarIconName.person,
                )
              : ColoredBox(
                  color: colors.surfaceElevated,
                  child: Center(
                    child: AkarSvgIcon(
                      AkarIconName.person,
                      size: 32,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _InlineDocumentError extends StatelessWidget {
  final String message;

  const _InlineDocumentError({required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AkarSvgIcon(AkarIconName.error, size: 16, color: colors.error),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentGuidanceBanner extends StatelessWidget {
  final AppColorScheme colors;

  const _DocumentGuidanceBanner({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AkarSvgIcon(
            AkarIconName.info,
            size: 18,
            color: colors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pemindaian data e-KTP berjalan di latar setelah foto diambil. '
              'Pastikan seluruh sudut e-KTP dan wajah Anda terlihat jelas.',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
