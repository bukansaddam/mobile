import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/data_update/domain/entities/data_update_option_entity.dart';
import 'package:akar/features/linmas/data_update/presentation/widgets/data_update_identity_step.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/widgets/jaga_tanah_field_label.dart';
import 'package:material_ui/material_ui.dart';

/// Langkah 5 wizard: dropdown Kategori / Jabatan Anggota (`position`).
class DataUpdateMembershipStep extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final String? selectedPosition;
  final bool canUpdatePosition;
  final String? errorText;
  final ValueChanged<String?> onPositionChanged;

  const DataUpdateMembershipStep({
    super.key,
    required this.formKey,
    required this.selectedPosition,
    required this.canUpdatePosition,
    required this.errorText,
    required this.onPositionChanged,
  });

  List<String> _buildItems() {
    final items = List<String>.from(
      DataUpdateOptionEntity.defaultPositionOptions,
    );
    final current = selectedPosition?.trim();
    if (current != null &&
        current.isNotEmpty &&
        !items.contains(current)) {
      items.insert(0, current);
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final items = _buildItems();
    final resolvedValue =
        selectedPosition != null && items.contains(selectedPosition)
        ? selectedPosition
        : null;

    return SingleChildScrollView(
      key: const ValueKey('data_update_step_membership'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JagaTanahFieldLabel(
              label: 'Kategori Anggota',
              isRequired: canUpdatePosition,
            ),
            const SizedBox(height: 6),
            Text(
              canUpdatePosition
                  ? 'Pilih kategori keanggotaan yang sesuai dengan status Anda saat ini.'
                  : 'Kategori keanggotaan Anda saat ini dikunci oleh sistem.',
              style: AppTextStyles.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (!canUpdatePosition) ...[
              const SizedBox(height: 12),
              _LockedPositionBanner(colors: colors),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey(
                'data_update_position_${resolvedValue ?? ''}_$canUpdatePosition',
              ),
              initialValue: resolvedValue,
              isExpanded: true,
              dropdownColor: colors.surface,
              style: AppTextStyles.bodyMedium.copyWith(
                color: canUpdatePosition
                    ? colors.textPrimary
                    : colors.textSecondary,
              ),
              decoration: dataUpdateInputDecoration(
                colors,
                hint: 'Pilih kategori anggota',
                errorText: errorText,
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(14),
                  child: AkarSvgIcon(
                    canUpdatePosition ? AkarIconName.shield : AkarIconName.lock,
                    size: 20,
                    color: canUpdatePosition
                        ? colors.primaryDark
                        : colors.textSecondary,
                  ),
                ),
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem<String>(
                      value: item,
                      child: Text(
                        item,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              validator: (val) {
                if (!canUpdatePosition) return null;
                if (val == null || val.trim().isEmpty) {
                  return 'Kategori anggota wajib dipilih';
                }
                return null;
              },
              onChanged: canUpdatePosition ? onPositionChanged : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _LockedPositionBanner extends StatelessWidget {
  final AppColorScheme colors;

  const _LockedPositionBanner({required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.infoLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AkarSvgIcon(AkarIconName.lock, size: 16, color: colors.info),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Jabatan Simpatisan tidak dapat diubah secara mandiri. '
              'Anda dapat langsung melanjutkan ke langkah berikutnya.',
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
