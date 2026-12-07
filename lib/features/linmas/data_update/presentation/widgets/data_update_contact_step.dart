import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/data_update/presentation/validators/data_update_validators.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_identity_step.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_field_label.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 3 wizard: informasi nomor telepon/WhatsApp aktif dan email.
class DataUpdateContactStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final Map<String, List<String>> fieldErrors;
  final ValueChanged<String> onFieldChanged;

  const DataUpdateContactStep({
    super.key,
    required this.formKey,
    required this.phoneController,
    required this.emailController,
    required this.fieldErrors,
    required this.onFieldChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final phoneError =
        fieldErrors['phone']?.firstOrNull ??
        fieldErrors['phone_number']?.firstOrNull;

    return SingleChildScrollView(
      key: const ValueKey('data_update_step_contact'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const JagaTanahFieldLabel(label: 'No. Telepon / WhatsApp'),
            const SizedBox(height: 8),
            TextFormField(
              controller: phoneController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Contoh: 081234567890',
                errorText: phoneError,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(14),
                  child: AkarSvgIcon(
                    AkarIconName.phone,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              validator: DataUpdateValidators.phone,
              onChanged: (_) {
                onFieldChanged('phone');
                onFieldChanged('phone_number');
              },
            ),
            const SizedBox(height: 16),
            const JagaTanahFieldLabel(label: 'Email Aktif'),
            const SizedBox(height: 8),
            TextFormField(
              controller: emailController,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Contoh: petugas@email.com',
                errorText: fieldErrors['email']?.firstOrNull,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(14),
                  child: AkarSvgIcon(
                    AkarIconName.email,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                ),
              ),
              validator: DataUpdateValidators.email,
              onChanged: (_) => onFieldChanged('email'),
            ),
            const SizedBox(height: 18),
            _ContactInfoBanner(colors: colors),
          ],
        ),
      ),
    );
  }
}

class _ContactInfoBanner extends StatelessWidget {
  final AppColorScheme colors;

  const _ContactInfoBanner({required this.colors});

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
            AkarIconName.phone,
            size: 18,
            color: colors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Nomor WhatsApp dan email aktif digunakan untuk koordinasi tugas '
              'Aslinmas serta pemulihan akses akun.',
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
