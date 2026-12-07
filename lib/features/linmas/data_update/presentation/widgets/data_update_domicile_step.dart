import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_dropdown_field.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 4 wizard: wilayah administratif (Provinsi-Desa) & koordinat GPS valid.
class DataUpdateDomicileStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final JagaTanahRegionEntity? selectedProvince;
  final JagaTanahRegionEntity? selectedRegency;
  final JagaTanahRegionEntity? selectedDistrict;
  final JagaTanahRegionEntity? selectedVillage;
  final double? latitude;
  final double? longitude;
  final bool needsFreshCoordinates;
  final bool hasFreshCoordinates;
  final String? coordinatesErrorText;
  final bool isDetectingGps;
  final bool isSyncingRegions;
  final String? regionSyncNote;
  final Map<JagaTanahRegionLevel, String> localRegionErrors;
  final Map<String, List<String>> fieldErrors;
  final VoidCallback onRefreshFromGps;
  final VoidCallback onPickProvince;
  final VoidCallback onPickRegency;
  final VoidCallback onPickDistrict;
  final VoidCallback onPickVillage;

  const DataUpdateDomicileStep({
    super.key,
    required this.formKey,
    required this.selectedProvince,
    required this.selectedRegency,
    required this.selectedDistrict,
    required this.selectedVillage,
    required this.latitude,
    required this.longitude,
    required this.needsFreshCoordinates,
    required this.hasFreshCoordinates,
    required this.coordinatesErrorText,
    required this.isDetectingGps,
    required this.isSyncingRegions,
    required this.regionSyncNote,
    required this.localRegionErrors,
    required this.fieldErrors,
    required this.onRefreshFromGps,
    required this.onPickProvince,
    required this.onPickRegency,
    required this.onPickDistrict,
    required this.onPickVillage,
  });

  String? _regionError(
    JagaTanahRegionLevel level,
    List<String> serverKeys,
  ) {
    for (final key in serverKeys) {
      final err = fieldErrors[key]?.firstOrNull;
      if (err != null) return err;
    }
    return localRegionErrors[level];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedCoordsError =
        fieldErrors['latitude']?.firstOrNull ??
        fieldErrors['longitude']?.firstOrNull ??
        fieldErrors['domicile_latitude']?.firstOrNull ??
        fieldErrors['domicile_longitude']?.firstOrNull ??
        coordinatesErrorText;
    final hasValidCoords =
        latitude != null &&
        longitude != null &&
        (!needsFreshCoordinates || hasFreshCoordinates);

    return SingleChildScrollView(
      key: const ValueKey('data_update_step_domicile'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GpsDetectionCard(
              colors: colors,
              isBusy: isDetectingGps || isSyncingRegions,
              hasValidCoordinates: hasValidCoords,
              requiresFreshGps: needsFreshCoordinates && !hasFreshCoordinates,
              latitude: hasValidCoords ? latitude : null,
              longitude: hasValidCoords ? longitude : null,
              errorText: resolvedCoordsError,
              onRefreshFromGps: onRefreshFromGps,
            ),
            if (regionSyncNote != null && regionSyncNote!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _RegionSyncNotice(colors: colors, message: regionSyncNote!),
            ],
            const SizedBox(height: 16),
            JagaTanahDropdownField(
              label: 'Provinsi',
              hintText: 'Pilih provinsi',
              selectedValue: selectedProvince?.name,
              prefixIcon: AkarIconName.map,
              isLoading: isSyncingRegions && selectedProvince == null,
              errorText: _regionError(
                JagaTanahRegionLevel.province,
                const ['province_id', 'domicile_province_id'],
              ),
              onTap: onPickProvince,
            ),
            const SizedBox(height: 14),
            JagaTanahDropdownField(
              label: 'Kabupaten/Kota',
              hintText: 'Pilih kabupaten/kota',
              selectedValue: selectedRegency?.name,
              prefixIcon: AkarIconName.building,
              isMuted: selectedProvince == null,
              isLoading:
                  isSyncingRegions &&
                  selectedProvince != null &&
                  selectedRegency == null,
              errorText: _regionError(
                JagaTanahRegionLevel.regency,
                const ['regency_id', 'domicile_regency_id'],
              ),
              onTap: onPickRegency,
            ),
            const SizedBox(height: 14),
            JagaTanahDropdownField(
              label: 'Kecamatan',
              hintText: 'Pilih kecamatan',
              selectedValue: selectedDistrict?.name,
              prefixIcon: AkarIconName.building,
              isMuted: selectedRegency == null,
              isLoading:
                  isSyncingRegions &&
                  selectedRegency != null &&
                  selectedDistrict == null,
              errorText: _regionError(
                JagaTanahRegionLevel.district,
                const ['district_id', 'domicile_district_id'],
              ),
              onTap: onPickDistrict,
            ),
            const SizedBox(height: 14),
            JagaTanahDropdownField(
              label: 'Desa/Kelurahan',
              hintText: 'Pilih desa/kelurahan',
              selectedValue: selectedVillage?.name,
              prefixIcon: AkarIconName.home,
              isMuted: selectedDistrict == null,
              isLoading:
                  isSyncingRegions &&
                  selectedDistrict != null &&
                  selectedVillage == null,
              errorText: _regionError(
                JagaTanahRegionLevel.village,
                const ['village_id', 'domicile_village_id'],
              ),
              onTap: onPickVillage,
            ),
          ],
        ),
      ),
    );
  }
}

