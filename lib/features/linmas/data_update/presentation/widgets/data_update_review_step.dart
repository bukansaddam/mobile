import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/core/widgets/app_local_image.dart';
import 'package:akar/core/widgets/app_network_image.dart';
import 'package:akar/core/widgets/fullscreen_image_viewer.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 6 wizard: ringkasan data langkah 1-5 dengan tombol Ubah dan kotak pernyataan.
class DataUpdateReviewStep extends StatelessWidget {
  static const String defaultDeclarationText =
      'Saya menyatakan bahwa seluruh data dan dokumen yang saya unggah '
      'adalah benar, sah, dan dapat dipertanggungjawabkan sesuai ketentuan Aslinmas.';

  final File? ktpPhoto;
  final String? existingKtpPhotoUrl;
  final File? profilePic;
  final String? existingProfilePicUrl;
  final String nik;
  final String name;
  final String birthDateDisplay;
  final String genderLabel;
  final String religionLabel;
  final String address;
  final String phoneNumber;
  final String email;
  final String provinceName;
  final String regencyName;
  final String districtName;
  final String villageName;
  final String coordinatesDisplay;
  final String positionLabel;
  final String? declarationText;
  final bool declarationAccepted;
  final String? declarationErrorText;
  final ValueChanged<bool> onDeclarationChanged;
  final ValueChanged<int> onEditStep;

  const DataUpdateReviewStep({
    super.key,
    required this.ktpPhoto,
    required this.existingKtpPhotoUrl,
    required this.profilePic,
    required this.existingProfilePicUrl,
    required this.nik,
    required this.name,
    required this.birthDateDisplay,
    required this.genderLabel,
    required this.religionLabel,
    required this.address,
    required this.phoneNumber,
    required this.email,
    required this.provinceName,
    required this.regencyName,
    required this.districtName,
    required this.villageName,
    required this.coordinatesDisplay,
    required this.positionLabel,
    required this.declarationText,
    required this.declarationAccepted,
    required this.declarationErrorText,
    required this.onDeclarationChanged,
    required this.onEditStep,
  });

  String _photoStatus(File? file, String? existingUrl) {
    if (file != null) return 'Foto baru siap diunggah';
    if (existingUrl != null && existingUrl.trim().isNotEmpty) {
      return 'Menggunakan foto tersimpan';
    }
    return 'Belum diunggah';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedDeclaration =
        (declarationText != null && declarationText!.trim().isNotEmpty)
        ? declarationText!.trim()
        : defaultDeclarationText;

    return SingleChildScrollView(
      key: const ValueKey('data_update_step_review'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ReviewSummaryCard(
            icon: AkarIconName.gallery,
            accentColor: colors.primaryDark,
            title: 'Dokumen & Foto',
            onEdit: () => onEditStep(0),
            rows: [
              ('Foto e-KTP', _photoStatus(ktpPhoto, existingKtpPhotoUrl)),
              ('Foto Profil', _photoStatus(profilePic, existingProfilePicUrl)),
            ],
            footer: _ReviewDocumentThumbnails(
              ktpPhoto: ktpPhoto,
              existingKtpPhotoUrl: existingKtpPhotoUrl,
              profilePic: profilePic,
              existingProfilePicUrl: existingProfilePicUrl,
            ),
          ),
          const SizedBox(height: 12),
          _ReviewSummaryCard(
            icon: AkarIconName.idCard,
            accentColor: colors.primaryDark,
            title: 'Identitas Pribadi',
            onEdit: () => onEditStep(1),
            rows: [
              ('NIK', nik),
              ('Nama Lengkap', name),
              ('Tanggal Lahir', birthDateDisplay),
              (
                'Jenis Kelamin',
                genderLabel.trim().isEmpty
                    ? 'Otomatis dari NIK'
                    : genderLabel.trim(),
              ),
              ('Agama', religionLabel),
              ('Alamat Lengkap', address),
            ],
          ),
          const SizedBox(height: 12),
          _ReviewSummaryCard(
            icon: AkarIconName.phone,
            accentColor: colors.info,
            title: 'Informasi Kontak',
            onEdit: () => onEditStep(2),
            rows: [
              ('No. Telepon / WhatsApp', phoneNumber),
              ('Email Aktif', email),
            ],
          ),
          const SizedBox(height: 12),
          _ReviewSummaryCard(
            icon: AkarIconName.home,
            accentColor: colors.primaryDark,
            title: 'Wilayah & Lokasi GPS',
            onEdit: () => onEditStep(3),
            rows: [
              ('Provinsi', provinceName),
              ('Kabupaten/Kota', regencyName),
              ('Kecamatan', districtName),
              ('Desa/Kelurahan', villageName),
              ('Koordinat GPS', coordinatesDisplay),
            ],
          ),
          const SizedBox(height: 12),
          _ReviewSummaryCard(
            icon: AkarIconName.shield,
            accentColor: colors.primaryDark,
            title: 'Informasi Keanggotaan',
            onEdit: () => onEditStep(4),
            rows: [('Kategori Anggota', positionLabel)],
          ),
          const SizedBox(height: 16),
          _DeclarationCard(
            declarationText: resolvedDeclaration,
            accepted: declarationAccepted,
            errorText: declarationErrorText,
            onChanged: onDeclarationChanged,
          ),
        ],
      ),
    );
  }
}

