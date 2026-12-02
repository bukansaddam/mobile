import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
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

/// Langkah 2 wizard: 5 kolom identitas kependudukan sesuai e-KTP.
class DataUpdateIdentityStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nikController;
  final TextEditingController nameController;
  final TextEditingController birthPlaceController;
  final TextEditingController birthDateController;
  final TextEditingController addressController;
  final DateTime? birthDate;
  final Map<String, List<String>> fieldErrors;
  final VoidCallback onPickBirthDate;
  final ValueChanged<String> onFieldChanged;

  const DataUpdateIdentityStep({
    super.key,
    required this.formKey,
    required this.nikController,
    required this.nameController,
    required this.birthPlaceController,
    required this.birthDateController,
    required this.addressController,
    required this.birthDate,
    required this.fieldErrors,
    required this.onPickBirthDate,
    required this.onFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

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
            LayoutBuilder(
              builder: (context, constraints) {
                final sideBySide =
                    constraints.maxWidth >= 340 && textScale <= 1.3;
                final birthPlaceField = _BirthPlaceField(
                  controller: birthPlaceController,
                  errorText: fieldErrors['birth_place']?.firstOrNull,
                  onChanged: () => onFieldChanged('birth_place'),
                );
                final birthDateField = _BirthDateField(
                  controller: birthDateController,
                  hasBirthDate:
                      birthDate != null ||
                      birthDateController.text.trim().isNotEmpty,
                  errorText: fieldErrors['birth_date']?.firstOrNull,
                  onTap: onPickBirthDate,
                );

                if (sideBySide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: birthPlaceField),
                      const SizedBox(width: 12),
                      Expanded(child: birthDateField),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    birthPlaceField,
                    const SizedBox(height: 16),
                    birthDateField,
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Alamat Lengkap Sesuai KTP'),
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
                hint: 'Alamat lengkap sesuai e-KTP',
                errorText: fieldErrors['address']?.firstOrNull,
              ),
              validator: (val) =>
                  DataUpdateValidators.requiredText(val, label: 'Alamat KTP'),
              onChanged: (_) => onFieldChanged('address'),
            ),
            const SizedBox(height: 12),
            Text(
              'Anda dapat mengedit kolom di atas jika ada karakter hasil OCR yang belum sesuai.',
              style: AppTextStyles.caption.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _BirthPlaceField extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final VoidCallback onChanged;

  const _BirthPlaceField({
    required this.controller,
    required this.errorText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const JagaTanahFieldLabel(label: 'Tempat Lahir'),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          style: AppTextStyles.bodyMedium.copyWith(color: colors.textPrimary),
          decoration: dataUpdateInputDecoration(
            colors,
            hint: 'Kota/kabupaten',
            errorText: errorText,
          ),
          validator: (val) =>
              DataUpdateValidators.requiredText(val, label: 'Tempat lahir'),
          onChanged: (_) => onChanged(),
        ),
      ],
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
            suffixIcon: Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: colors.textSecondary,
            ),
          ),
          validator: (_) =>
              hasBirthDate ? null : 'Tanggal lahir wajib diisi',
        ),
      ],
    );
  }
}
