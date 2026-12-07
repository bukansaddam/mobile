import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_option_entity.dart';
import 'package:akar/features/linmas/data_update/presentation/validators/data_update_validators.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_field_label.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Gaya dekorasi input standar di seluruh formulir wizard pengkinian data.
InputDecoration dataUpdateInputDecoration(
  AppColorScheme colors, {
  required String hint,
  String? errorText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: AppTextStyles.bodyMedium.copyWith(color: colors.textHint),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    errorText: errorText,
    errorMaxLines: 2,
    errorStyle: AppTextStyles.bodySmall.copyWith(color: colors.error),
    filled: true,
    fillColor: colors.surface,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.borderStrong),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.borderStrong),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.primaryDark, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.error),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.error, width: 1.5),
    ),
  );
}

/// Langkah 2 wizard: identitas kependudukan sesuai e-KTP & 12 field kelengkapan BE.
class DataUpdateIdentityStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nikController;
  final TextEditingController nameController;
  final TextEditingController birthDateController;
  final TextEditingController addressController;
  final DateTime? birthDate;
  final List<DataUpdateOptionEntity> genderOptions;
  final String? selectedGender;
  final List<DataUpdateOptionEntity> religionOptions;
  final String? selectedReligion;
  final Map<String, List<String>> fieldErrors;
  final VoidCallback onPickBirthDate;
  final ValueChanged<String?> onGenderChanged;
  final ValueChanged<String?> onReligionChanged;
  final ValueChanged<String> onFieldChanged;

  const DataUpdateIdentityStep({
    super.key,
    required this.formKey,
    required this.nikController,
    required this.nameController,
    required this.birthDateController,
    required this.addressController,
    required this.birthDate,
    required this.genderOptions,
    required this.selectedGender,
    required this.religionOptions,
    required this.selectedReligion,
    required this.fieldErrors,
    required this.onPickBirthDate,
    required this.onGenderChanged,
    required this.onReligionChanged,
    required this.onFieldChanged,
  });

  String? _matchOptionValue(
    String? raw,
    List<DataUpdateOptionEntity> options,
  ) {
    final trimmed = raw?.trim().toLowerCase();
    if (trimmed == null || trimmed.isEmpty) return null;
    for (final option in options) {
      if (option.value.toLowerCase() == trimmed) {
        return option.value;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final effectiveGenderOptions = genderOptions.isNotEmpty
        ? genderOptions
        : DataUpdateOptionEntity.defaultGenderOptions;
    final effectiveReligionOptions = religionOptions.isNotEmpty
        ? religionOptions
        : DataUpdateOptionEntity.defaultReligionOptions;
    final resolvedGender = _matchOptionValue(
      selectedGender,
      effectiveGenderOptions,
    );
    final resolvedReligion = _matchOptionValue(
      selectedReligion,
      effectiveReligionOptions,
    );
    final addressError =
        fieldErrors['address']?.firstOrNull ??
        fieldErrors['domicile_address']?.firstOrNull;

    return SingleChildScrollView(
      key: const ValueKey('data_update_step_identity'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const JagaTanahFieldLabel(label: 'NIK (16 Digit)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: nikController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              maxLength: 16,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Masukkan 16 digit NIK',
                errorText: fieldErrors['nik']?.firstOrNull,
              ).copyWith(counterText: ''),
              validator: DataUpdateValidators.nik,
              onChanged: (_) => onFieldChanged('nik'),
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Nama Lengkap Sesuai KTP'),
            const SizedBox(height: 8),
            TextFormField(
              controller: nameController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.next,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Nama sesuai e-KTP',
                errorText: fieldErrors['name']?.firstOrNull,
              ),
              validator: (val) =>
                  DataUpdateValidators.requiredText(val, label: 'Nama lengkap'),
              onChanged: (_) => onFieldChanged('name'),
            ),
            const SizedBox(height: 16),
            _BirthDateField(
              controller: birthDateController,
              hasBirthDate:
                  birthDate != null ||
                  birthDateController.text.trim().isNotEmpty,
              errorText: fieldErrors['birth_date']?.firstOrNull,
              onTap: onPickBirthDate,
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(
              label: 'Jenis Kelamin',
              isRequired: false,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('data_update_gender_${resolvedGender ?? ''}'),
              initialValue: resolvedGender,
              isExpanded: true,
              dropdownColor: colors.surface,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Pilih jenis kelamin (opsional, otomatis dari NIK)',
                errorText: fieldErrors['gender']?.firstOrNull,
              ),
              items: effectiveGenderOptions
                  .map(
                    (option) => DropdownMenuItem<String>(
                      value: option.value,
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                onGenderChanged(value);
                onFieldChanged('gender');
              },
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Agama'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('data_update_religion_${resolvedReligion ?? ''}'),
              initialValue: resolvedReligion,
              isExpanded: true,
              dropdownColor: colors.surface,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Pilih agama',
                errorText: fieldErrors['religion']?.firstOrNull,
              ),
              items: effectiveReligionOptions
                  .map(
                    (option) => DropdownMenuItem<String>(
                      value: option.value,
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              validator: (val) =>
                  (val == null || val.trim().isEmpty)
                  ? 'Agama wajib dipilih'
                  : null,
              onChanged: (value) {
                onReligionChanged(value);
                onFieldChanged('religion');
              },
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Alamat Lengkap'),
            const SizedBox(height: 8),
            TextFormField(
              controller: addressController,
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
                hint: 'Alamat lengkap sesuai e-KTP / domisili',
                errorText: addressError,
              ),
              validator: (val) =>
                  DataUpdateValidators.requiredText(val, label: 'Alamat lengkap'),
              onChanged: (_) {
                onFieldChanged('address');
                onFieldChanged('domicile_address');
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Anda dapat mengedit kolom di atas jika ada hasil pemindaian OCR yang belum sesuai.',
              style: AppTextStyles.caption.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _BirthDateField extends StatelessWidget {
  final TextEditingController controller;
  final bool hasBirthDate;
  final String? errorText;
  final VoidCallback onTap;

  const _BirthDateField({
    required this.controller,
    required this.hasBirthDate,
    required this.errorText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JagaTanahFieldLabel(label: 'Tanggal Lahir'),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: true,
          onTap: onTap,
          style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
          decoration: dataUpdateInputDecoration(
            colors,
            hint: 'Pilih tanggal',
            errorText: errorText,
            suffixIcon: Padding(
              padding: const EdgeInsets.all(14),
              child: AkarSvgIcon(
                AkarIconName.calendar,
                size: 18,
                color: colors.textSecondary,
              ),
            ),
          ),
          validator: (_) => hasBirthDate ? null : 'Tanggal lahir wajib diisi',
        ),
      ],
    );
  }
}
