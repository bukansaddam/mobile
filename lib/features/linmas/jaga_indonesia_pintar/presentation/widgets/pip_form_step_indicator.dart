import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Indikator progres 3 langkah bergaya Jaga Tanah: progress bar 6px + 3 kartu langkah.
/// Langkah yang telah selesai menampilkan ikon ceklis saja (tanpa angka).
class PipFormStepIndicator extends StatelessWidget {
  final int currentStep;
  final ValueChanged<int>? onStepTap;

  const PipFormStepIndicator({
    super.key,
    required this.currentStep,
    this.onStepTap,
  });

  static const List<String> stepTitles = ['Data Siswa', 'Dokumen', 'Review'];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final safeStep = currentStep.clamp(0, stepTitles.length - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (safeStep + 1) / stepTitles.length,
              minHeight: 6,
              backgroundColor: colors.border,
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < stepTitles.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _StepPill(
                    stepNumber: i + 1,
                    title: stepTitles[i],
                    isActive: i == safeStep,
                    isCompleted: i < safeStep,
                    onTap: i < safeStep && onStepTap != null
                        ? () => onStepTap!(i)
                        : null,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final int stepNumber;
  final String title;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback? onTap;

  const _StepPill({
    required this.stepNumber,
    required this.title,
    required this.isActive,
    required this.isCompleted,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (isActive) {
      bgColor = colors.primary;
      borderColor = colors.primary;
      textColor = colors.onPrimary;
    } else if (isCompleted) {
      bgColor = colors.primaryLight;
      borderColor = colors.primaryDark.withValues(alpha: 0.35);
      textColor = colors.primaryDark;
    } else {
      bgColor = colors.surface;
      borderColor = colors.borderStrong;
      textColor = colors.textSecondary;
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isCompleted)
                AkarSvgIcon(
                  AkarIconName.cekStatus,
                  style: AkarIconStyle.bold,
                  size: 16,
                  color: textColor,
                  cutoutColor: bgColor,
                )
              else
                Text(
                  '$stepNumber',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    letterSpacing: 0,
                  ),
                ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.labelSmall.copyWith(
                  fontWeight: isActive || isCompleted
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: textColor,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