class _ReviewSummaryCard extends StatelessWidget {
  final AkarIconName icon;
  final Color accentColor;
  final String title;
  final VoidCallback onEdit;
  final List<(String, String)> rows;
  final Widget? footer;

  const _ReviewSummaryCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.onEdit,
    required this.rows,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 12, 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AkarSvgIcon(icon, size: 16, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: colors.primaryDark,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  'Ubah',
                  style: AppTextStyles.button.copyWith(
                    fontSize: 12.5,
                    color: colors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 8, color: colors.divider),
          for (final row in rows) ...[
            const SizedBox(height: 8),
            Text(
              row.$1,
              style: AppTextStyles.caption.copyWith(color: colors.textMuted),
            ),
            const SizedBox(height: 2),
            Text(
              row.$2.trim().isEmpty ? '-' : row.$2.trim(),
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ],
          if (footer != null) ...[const SizedBox(height: 12), footer!],
        ],
      ),
    );
  }
}

class _ReviewDocumentThumbnails extends StatelessWidget {
  final File? ktpPhoto;
  final String? existingKtpPhotoUrl;
  final File? profilePic;
  final String? existingProfilePicUrl;

  const _ReviewDocumentThumbnails({
    required this.ktpPhoto,
    required this.existingKtpPhotoUrl,
    required this.profilePic,
    required this.existingProfilePicUrl,
  });

  @override
  Widget build(BuildContext context) {
    final hasKtp =
        ktpPhoto != null ||
        (existingKtpPhotoUrl != null && existingKtpPhotoUrl!.trim().isNotEmpty);
    final hasProfile =
        profilePic != null ||
        (existingProfilePicUrl != null &&
            existingProfilePicUrl!.trim().isNotEmpty);

    if (!hasKtp && !hasProfile) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (hasKtp)
          _ThumbnailBox(
            label: 'e-KTP',
            width: 88,
            height: 56,
            file: ktpPhoto,
            url: existingKtpPhotoUrl,
          ),
        if (hasProfile)
          _ThumbnailBox(
            label: 'Profil',
            width: 56,
            height: 56,
            file: profilePic,
            url: existingProfilePicUrl,
          ),
      ],
    );
  }
}

class _ThumbnailBox extends StatelessWidget {
  final String label;
  final double width;
  final double height;
  final File? file;
  final String? url;

  const _ThumbnailBox({
    required this.label,
    required this.width,
    required this.height,
    required this.file,
    required this.url,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final previewPathOrUrl = file?.path ?? url?.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: previewPathOrUrl != null && previewPathOrUrl.isNotEmpty
              ? () => FullscreenImageViewer.show(
                  context,
                  imagePathOrUrl: previewPathOrUrl,
                  title: 'Foto $label',
                )
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: width,
              height: height,
              child: file != null
                  ? AppLocalImage(
                      path: file!.path,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => ColoredBox(
                        color: colors.surfaceElevated,
                        child: Center(
                          child: AkarSvgIcon(
                            AkarIconName.brokenImage,
                            color: colors.textSecondary,
                            size: 22,
                          ),
                        ),
                      ),
                    )
                  : AppNetworkImage(
                      imageUrl: url!.trim(),
                      width: width,
                      height: height,
                      fit: BoxFit.cover,
                    ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }
}

class _DeclarationCard extends StatelessWidget {
  final String declarationText;
  final bool accepted;
  final String? errorText;
  final ValueChanged<bool> onChanged;

  const _DeclarationCard({
    required this.declarationText,
    required this.accepted,
    required this.errorText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasError = errorText != null && errorText!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: accepted
                ? colors.primaryLight.withValues(alpha: colors.isDark ? 0.8 : 0.6)
                : colors.surfaceVariant,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasError
                  ? colors.error
                  : (accepted ? colors.primary : colors.border),
              width: accepted || hasError ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AkarSvgIcon(
                    AkarIconName.gavel,
                    size: 16,
                    color: colors.primaryDark,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Pernyataan & Konfirmasi',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: colors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                declarationText,
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              MergeSemantics(
                child: Semantics(
                  checked: accepted,
                  label: 'Setujui pernyataan dan konfirmasi data',
                  child: InkWell(
                    onTap: () => onChanged(!accepted),
                    borderRadius: BorderRadius.circular(10),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Checkbox(
                            value: accepted,
                            activeColor: colors.primary,
                            checkColor: colors.onPrimary,
                            onChanged: (val) => onChanged(val ?? false),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                'Saya menyetujui pernyataan di atas dan memastikan '
                                'seluruh data sudah benar.',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AkarSvgIcon(
                  AkarIconName.error,
                  size: 16,
                  color: colors.error,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    errorText!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
