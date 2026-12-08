import 'package:akar/core/theme/app_color_scheme.dart';
import 'package:akar/core/theme/app_text_styles.dart';
import 'package:akar/core/widgets/akar_svg_icon.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/entities/budidaya_ikan_report_entity.dart';
import 'package:material_ui/material_ui.dart';

class BudidayaIkanStatusStepper extends StatelessWidget {
  final BudidayaIkanReportStatus status;

  const BudidayaIkanStatusStepper({super.key, required this.status});

  static const _steps = ['Masuk', 'Verifikasi', 'Diproses', 'Selesai'];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if (status == BudidayaIkanReportStatus.rejected ||
        status == BudidayaIkanReportStatus.cancelled) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.errorLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.errorBorder),
        ),
        child: Row(
          children: [
            AkarSvgIcon(
              AkarIconName.close,
              color: colors.errorDark,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                status == BudidayaIkanReportStatus.rejected
                    ? 'Laporan ditolak oleh verifikator wilayah.'
                    : 'Laporan dibatalkan.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: colors.errorDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final currentStep = status.stepIndex;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: List.generate(_steps.length, (idx) {
          final isDone = idx < currentStep || currentStep == 3;
          final isCurrent = idx == currentStep && currentStep < 3;
          final circleColor = isDone
              ? colors.primary
              : isCurrent
              ? colors.warning
              : colors.surface;
          final borderColor = isDone
              ? colors.primary
              : isCurrent
              ? colors.warning
              : colors.borderStrong;
          final labelColor = (isDone || isCurrent)
              ? colors.textPrimary
              : colors.textMuted;

          return Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: circleColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  alignment: Alignment.center,
                  child: isDone
                      ? AkarSvgIcon(
                          AkarIconName.check,
                          color: colors.onPrimary,
                          size: 14,
                        )
                      : Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? colors.onPrimary
                                : colors.borderStrong,
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  _steps[idx],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: labelColor,
                    fontWeight: (isDone || isCurrent)
                        ? FontWeight.w700
                        : FontWeight.w500,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
