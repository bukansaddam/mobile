import 'dart:io';

import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/masyarakat/complaint/presentation/pages/location_picker_page.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

typedef JagaLocationPickerCallback =
    Future<LocationPickerResult?> Function(
      BuildContext context, {
      String? initialAddress,
      LatLng? initialPosition,
    });

typedef JagaPhotoPickerCallback =
    Future<String?> Function(BuildContext context, ImageSource source);

/// Strip informasi jujur bahwa modul berjalan dalam mode pratinjau lokal.
class JagaPreviewBanner extends StatelessWidget {
  final String message;

  const JagaPreviewBanner({
    super.key,
    this.message =
        'Mode pratinjau lokal: data contoh ditandai label Contoh dan laporan baru tersimpan selama sesi ini.',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.infoLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.info.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 18, color: colors.info),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textPrimary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge status semantik atau penanda data contoh.
class JagaStatusBadge extends StatelessWidget {
  final String label;
  final Color foregroundColor;
  final Color backgroundColor;

  const JagaStatusBadge({
    super.key,
    required this.label,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: foregroundColor,
        ),
      ),
    );
  }
}

/// Bar filter chip horizontal dengan area sentuh minimal 48dp.
class JagaFilterBar extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const JagaFilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = option == selected;
          return Center(
            child: InkWell(
              onTap: () => onSelected(option),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? colors.primary : colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? colors.primary : colors.border,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? colors.onPrimary : colors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Input lokasi dengan opsi memilih titik di Google Maps (LocationPickerPage).
class JagaLocationField extends StatelessWidget {
  final TextEditingController controller;
  final LatLng? coordinates;
  final ValueChanged<LocationPickerResult> onLocationPicked;
  final FormFieldValidator<String>? validator;
  final JagaLocationPickerCallback? locationPickerOverride;
  final String label;
  final String hintText;

  const JagaLocationField({
    super.key,
    required this.controller,
    required this.onLocationPicked,
    this.coordinates,
    this.validator,
    this.locationPickerOverride,
    this.label = 'Lokasi / Alamat',
    this.hintText = 'Ketik alamat atau pilih di peta',
  });

  Future<void> _pickLocation(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picker = locationPickerOverride ?? LocationPickerPage.showWithResult;
    final result = await picker(
      context,
      initialAddress: controller.text.trim().isEmpty
          ? null
          : controller.text.trim(),
      initialPosition: coordinates,
    );
    if (!context.mounted || result == null) return;
    controller.text = result.address;
    onLocationPicked(result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: 2,
          minLines: 1,
          validator: validator,
          style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: colors.textHint,
            ),
            filled: true,
            fillColor: colors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _pickLocation(context),
                icon: Icon(
                  Icons.map_outlined,
                  size: 18,
                  color: colors.primaryDark,
                ),
                label: Text(
                  'Pilih di Peta',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.primaryDark,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  side: BorderSide(color: colors.primaryBorder),
                  backgroundColor: colors.primaryLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (coordinates != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Koordinat: ${coordinates!.latitude.toStringAsFixed(5)}, '
                  '${coordinates!.longitude.toStringAsFixed(5)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Pemilih foto bukti opsional memakai ImagePicker (Kamera atau Galeri).
class JagaPhotoPickerField extends StatelessWidget {
  final String? photoPath;
  final ValueChanged<String?> onPhotoChanged;
  final JagaPhotoPickerCallback? pickPhotoOverride;
  final String label;

  const JagaPhotoPickerField({
    super.key,
    required this.photoPath,
    required this.onPhotoChanged,
    this.pickPhotoOverride,
    this.label = 'Foto Bukti (Opsional)',
  });

  Future<void> _showSourceSheet(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final colors = context.appColors;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              minTileHeight: 52,
              leading: Icon(Icons.camera_alt_outlined, color: colors.primary),
              title: Text(
                'Kamera',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            ListTile(
              minTileHeight: 52,
              leading: Icon(
                Icons.photo_library_outlined,
                color: colors.primary,
              ),
              title: Text(
                'Galeri',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!context.mounted || source == null) return;

    final String? picked;
    if (pickPhotoOverride != null) {
      picked = await pickPhotoOverride!(context, source);
    } else {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
      );
      picked = file?.path;
    }
    if (!context.mounted || picked == null || picked.isEmpty) return;
    onPhotoChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasPhoto = photoPath != null && photoPath!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        if (hasPhoto) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(photoPath!),
              width: double.infinity,
              height: 160,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: double.infinity,
                height: 88,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.image_outlined, color: colors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        photoPath!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => _showSourceSheet(context),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Ganti Foto'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => onPhotoChanged(null),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: colors.error,
                    ),
                    label: Text(
                      'Hapus Foto',
                      style: TextStyle(color: colors.error),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.errorBorder),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ] else
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: () => _showSourceSheet(context),
              icon: Icon(Icons.add_a_photo_outlined, color: colors.primary),
              label: Text(
                'Lampirkan Foto',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.primaryDark,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: colors.borderStrong),
                backgroundColor: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class JagaDetailEntry {
  final String label;
  final String value;

  const JagaDetailEntry({required this.label, required this.value});
}

/// Bottom sheet detail laporan seragam untuk 4 fitur Program Jaga.
class JagaDetailSheet extends StatelessWidget {
  final String title;
  final String badgeLabel;
  final Color badgeForeground;
  final Color badgeBackground;
  final List<JagaDetailEntry> entries;
  final bool isSample;
  final String? photoPath;

  const JagaDetailSheet({
    super.key,
    required this.title,
    required this.badgeLabel,
    required this.badgeForeground,
    required this.badgeBackground,
    required this.entries,
    this.isSample = false,
    this.photoPath,
  });

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String badgeLabel,
    required Color badgeForeground,
    required Color badgeBackground,
    required List<JagaDetailEntry> entries,
    bool isSample = false,
    String? photoPath,
  }) {
    final colors = context.appColors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => JagaDetailSheet(
        title: title,
        badgeLabel: badgeLabel,
        badgeForeground: badgeForeground,
        badgeBackground: badgeBackground,
        entries: entries,
        isSample: isSample,
        photoPath: photoPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  JagaStatusBadge(
                    label: badgeLabel,
                    foregroundColor: badgeForeground,
                    backgroundColor: badgeBackground,
                  ),
                  if (isSample)
                    JagaStatusBadge(
                      label: 'Contoh',
                      foregroundColor: colors.warningDark,
                      backgroundColor: colors.warningLight,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: AppTextStyles.headlineSmall.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              ...entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.label,
                        style: AppTextStyles.labelMedium.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.value,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (photoPath != null && photoPath!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(photoPath!),
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tampilan empty state jujur saat hasil filter kosong.
class JagaEmptyFilterView extends StatelessWidget {
  final String message;
  final VoidCallback onReset;

  const JagaEmptyFilterView({
    super.key,
    required this.message,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 42, color: colors.textHint),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: onReset,
              child: const Text('Tampilkan Semua'),
            ),
          ),
        ],
      ),
    );
  }
}
