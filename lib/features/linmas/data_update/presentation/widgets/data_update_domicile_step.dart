import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/features/linmas/data_update/presentation/validators/data_update_validators.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_identity_step.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/entities/jaga_tanah_region_entity.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_dropdown_field.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_field_label.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 4 wizard: domisili saat ini dengan deteksi GPS otomatis dan koreksi manual.
class DataUpdateDomicileStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final JagaTanahRegionEntity? selectedProvince;
  final JagaTanahRegionEntity? selectedRegency;
  final JagaTanahRegionEntity? selectedDistrict;
  final JagaTanahRegionEntity? selectedVillage;
  final TextEditingController postalCodeController;
  final TextEditingController domicileAddressController;
  final double? domicileLatitude;
  final double? domicileLongitude;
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
  final ValueChanged<String> onFieldChanged;

  const DataUpdateDomicileStep({
    super.key,
    required this.formKey,
    required this.selectedProvince,
    required this.selectedRegency,
    required this.selectedDistrict,
    required this.selectedVillage,
    required this.postalCodeController,
    required this.domicileAddressController,
    required this.domicileLatitude,
    required this.domicileLongitude,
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
    required this.onFieldChanged,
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
    final postalError =
        fieldErrors['domicile_postal_code']?.firstOrNull ??
        fieldErrors['postal_code']?.firstOrNull;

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
              hasCoordinates:
                  domicileLatitude != null && domicileLongitude != null,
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
              prefixIcon: Icons.map_outlined,
              isLoading: isSyncingRegions && selectedProvince == null,
              errorText: _regionError(
                JagaTanahRegionLevel.province,
                const ['domicile_province_id', 'province_id'],
              ),
              onTap: onPickProvince,
            ),
            const SizedBox(height: 14),
            JagaTanahDropdownField(
              label: 'Kabupaten/Kota',
              hintText: 'Pilih kabupaten/kota',
              selectedValue: selectedRegency?.name,
              prefixIcon: Icons.location_city_outlined,
              isMuted: selectedProvince == null,
              isLoading:
                  isSyncingRegions &&
                  selectedProvince != null &&
                  selectedRegency == null,
              errorText: _regionError(
                JagaTanahRegionLevel.regency,
                const ['domicile_regency_id', 'regency_id'],
              ),
              onTap: onPickRegency,
            ),
            const SizedBox(height: 14),
            JagaTanahDropdownField(
              label: 'Kecamatan',
              hintText: 'Pilih kecamatan',
              selectedValue: selectedDistrict?.name,
              prefixIcon: Icons.apartment_outlined,
              isMuted: selectedRegency == null,
              isLoading:
                  isSyncingRegions &&
                  selectedRegency != null &&
                  selectedDistrict == null,
              errorText: _regionError(
                JagaTanahRegionLevel.district,
                const ['domicile_district_id', 'district_id'],
              ),
              onTap: onPickDistrict,
            ),
            const SizedBox(height: 14),
            JagaTanahDropdownField(
              label: 'Desa/Kelurahan',
              hintText: 'Pilih desa/kelurahan',
              selectedValue: selectedVillage?.name,
              prefixIcon: Icons.home_work_outlined,
              isMuted: selectedDistrict == null,
              isLoading:
                  isSyncingRegions &&
                  selectedDistrict != null &&
                  selectedVillage == null,
              errorText: _regionError(
                JagaTanahRegionLevel.village,
                const ['domicile_village_id', 'village_id'],
              ),
              onTap: onPickVillage,
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Kode Pos'),
            const SizedBox(height: 8),
            TextFormField(
              controller: postalCodeController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              maxLength: 5,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: '5 digit kode pos',
                errorText: postalError,
                prefixIcon: Icon(
                  Icons.markunread_mailbox_outlined,
                  size: 20,
                  color: colors.textSecondary,
                ),
              ).copyWith(counterText: ''),
              validator: DataUpdateValidators.postalCode,
              onChanged: (_) {
                onFieldChanged('domicile_postal_code');
                onFieldChanged('postal_code');
              },
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Alamat Domisili'),
            const SizedBox(height: 8),
            TextFormField(
              controller: domicileAddressController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              minLines: 2,
              maxLines: 3,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Nama jalan, RT/RW, nomor rumah saat ini',
                errorText: fieldErrors['domicile_address']?.firstOrNull,
              ),
              validator: (val) => DataUpdateValidators.requiredText(
                val,
                label: 'Alamat domisili',
              ),
              onChanged: (_) => onFieldChanged('domicile_address'),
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
  final bool hasCoordinates;
  final VoidCallback onRefreshFromGps;

  const _GpsDetectionCard({
    required this.colors,
    required this.isBusy,
    required this.hasCoordinates,
    required this.onRefreshFromGps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                hasCoordinates
                    ? Icons.gps_fixed_rounded
                    : Icons.location_searching_rounded,
                size: 18,
                color: hasCoordinates ? colors.primaryDark : colors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  hasCoordinates
                      ? 'Lokasi GPS domisili terdeteksi. Anda tetap dapat mengoreksi wilayah di bawah.'
                      : 'Gunakan GPS untuk mengisi wilayah dan kode pos secara otomatis.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: OutlinedButton.icon(
              onPressed: isBusy ? null : onRefreshFromGps,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primaryDark,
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
                  : const Icon(Icons.my_location_rounded, size: 18),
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
          Icon(
            Icons.info_outline_rounded,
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