class _GpsDetectionCard extends StatelessWidget {
  final AppColorScheme colors;
  final bool isBusy;
  final bool hasValidCoordinates;
  final bool requiresFreshGps;
  final double? latitude;
  final double? longitude;
  final String? errorText;
  final VoidCallback onRefreshFromGps;

  const _GpsDetectionCard({
    required this.colors,
    required this.isBusy,
    required this.hasValidCoordinates,
    required this.requiresFreshGps,
    required this.latitude,
    required this.longitude,
    required this.errorText,
    required this.onRefreshFromGps,
  });

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.trim().isNotEmpty;
    final borderColor = hasError
        ? colors.error
        : (requiresFreshGps ? colors.warningBorder : colors.border);
    final bgColor = hasError
        ? colors.errorLight
        : (requiresFreshGps ? colors.warningLight : colors.surfaceVariant);
    final iconColor = hasError
        ? colors.error
        : (requiresFreshGps
              ? colors.warningDark
              : (hasValidCoordinates
                    ? colors.primaryDark
                    : colors.textSecondary));

    final statusMessage = hasValidCoordinates
        ? 'Lokasi GPS valid terdeteksi (${latitude!.toStringAsFixed(5)}, ${longitude!.toStringAsFixed(5)}). Anda tetap dapat mengoreksi wilayah di bawah.'
        : (requiresFreshGps
              ? 'Koordinat lokasi wajib diperbarui dari GPS sebelum melanjutkan.'
              : 'Gunakan GPS untuk mengisi wilayah administratif secara otomatis.');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AkarSvgIcon(
                  hasValidCoordinates ? AkarIconName.gps : AkarIconName.radar,
                  size: 18,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  statusMessage,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: hasError
                        ? colors.errorDark
                        : (requiresFreshGps
                              ? colors.warningDark
                              : colors.textSecondary),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          if (hasError) ...[
            const SizedBox(height: 6),
            Text(
              errorText!,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : onRefreshFromGps,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primaryDark,
                backgroundColor: colors.surface,
                side: BorderSide(color: colors.borderStrong),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: isBusy
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primaryDark,
                      ),
                    )
                  : AkarSvgIcon(
                      AkarIconName.gps,
                      size: 18,
                      color: colors.primaryDark,
                    ),
              label: Text(
                isBusy ? 'Mendeteksi Lokasi...' : 'Perbarui dari GPS',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.button.copyWith(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionSyncNotice extends StatelessWidget {
  final AppColorScheme colors;
  final String message;

  const _RegionSyncNotice({required this.colors, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.warningLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.warningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AkarSvgIcon(
            AkarIconName.info,
            size: 16,
            color: colors.warningDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.warningDark,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
