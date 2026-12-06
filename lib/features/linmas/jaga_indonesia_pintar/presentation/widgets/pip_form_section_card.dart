import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu seksi form bergaya Jaga Tanah: surface radius 18, badge ikon 36x36 lembut,
/// judul primaryDark tebal, dan garis pemisah 1px sebelum isi field.
class PipFormSectionCard extends StatelessWidget {
  final String title;
  final AkarIconName icon;
  final Widget child;
  final Widget? trailing;

  const PipFormSectionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AkarSvgIcon(
                  icon,
                  style: AkarIconStyle.bulk,
                  size: 20,
                  color: colors.primaryDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: colors.primaryDark,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: colors.divider),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

/// Label field bergaya Jaga Tanah dengan tanda wajib merah `*`.
class PipFieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;
  final Widget? trailing;

  const PipFieldLabel({
    super.key,
    required this.label,
    this.isRequired = true,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final richLabel = Text.rich(
      TextSpan(
        text: label,
        style: AppTextStyles.titleMedium.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
        children: isRequired
            ? [
                TextSpan(
                  text: ' *',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: colors.error,
                  ),
                ),
              ]
            : null,
      ),
    );

    if (trailing == null) return richLabel;
    return Row(
      children: [
        Expanded(child: richLabel),
        const SizedBox(width: 8),
        trailing!,
      ],
    );
  }
}
